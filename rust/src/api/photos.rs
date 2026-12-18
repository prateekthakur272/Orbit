//! Similar photo finder. Groups visually similar images with an on-device perceptual hash.
//! Matches are suggestions only. (The SwiftUI app uses Apple's Vision feature prints; this
//! cross-platform version uses a 64-bit difference hash and Hamming distance.)

use crate::api::types::*;
use crate::engine::fsutil;
use crate::frb_generated::StreamSink;
use rayon::prelude::*;
use std::os::unix::fs::MetadataExt;
use std::sync::atomic::{AtomicI64, Ordering};

const MAX_PHOTOS: usize = 2_500;
const EXTS: &[&str] = &["jpg", "jpeg", "png", "gif", "bmp", "tiff", "tif", "webp"];

pub struct SimilarPhotoGroup {
    pub id: i64,
    pub files: Vec<ScannedFile>,
}

pub struct PhotoResult {
    pub status: ScanStatus,
    pub groups: Vec<SimilarPhotoGroup>,
    pub photos_examined: i64,
    pub truncated: bool,
}

pub enum PhotoEvent {
    Progress { done: i64, total: i64 },
    Done(PhotoResult),
}

fn cancelled() -> bool {
    fsutil::cancelled(&fsutil::CANCEL_PHOTO)
}

fn dhash(path: &str) -> Option<u64> {
    let img = image::open(path).ok()?;
    let small = img.resize_exact(9, 8, image::imageops::FilterType::Triangle).to_luma8();
    let mut bits = 0u64;
    for y in 0..8u32 {
        for x in 0..8u32 {
            bits <<= 1;
            if small.get_pixel(x, y).0[0] > small.get_pixel(x + 1, y).0[0] { bits |= 1; }
        }
    }
    Some(bits)
}

/// `max_distance` is the largest Hamming distance (of 64 bits) still counted as similar.
pub fn find_similar_photos(root: String, max_distance: i64, sink: StreamSink<PhotoEvent>) {
    fsutil::CANCEL_PHOTO.store(false, Ordering::SeqCst);
    let mut result = PhotoResult { status: ScanStatus::Completed, groups: vec![], photos_examined: 0, truncated: false };
    if std::fs::read_dir(&root).is_err() {
        result.status = ScanStatus::Failed("Orbit can't read this folder. Choose it again, or pick a different folder.".into());
        let _ = sink.add(PhotoEvent::Done(result));
        return;
    }
    let mut photos: Vec<ScannedFile> = vec![];
    for entry in walkdir::WalkDir::new(&root).follow_links(false).into_iter().filter_map(Result::ok) {
        if cancelled() { result.status = ScanStatus::Cancelled; let _ = sink.add(PhotoEvent::Done(result)); return; }
        if !entry.file_type().is_file() { continue; }
        let path = entry.path();
        let ext = path.extension().map(|e| e.to_string_lossy().to_lowercase()).unwrap_or_default();
        if !EXTS.contains(&ext.as_str()) { continue; }
        let Ok(meta) = entry.metadata() else { continue };
        if photos.len() >= MAX_PHOTOS { result.truncated = true; break; }
        photos.push(ScannedFile {
            path: path.to_string_lossy().into_owned(), name: entry.file_name().to_string_lossy().into_owned(), kind: FileKind::Image,
            allocated: fsutil::allocated(&meta), logical: meta.len() as i64, modified: meta.mtime(), ident: fsutil::ident_from(&meta),
        });
    }

    let total = photos.len() as i64;
    let done = AtomicI64::new(0);
    let hashed: Vec<(ScannedFile, u64)> = photos
        .into_par_iter()
        .filter_map(|p| {
            if cancelled() { return None; }
            let n = done.fetch_add(1, Ordering::Relaxed) + 1;
            if n % 10 == 0 { let _ = sink.add(PhotoEvent::Progress { done: n, total }); }
            dhash(&p.path).map(|h| (p, h))
        })
        .collect();
    if cancelled() {
        result.status = ScanStatus::Cancelled;
        let _ = sink.add(PhotoEvent::Done(result));
        return;
    }
    result.photos_examined = total;

    // Union-find over pairs within distance.
    let mut parent: Vec<usize> = (0..hashed.len()).collect();
    fn find(parent: &mut [usize], mut x: usize) -> usize {
        while parent[x] != x { parent[x] = parent[parent[x]]; x = parent[x]; }
        x
    }
    for i in 0..hashed.len() {
        if i % 50 == 0 && cancelled() { result.status = ScanStatus::Cancelled; let _ = sink.add(PhotoEvent::Done(result)); return; }
        for j in (i + 1)..hashed.len() {
            if ((hashed[i].1 ^ hashed[j].1).count_ones() as i64) <= max_distance {
                let (a, b) = (find(&mut parent, i), find(&mut parent, j));
                parent[a] = b;
            }
        }
    }
    let mut clusters: std::collections::HashMap<usize, Vec<ScannedFile>> = Default::default();
    for i in 0..hashed.len() {
        let r = find(&mut parent, i);
        clusters.entry(r).or_default().push(hashed[i].0.clone());
    }
    let mut groups: Vec<Vec<ScannedFile>> = clusters.into_values().filter(|g| g.len() > 1).collect();
    for g in groups.iter_mut() { g.sort_by_key(|f| f.modified); }
    groups.sort_by_key(|g| std::cmp::Reverse(g.iter().map(|f| f.allocated).sum::<i64>()));
    result.groups = groups.into_iter().enumerate().map(|(i, files)| SimilarPhotoGroup { id: i as i64, files }).collect();
    let _ = sink.add(PhotoEvent::Done(result));
}
