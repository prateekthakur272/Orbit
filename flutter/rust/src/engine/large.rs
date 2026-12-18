use crate::api::large_files::LargeResult;
use crate::api::types::*;
use crate::engine::fsutil::{self, CANCEL_LARGE};
use std::os::unix::fs::MetadataExt;
use std::path::Path;

const MIN_RETAINED: i64 = 1_000_000;
const MAX_RETAINED: usize = 5_000;
const MAX_SKIPPED_SAMPLE: usize = 200;
/// `SF_DATALESS`: an iCloud-style placeholder whose contents aren't on disk.
const SF_DATALESS: u32 = 0x4000_0000;

fn now_secs() -> i64 {
    std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs() as i64).unwrap_or(0)
}

pub fn run(root: &str, progress: &(dyn Fn(i64, i64, String) + Sync)) -> LargeResult {
    let mut result = LargeResult {
        files: vec![], files_examined: 0, bytes_examined: 0, skipped_count: 0, skipped_sample: vec![], truncated: false,
        status: ScanStatus::Completed, finished_at: now_secs(),
    };
    // Distinguish "could not scan" from "nothing found".
    if let Err(e) = std::fs::read_dir(root) {
        result.status = ScanStatus::Failed(format!("Orbit can't read this folder ({e}). Choose it again, or pick a different folder."));
        return result;
    }
    let mut skipped_count = 0i64;
    let mut sample: Vec<SkippedItem> = vec![];
    let mut skip = |path: String, reason: String| {
        skipped_count += 1;
        if sample.len() < MAX_SKIPPED_SAMPLE { sample.push(SkippedItem { path, reason }); }
    };

    let mut kept: Vec<ScannedFile> = vec![];
    let (mut examined, mut bytes) = (0i64, 0i64);
    let (mut truncated, mut cancelled) = (false, false);

    let mut it = walkdir::WalkDir::new(root).follow_links(false).into_iter();
    loop {
        if examined % 256 == 0 && fsutil::cancelled(&CANCEL_LARGE) { cancelled = true; break; }
        let entry = match it.next() {
            None => break,
            Some(Err(e)) => {
                skip(e.path().map(|p| p.to_string_lossy().into_owned()).unwrap_or_default(), e.to_string());
                continue;
            }
            Some(Ok(e)) => e,
        };
        let path = entry.path();
        let path_str = path.to_string_lossy();
        if entry.file_type().is_dir() && fsutil::EXCLUDED_PATHS.contains(&path_str.as_ref()) {
            it.skip_current_dir();
            continue;
        }
        // Symbolic links are never followed or listed; only regular files count.
        if !entry.file_type().is_file() { continue; }
        let Ok(meta) = entry.metadata() else {
            skip(path_str.into_owned(), "Metadata unavailable".into());
            continue;
        };
        #[cfg(target_os = "macos")]
        {
            use std::os::macos::fs::MetadataExt as _;
            if meta.st_flags() & SF_DATALESS != 0 {
                skip(path_str.into_owned(), "Cloud placeholder (not downloaded)".into());
                continue;
            }
        }
        examined += 1;
        let logical = meta.size() as i64;
        let allocated = fsutil::allocated(&meta);
        bytes += allocated;

        if allocated >= MIN_RETAINED {
            let name = entry.file_name().to_string_lossy().into_owned();
            let ext = path.extension().map(|e| e.to_string_lossy().into_owned()).unwrap_or_default();
            kept.push(ScannedFile {
                path: path_str.into_owned(), name, kind: fsutil::classify(&ext), allocated, logical,
                modified: meta.mtime(), ident: fsutil::ident_from(&meta),
            });
            if kept.len() > MAX_RETAINED * 2 {
                kept.sort_by(|a, b| b.allocated.cmp(&a.allocated));
                kept.truncate(MAX_RETAINED);
                truncated = true;
            }
        }
        if examined % 500 == 0 {
            let folder = path.parent().and_then(Path::file_name).map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
            progress(examined, bytes, folder);
        }
    }

    kept.sort_by(|a, b| b.allocated.cmp(&a.allocated));
    if kept.len() > MAX_RETAINED {
        kept.truncate(MAX_RETAINED);
        truncated = true;
    }
    progress(examined, bytes, String::new());
    result.files = kept;
    result.files_examined = examined;
    result.bytes_examined = bytes;
    result.skipped_count = skipped_count;
    result.skipped_sample = sample;
    result.truncated = truncated;
    result.status = if cancelled { ScanStatus::Cancelled } else { ScanStatus::Completed };
    result.finished_at = now_secs();
    result
}
