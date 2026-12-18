//! Small file-system helpers shared by every scanner.

use crate::api::types::{FileKind, Ident, TaskKind};
use std::fs::Metadata;
use std::os::unix::fs::MetadataExt;
use std::path::Path;
use std::sync::atomic::{AtomicBool, Ordering};

pub static CANCEL_LARGE: AtomicBool = AtomicBool::new(false);
pub static CANCEL_DEV: AtomicBool = AtomicBool::new(false);
pub static CANCEL_DUP: AtomicBool = AtomicBool::new(false);
pub static CANCEL_PHOTO: AtomicBool = AtomicBool::new(false);
pub static CANCEL_CLEAN: AtomicBool = AtomicBool::new(false);

pub fn flag(kind: TaskKind) -> &'static AtomicBool {
    match kind {
        TaskKind::LargeFiles => &CANCEL_LARGE,
        TaskKind::Dev => &CANCEL_DEV,
        TaskKind::Duplicates => &CANCEL_DUP,
        TaskKind::Photos => &CANCEL_PHOTO,
        TaskKind::Cleanup => &CANCEL_CLEAN,
    }
}

pub fn cancelled(f: &AtomicBool) -> bool {
    f.load(Ordering::Relaxed)
}

/// System and virtual locations never descended into or removed.
pub const EXCLUDED_PATHS: &[&str] = &[
    "/System", "/Volumes", "/dev", "/usr", "/bin", "/sbin", "/cores", "/private/var/vm", "/private/etc",
    "/.Spotlight-V100", "/.fseventsd",
];

pub fn ident_from(m: &Metadata) -> Ident {
    Ident {
        device: m.dev() as i64,
        inode: m.ino() as i64,
        size: m.size() as i64,
        mtime_s: m.mtime(),
        mtime_ns: m.mtime_nsec(),
        is_file: m.file_type().is_file(),
        is_dir: m.file_type().is_dir(),
    }
}

/// `lstat`-based identity; never follows symbolic links.
pub fn ident(path: &Path) -> Option<Ident> {
    std::fs::symlink_metadata(path).ok().map(|m| ident_from(&m))
}

pub fn allocated(m: &Metadata) -> i64 {
    (m.blocks() as i64) * 512
}

pub fn modified_secs(path: &Path) -> i64 {
    std::fs::symlink_metadata(path).map(|m| m.mtime()).unwrap_or(0)
}

/// Total allocated size of a folder tree without following symlinks. `None` if cancelled.
pub fn dir_size(path: &Path, cancel: &AtomicBool) -> Option<i64> {
    let mut total = 0i64;
    let mut count = 0u32;
    for entry in walkdir::WalkDir::new(path).follow_links(false).into_iter().filter_map(Result::ok) {
        count += 1;
        if count % 512 == 0 && cancelled(cancel) {
            return None;
        }
        if entry.file_type().is_file() {
            if let Ok(m) = entry.metadata() {
                total += allocated(&m);
            }
        }
    }
    Some(total)
}

pub fn classify(ext: &str) -> FileKind {
    match ext.to_ascii_lowercase().as_str() {
        "mov" | "mp4" | "m4v" | "avi" | "mkv" | "wmv" | "flv" | "webm" | "mpg" | "mpeg" | "3gp" | "mts" | "m2ts" => FileKind::Video,
        "jpg" | "jpeg" | "png" | "gif" | "heic" | "heif" | "tiff" | "tif" | "bmp" | "webp" | "raw" | "cr2" | "nef" | "arw" | "dng" | "psd" | "svg" | "ico" => FileKind::Image,
        "mp3" | "m4a" | "aac" | "wav" | "flac" | "aiff" | "aif" | "ogg" | "opus" | "wma" | "caf" => FileKind::Audio,
        "zip" | "tar" | "gz" | "tgz" | "bz2" | "xz" | "7z" | "rar" | "dmg" | "iso" | "pkg" | "xip" | "img" | "sparseimage" | "sparsebundle" => FileKind::Archive,
        "pdf" | "txt" | "md" | "rtf" | "doc" | "docx" | "xls" | "xlsx" | "ppt" | "pptx" | "pages" | "numbers" | "key" | "csv" | "odt" | "ods" | "odp" | "json" | "xml" | "html" | "log" => FileKind::Document,
        _ => FileKind::Other,
    }
}

pub fn real_home() -> String {
    dirs::home_dir().map(|p| p.to_string_lossy().into_owned()).unwrap_or_else(|| "/".into())
}

pub fn is_excluded(path: &str, list: &[String]) -> bool {
    list.iter().any(|p| path == p || path.starts_with(&format!("{p}/")))
}
