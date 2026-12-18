//! Read-only scanner for developer caches, system junk, leftovers and project build artifacts
//! (port of DevScanner.swift).

use crate::api::dev::DevScanResult;
use crate::api::types::*;
use crate::engine::catalog::{self, ArtifactRule};
use crate::engine::fsutil::{self, dir_size, ident, modified_secs, CANCEL_DEV};
use rayon::prelude::*;
use std::collections::{HashMap, HashSet};
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::{AtomicI64, Ordering};

const CHILD_MINIMUM_BYTES: i64 = 5_000_000;
const STALE_INSTALLER_DAYS: i64 = 30;
const PACKAGE_EXTS: &[&str] = &["app", "framework", "bundle", "plugin", "xcodeproj", "xcworkspace", "photoslibrary", "kext", "appex", "lproj", "rtfd", "pages", "numbers", "key"];

type Progress<'a> = &'a (dyn Fn(i64, String) + Sync);

fn now_secs() -> i64 {
    std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs() as i64).unwrap_or(0)
}

fn is_cancelled() -> bool {
    fsutil::cancelled(&CANCEL_DEV)
}

pub fn run(home: &str, groups: &[DevGroup], deep: bool, progress: Progress) -> DevScanResult {
    let groups: HashSet<DevGroup> = groups.iter().copied().collect();
    let mut result = DevScanResult { items: vec![], skipped_count: 0, status: ScanStatus::Completed, finished_at: now_secs() };
    if let Err(e) = std::fs::read_dir(home) {
        result.status = ScanStatus::Failed(format!("Orbit can't read your home folder ({e}). Grant access and try again."));
        return result;
    }
    let home_p = Path::new(home);
    let found = AtomicI64::new(0);

    // 1. Known locations (sized in parallel).
    let locs: Vec<_> = catalog::locations().iter().filter(|l| groups.contains(&l.group)).collect();
    let known: Vec<Option<DevItem>> = locs
        .par_iter()
        .map(|loc| {
            if is_cancelled() { return None; }
            let p = home_p.join(&loc.rel);
            let id = ident(&p)?;
            if !id.is_dir { return None; }
            progress(found.load(Ordering::Relaxed), loc.title.clone());
            let size = dir_size(&p, &CANCEL_DEV)?;
            if size == 0 { return None; }
            found.fetch_add(1, Ordering::Relaxed);
            Some(DevItem {
                path: p.to_string_lossy().into_owned(), title: loc.title.clone(), tool: loc.tool.clone(), group: loc.group,
                risk: loc.risk, reason: loc.reason.clone(), bytes: size, modified: modified_secs(&p), ident: id,
                required_marker: None, selectable: loc.selectable,
            })
        })
        .collect();
    let mut items: Vec<DevItem> = known.into_iter().flatten().collect();
    let mut cancelled = is_cancelled();

    let covered: HashSet<String> = catalog::locations().iter().map(|l| home_p.join(&l.rel).to_string_lossy().into_owned()).collect();

    // 2. Project artifacts.
    if !cancelled && groups.contains(&DevGroup::Projects) {
        cancelled = find_artifacts(home_p, deep, &mut items, &mut result.skipped_count, progress);
    }
    // 3. Per-app folders.
    if !cancelled && groups.contains(&DevGroup::UserCache) {
        cancelled = scan_children(
            &home_p.join("Library/Caches"), "Library/Caches", &covered, DevGroup::UserCache, "App cache", DevRisk::Caution, CHILD_MINIMUM_BYTES,
            "An app's cache folder. Apps normally rebuild these, but Orbit can't verify what this app stores. Quit the app first.",
            &mut items, progress);
    }
    if !cancelled && groups.contains(&DevGroup::SystemJunk) {
        cancelled = scan_children(
            &home_p.join("Library/Logs"), "Library/Logs", &covered, DevGroup::SystemJunk, "App logs", DevRisk::Regenerable, 1_000_000,
            "Diagnostic logs. Apps recreate them as needed.", &mut items, progress);
    }
    if !cancelled && groups.contains(&DevGroup::Deep) && deep {
        cancelled = scan_children(
            &home_p.join(".cache"), ".cache", &covered, DevGroup::Deep, "Tool cache", DevRisk::Caution, CHILD_MINIMUM_BYTES,
            "A tool's cache under ~/.cache. Usually rebuildable, but Orbit can't verify what this tool stores.", &mut items, progress);
        if !cancelled {
            cancelled = scan_installers(home_p, &mut items);
        }
    }
    if !cancelled && groups.contains(&DevGroup::Leftovers) {
        cancelled = scan_leftovers(home_p, &mut items, progress);
    }

    items.sort_by(|a, b| b.bytes.cmp(&a.bytes));
    result.items = items;
    result.status = if cancelled { ScanStatus::Cancelled } else { ScanStatus::Completed };
    result.finished_at = now_secs();
    result
}

