//! Duplicate finder: group by size -> hash first 64 KB -> full blake3.
//! Metadata alone never establishes a duplicate; hard links and symlinks are never reported.

use crate::api::types::*;
use crate::engine::fsutil;
use crate::frb_generated::StreamSink;
use jwalk::WalkDir;
use rayon::prelude::*;
use std::collections::{HashMap, HashSet};
use std::fs::File;
use std::io::Read;
use std::os::unix::fs::MetadataExt;
use std::sync::atomic::{AtomicU64, Ordering};

const HEAD_BYTES: usize = 64 * 1024;

pub struct DuplicateGroup {
    pub id: i64,
    pub file_size: i64,
    pub files: Vec<ScannedFile>,
}

pub struct DuplicateResult {
    pub status: ScanStatus,
    pub groups: Vec<DuplicateGroup>,
    pub files_examined: i64,
}

pub enum DuplicateEvent {
    Progress { stage: String, done: i64 },
    Done(DuplicateResult),
}

fn hash_file(path: &str, head_only: bool) -> Option<[u8; 32]> {
    let mut f = File::open(path).ok()?;
    let mut hasher = blake3::Hasher::new();
    let mut buf = vec![0u8; if head_only { HEAD_BYTES } else { 1 << 20 }];
    loop {
        let n = f.read(&mut buf).ok()?;
        if n == 0 { break; }
        hasher.update(&buf[..n]);
        if head_only { break; }
    }
    Some(*hasher.finalize().as_bytes())
}

fn cancelled() -> bool {
    fsutil::cancelled(&fsutil::CANCEL_DUP)
}

pub fn find_duplicates(root: String, minimum_size: i64, sink: StreamSink<DuplicateEvent>) {
    fsutil::CANCEL_DUP.store(false, Ordering::SeqCst);
    let mut result = DuplicateResult { status: ScanStatus::Completed, groups: vec![], files_examined: 0 };
    if std::fs::read_dir(&root).is_err() {
        result.status = ScanStatus::Failed("Orbit can't read this folder. Choose it again, or pick a different folder.".into());
        let _ = sink.add(DuplicateEvent::Done(result));
        return;
    }

    // Stage 0: bucket by logical size, skipping symlinks and duplicate inodes (hard links).
    let mut by_size: HashMap<i64, Vec<ScannedFile>> = HashMap::new();
    let mut seen: HashSet<(u64, u64)> = HashSet::new();
    let mut examined = 0i64;
    for entry in WalkDir::new(&root).skip_hidden(false).follow_links(false).into_iter().filter_map(Result::ok) {
        if cancelled() { break; }
        if !entry.file_type().is_file() { continue; }
        examined += 1;
        if examined % 256 == 0 {
            let _ = sink.add(DuplicateEvent::Progress { stage: "Listing files".into(), done: examined });
        }
        let Ok(meta) = entry.metadata() else { continue };
        if (meta.len() as i64) < minimum_size { continue; }
        if !seen.insert((meta.dev(), meta.ino())) { continue; }
        let path = entry.path();
        let ext = path.extension().map(|e| e.to_string_lossy().into_owned()).unwrap_or_default();
        by_size.entry(meta.len() as i64).or_default().push(ScannedFile {
            path: path.to_string_lossy().into_owned(), name: entry.file_name().to_string_lossy().into_owned(),
            kind: fsutil::classify(&ext), allocated: fsutil::allocated(&meta), logical: meta.len() as i64,
            modified: meta.mtime(), ident: fsutil::ident_from(&meta),
        });
    }
    result.files_examined = examined;
    if cancelled() {
        result.status = ScanStatus::Cancelled;
        let _ = sink.add(DuplicateEvent::Done(result));
        return;
    }

    // Stage 1: hash the first 64 KB of same-size candidates.
    let candidates: Vec<(i64, ScannedFile)> = by_size
        .into_iter()
        .filter(|(_, v)| v.len() > 1)
        .flat_map(|(size, v)| v.into_iter().map(move |f| (size, f)))
        .collect();
    let done = AtomicU64::new(0);
    let partial: Vec<((i64, [u8; 32]), ScannedFile)> = candidates
        .into_par_iter()
        .filter_map(|(size, f)| {
            if cancelled() { return None; }
            let n = done.fetch_add(1, Ordering::Relaxed) + 1;
            if n % 100 == 0 {
                let _ = sink.add(DuplicateEvent::Progress { stage: "Comparing file starts".into(), done: n as i64 });
            }
            hash_file(&f.path, true).map(|h| ((size, h), f))
        })
        .collect();
    let mut by_head: HashMap<(i64, [u8; 32]), Vec<ScannedFile>> = HashMap::new();
    for (k, f) in partial { by_head.entry(k).or_default().push(f); }

    // Stage 2: full hash of survivors.
    let survivors: Vec<(i64, ScannedFile)> = by_head
        .into_iter()
        .filter(|(_, v)| v.len() > 1)
        .flat_map(|((size, _), v)| v.into_iter().map(move |f| (size, f)))
        .collect();
    done.store(0, Ordering::Relaxed);
    let full: Vec<((i64, [u8; 32]), ScannedFile)> = survivors
        .into_par_iter()
        .filter_map(|(size, f)| {
            if cancelled() { return None; }
            let n = done.fetch_add(1, Ordering::Relaxed) + 1;
            let _ = sink.add(DuplicateEvent::Progress { stage: "Confirming duplicates".into(), done: n as i64 });
            hash_file(&f.path, false).map(|h| ((size, h), f))
        })
        .collect();
    let mut by_full: HashMap<(i64, [u8; 32]), Vec<ScannedFile>> = HashMap::new();
    for (k, f) in full { by_full.entry(k).or_default().push(f); }

    let mut groups: Vec<(i64, Vec<ScannedFile>)> = by_full
        .into_iter()
        .filter(|(_, v)| v.len() > 1)
        .map(|((size, _), mut files)| {
            files.sort_by(|a, b| a.modified.cmp(&b.modified).then(a.path.cmp(&b.path)));
            (size, files)
        })
        .collect();
    groups.sort_by_key(|(size, files)| std::cmp::Reverse(size * (files.len() as i64 - 1)));
    result.groups = groups.into_iter().enumerate().map(|(i, (file_size, files))| DuplicateGroup { id: i as i64, file_size, files }).collect();
    result.status = if cancelled() { ScanStatus::Cancelled } else { ScanStatus::Completed };
    let _ = sink.add(DuplicateEvent::Done(result));
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;

    #[test]
    fn hashes_match_only_for_identical_content() {
        let dir = std::env::temp_dir().join(format!("orbit_dup_{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let write = |n: &str, b: &[u8]| {
            let p = dir.join(n);
            File::create(&p).unwrap().write_all(b).unwrap();
            p.to_string_lossy().into_owned()
        };
        let (a, b, c) = (write("a", &[7u8; 200_000]), write("b", &[7u8; 200_000]), write("c", &[8u8; 200_000]));
        assert_eq!(hash_file(&a, false), hash_file(&b, false));
        assert_ne!(hash_file(&a, false), hash_file(&c, false));
        std::fs::remove_dir_all(dir).unwrap();
    }
}
