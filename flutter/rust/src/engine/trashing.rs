//! Moves items to the macOS Trash and reports where they landed.

use std::collections::HashSet;
use std::ffi::OsString;
use std::path::{Path, PathBuf};

fn trash_dir() -> PathBuf {
    dirs::home_dir().unwrap_or_default().join(".Trash")
}

fn names(dir: &Path) -> Option<HashSet<OsString>> {
    std::fs::read_dir(dir).ok().map(|rd| rd.filter_map(|e| e.ok().map(|e| e.file_name())).collect())
}

/// Trashes `path` using NSFileManager (so Finder's "Put Back" still works).
/// Returns the item's new location in the Trash when it can be determined.
pub fn trash_item(path: &Path) -> Result<Option<String>, String> {
    let dir = trash_dir();
    let before = names(&dir);
    let mut ctx = trash::TrashContext::default();
    #[cfg(target_os = "macos")]
    {
        use trash::macos::{DeleteMethod, TrashContextExtMacos};
        ctx.set_delete_method(DeleteMethod::NsFileManager);
    }
    ctx.delete(path).map_err(|e| e.to_string())?;
    let landed = match (before, names(&dir)) {
        (Some(b), Some(a)) => {
            let new: Vec<_> = a.difference(&b).collect();
            if new.len() == 1 { Some(dir.join(new[0]).to_string_lossy().into_owned()) } else { None }
        }
        _ => None,
    };
    Ok(landed)
}