#[allow(clippy::too_many_arguments)]
fn scan_children(dir: &Path, label: &str, covered: &HashSet<String>, group: DevGroup, tool: &str, risk: DevRisk, minimum: i64,
                 reason: &str, items: &mut Vec<DevItem>, progress: Progress) -> bool {
    let Ok(rd) = std::fs::read_dir(dir) else { return false };
    for entry in rd.filter_map(Result::ok) {
        if is_cancelled() { return true; }
        let child = entry.path();
        let name = entry.file_name().to_string_lossy().into_owned();
        if name.starts_with("com.apple.") || name == ".DS_Store" || covered.contains(child.to_string_lossy().as_ref()) { continue; }
        let Some(id) = ident(&child) else { continue };
        if !id.is_dir { continue; }
        progress(items.len() as i64, format!("{label}/{name}"));
        let Some(size) = dir_size(&child, &CANCEL_DEV) else { return true };
        if size < minimum { continue; }
        items.push(DevItem {
            path: child.to_string_lossy().into_owned(), title: name, tool: tool.into(), group, risk, reason: reason.into(),
            bytes: size, modified: modified_secs(&child), ident: id, required_marker: None, selectable: true,
        });
    }
    false
}

fn scan_installers(home: &Path, items: &mut Vec<DevItem>) -> bool {
    let cutoff = now_secs() - STALE_INSTALLER_DAYS * 86_400;
    let Ok(rd) = std::fs::read_dir(home.join("Downloads")) else { return false };
    for entry in rd.filter_map(Result::ok) {
        if is_cancelled() { return true; }
        let file = entry.path();
        let ext = file.extension().map(|e| e.to_string_lossy().to_lowercase()).unwrap_or_default();
        if !["dmg", "pkg", "iso", "xip"].contains(&ext.as_str()) { continue; }
        let Some(id) = ident(&file) else { continue };
        if !id.is_file || id.size < 1_000_000 { continue; }
        let modified = modified_secs(&file);
        if modified > cutoff { continue; }
        items.push(DevItem {
            path: file.to_string_lossy().into_owned(), title: entry.file_name().to_string_lossy().into_owned(), tool: "Downloads".into(),
            group: DevGroup::Deep, risk: DevRisk::Caution,
            reason: format!("Installer untouched for over {STALE_INSTALLER_DAYS} days. It may be the only copy you have, so check before removing."),
            bytes: id.size, modified, ident: id, required_marker: None, selectable: true,
        });
    }
    false
}

// MARK: Leftovers

const LEFTOVER_FOLDERS: &[&str] = &[
    "Library/Application Support", "Library/Caches", "Library/Preferences", "Library/Containers",
    "Library/Saved Application State", "Library/HTTPStorages", "Library/WebKit", "Library/Application Scripts",
];

/// Reverse-DNS names with at least three components, e.g. `com.vendor.App`.
pub fn bundle_identifier_from_entry_name(name: &str) -> Option<String> {
    use std::sync::OnceLock;
    static RE: OnceLock<regex::Regex> = OnceLock::new();
    let re = RE.get_or_init(|| regex::Regex::new(r"^[A-Za-z0-9-]+(\.[A-Za-z0-9_-]+){2,}$").unwrap());
    let mut id = name.to_string();
    for suffix in [".plist", ".savedState", ".binarycookies"] {
        if let Some(stripped) = id.strip_suffix(suffix) { id = stripped.to_string(); }
    }
    if !re.is_match(&id) || id.starts_with("com.apple.") || id.starts_with("group.") { return None; }
    Some(id)
}

/// Asks Spotlight whether an app with this bundle identifier is installed anywhere.
pub fn is_installed(bundle_id: &str) -> bool {
    if bundle_id.chars().any(|c| c == '\'' || c == '"' || c == '\\') { return true; }
    Command::new("mdfind")
        .arg(format!("kMDItemCFBundleIdentifier == '{bundle_id}'"))
        .output()
        .map(|o| !o.stdout.is_empty())
        // If we can't tell, assume installed so nothing is wrongly flagged.
        .unwrap_or(true)
}

fn scan_leftovers(home: &Path, items: &mut Vec<DevItem>, progress: Progress) -> bool {
    let mut found: Vec<DevItem> = vec![];
    let mut cache: HashMap<String, bool> = HashMap::new();
    for folder in LEFTOVER_FOLDERS {
        let Ok(rd) = std::fs::read_dir(home.join(folder)) else { continue };
        for entry in rd.filter_map(Result::ok) {
            if is_cancelled() { return true; }
            let child = entry.path();
            let name = entry.file_name().to_string_lossy().into_owned();
            let Some(id) = bundle_identifier_from_entry_name(&name) else { continue };
            let installed = *cache.entry(id.clone()).or_insert_with(|| is_installed(&id));
            if installed { continue; }
            let Some(identity) = ident(&child) else { continue };
            if !(identity.is_dir || identity.is_file) { continue; }
            progress(found.len() as i64, name.clone());
            let size = if identity.is_dir { dir_size(&child, &CANCEL_DEV).unwrap_or(0) } else { identity.size };
            found.push(DevItem {
                path: child.to_string_lossy().into_owned(), title: name,
                tool: Path::new(folder).file_name().unwrap().to_string_lossy().into_owned(), group: DevGroup::Leftovers, risk: DevRisk::Caution,
                reason: format!("Belongs to “{id}”, which macOS can't find as an installed app. It may hold that app's settings or data, and the app might be on an external drive."),
                bytes: size, modified: modified_secs(&child), ident: identity, required_marker: None, selectable: true,
            });
        }
    }
    found.sort_by(|a, b| b.bytes.cmp(&a.bytes));
    items.extend(found.into_iter().take(300));
    false
}

