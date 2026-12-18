//! Inspects and empties the user's Trash. Only ever touches top-level entries of `~/.Trash`.

use crate::engine::fsutil;
use crate::api::types::SkippedItem;
use std::sync::atomic::AtomicBool;

pub struct TrashEntry {
    pub name: String,
    pub bytes: i64,
    pub is_dir: bool,
}

pub struct TrashEmptyResult {
    pub removed: i64,
    pub failed: Vec<SkippedItem>,
}

fn trash_path() -> std::path::PathBuf {
    dirs::home_dir().unwrap_or_default().join(".Trash")
}

/// `None` when the Trash can't be read (e.g. Full Disk Access is missing).
pub fn trash_entries() -> Option<Vec<TrashEntry>> {
    let rd = std::fs::read_dir(trash_path()).ok()?;
    let never = AtomicBool::new(false);
    let mut v: Vec<TrashEntry> = rd
        .filter_map(Result::ok)
        .filter_map(|e| {
            let p = e.path();
            let id = fsutil::ident(&p)?;
            let bytes = if id.is_dir { fsutil::dir_size(&p, &never).unwrap_or(0) } else { id.size };
            Some(TrashEntry { name: e.file_name().to_string_lossy().into_owned(), bytes, is_dir: id.is_dir })
        })
        .collect();
    v.sort_by(|a, b| b.bytes.cmp(&a.bytes));
    Some(v)
}

/// Permanently removes everything in the Trash. Callers must have confirmed with the user.
pub fn empty_trash() -> TrashEmptyResult {
    let mut result = TrashEmptyResult { removed: 0, failed: vec![] };
    let trash = trash_path();
    let Ok(rd) = std::fs::read_dir(&trash) else {
        result.failed.push(SkippedItem { path: trash.to_string_lossy().into_owned(), reason: "Can't read the Trash. Grant Full Disk Access to Orbit and try again.".into() });
        return result;
    };
    for entry in rd.filter_map(Result::ok) {
        let p = entry.path();
        let r = match fsutil::ident(&p) {
            Some(id) if id.is_dir => std::fs::remove_dir_all(&p),
            _ => std::fs::remove_file(&p),
        };
        match r {
            Ok(_) => result.removed += 1,
            Err(e) => result.failed.push(SkippedItem { path: entry.file_name().to_string_lossy().into_owned(), reason: e.to_string() }),
        }
    }
    result
}
