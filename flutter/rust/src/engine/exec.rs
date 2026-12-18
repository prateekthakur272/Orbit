//! Revalidating executors. Each item is re-checked immediately before it is moved.

use crate::api::types::*;
use crate::engine::{fsutil, trashing};
use std::path::Path;

pub fn protection_reason(path: &str) -> Option<&'static str> {
    for p in fsutil::EXCLUDED_PATHS {
        if path == *p || path.starts_with(&format!("{p}/")) {
            return Some("Protected system location");
        }
    }
    if path.split('/').any(|c| c.ends_with(".app")) {
        return Some("Inside an app bundle; removing it could break the app");
    }
    None
}

pub fn process_file(file: &ScannedFile, scope: &str) -> Outcome {
    let scope = scope.trim_end_matches('/');
    if !file.path.starts_with(&format!("{scope}/")) {
        return Outcome::Skipped("Outside the scanned folder".into());
    }
    if let Some(why) = protection_reason(&file.path) {
        return Outcome::Skipped(why.into());
    }
    let Some(now) = fsutil::ident(Path::new(&file.path)) else {
        return Outcome::Skipped("No longer exists at this location".into());
    };
    if !now.is_file {
        return Outcome::Skipped("No longer a regular file".into());
    }
    if now != file.ident {
        return Outcome::Skipped("Changed since the scan".into());
    }
    match trashing::trash_item(Path::new(&file.path)) {
        Ok(_) => Outcome::Completed,
        Err(e) => Outcome::Failed(e),
    }
}

pub fn process_dev(item: &DevItem, home: &str, extra_roots: &[String], excluded: &[String]) -> (Outcome, Option<String>) {
    if !item.selectable {
        return (Outcome::Skipped("Orbit only reports this item and never removes it".into()), None);
    }
    if fsutil::is_excluded(&item.path, excluded) {
        return (Outcome::Skipped("In a folder you excluded in Settings".into()), None);
    }
    let roots: Vec<&str> = std::iter::once(home).chain(extra_roots.iter().map(String::as_str)).collect();
    if !roots.iter().any(|r| item.path.starts_with(&format!("{}/", r.trim_end_matches('/')))) {
        return (Outcome::Skipped("Outside the folders Orbit may modify".into()), None);
    }
    let is_app_leftover = item.group == DevGroup::Leftovers && item.path.ends_with(".app");
    if let Some(why) = protection_reason(&item.path) {
        if !is_app_leftover {
            return (Outcome::Skipped(why.into()), None);
        }
    }
    let p = Path::new(&item.path);
    let Some(now) = fsutil::ident(p) else {
        return (Outcome::Skipped("No longer exists at this location".into()), None);
    };
    if item.ident.is_file {
        if now != item.ident {
            return (Outcome::Skipped("Changed since the scan".into()), None);
        }
    } else {
        if !now.is_dir {
            return (Outcome::Skipped("No longer a folder (it may be a link now)".into()), None);
        }
        if now.device != item.ident.device || now.inode != item.ident.inode {
            return (Outcome::Skipped("Replaced since the scan".into()), None);
        }
    }
    if let Some(marker) = &item.required_marker {
        if !Path::new(marker).exists() {
            let name = Path::new(marker).file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
            return (Outcome::Skipped(format!("Project file {name} is gone, so this may no longer be a build folder")), None);
        }
    }
    match trashing::trash_item(p) {
        Ok(landed) => (Outcome::Completed, landed),
        Err(e) => (Outcome::Failed(e), None),
    }
}