// MARK: Project artifacts

fn find_marker(markers: &[&str], base: &Path) -> Option<PathBuf> {
    for marker in markers {
        if let Some(ext) = marker.strip_prefix("*.") {
            if let Ok(rd) = std::fs::read_dir(base) {
                for e in rd.filter_map(Result::ok) {
                    if e.path().extension().map(|x| x.to_string_lossy() == ext).unwrap_or(false) {
                        return Some(e.path());
                    }
                }
            }
        } else if base.join(marker).exists() {
            return Some(base.join(marker));
        }
    }
    None
}

fn find_artifacts(home: &Path, deep: bool, items: &mut Vec<DevItem>, skipped: &mut i64, progress: Progress) -> bool {
    let mut rules: HashMap<&str, Vec<&ArtifactRule>> = HashMap::new();
    for r in catalog::artifact_rules().iter().filter(|r| deep || !r.deep_only) {
        rules.entry(r.folder).or_default().push(r);
    }
    let skip_top = ["Library", ".Trash", "Applications", "Movies", "Music", "Pictures"];
    let mut it = walkdir::WalkDir::new(home).follow_links(false).into_iter();
    let mut visited = 0u32;
    loop {
        let entry = match it.next() {
            None => break,
            Some(Err(_)) => { *skipped += 1; continue; }
            Some(Ok(e)) => e,
        };
        visited += 1;
        if visited % 256 == 0 && is_cancelled() { return true; }
        if !entry.file_type().is_dir() || entry.depth() == 0 { continue; }
        let name = entry.file_name().to_string_lossy().into_owned();
        let level = entry.depth();
        let is_pkg = entry.path().extension().map(|e| PACKAGE_EXTS.contains(&e.to_string_lossy().as_ref())).unwrap_or(false);
        if (level == 1 && skip_top.contains(&name.as_str())) || name == ".git" || (name.starts_with('.') && !rules.contains_key(name.as_str())) || level > 10 || is_pkg {
            it.skip_current_dir();
            continue;
        }
        let Some(candidates) = rules.get(name.as_str()) else { continue };
        let url = entry.path();
        let parent = url.parent().unwrap_or(home);
        for rule in candidates {
            let base = if rule.marker_inside { url } else { parent };
            let Some(marker) = find_marker(rule.markers, base) else { continue };
            it.skip_current_dir();
            let Some(identity) = ident(url) else { break };
            if !identity.is_dir { break; }
            let parent_name = parent.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
            progress(items.len() as i64, format!("{parent_name}/{name}"));
            let Some(size) = dir_size(url, &CANCEL_DEV) else { return true };
            if size > 0 {
                items.push(DevItem {
                    path: url.to_string_lossy().into_owned(), title: format!("{parent_name}/{name}"), tool: rule.tool.into(),
                    group: DevGroup::Projects, risk: DevRisk::Regenerable, reason: rule.reason.into(), bytes: size,
                    modified: modified_secs(url), ident: identity,
                    required_marker: if rule.marker_inside { None } else { Some(marker.to_string_lossy().into_owned()) }, selectable: true,
                });
            }
            break;
        }
    }
    false
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn bundle_ids_need_three_components_and_skip_apple() {
        assert_eq!(bundle_identifier_from_entry_name("com.vendor.App").as_deref(), Some("com.vendor.App"));
        assert_eq!(bundle_identifier_from_entry_name("com.vendor.App.plist").as_deref(), Some("com.vendor.App"));
        assert_eq!(bundle_identifier_from_entry_name("com.vendor.App.savedState").as_deref(), Some("com.vendor.App"));
        assert_eq!(bundle_identifier_from_entry_name("Spotify"), None);
        assert_eq!(bundle_identifier_from_entry_name("vendor.App"), None);
        assert_eq!(bundle_identifier_from_entry_name("com.apple.Safari"), None);
        assert_eq!(bundle_identifier_from_entry_name("group.com.vendor.App"), None);
    }

    #[test]
    fn markers_match_by_name_or_extension() {
        let dir = std::env::temp_dir().join(format!("orbit_marker_{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::fs::write(dir.join("package.json"), "{}").unwrap();
        std::fs::write(dir.join("app.py"), "").unwrap();
        assert!(find_marker(&["package.json"], &dir).is_some());
        assert!(find_marker(&["*.py"], &dir).is_some());
        assert!(find_marker(&["Cargo.toml", "*.rs"], &dir).is_none());
        std::fs::remove_dir_all(dir).unwrap();
    }
}
