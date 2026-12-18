//! Installed-app inventory and the support files that belong to each app (port of AppInventory.swift).

use crate::api::types::*;
use crate::engine::fsutil::{self, dir_size, ident, modified_secs};
use std::path::{Path, PathBuf};
use std::sync::atomic::AtomicBool;

pub struct AppInfo {
    pub path: String,
    pub name: String,
    pub bundle_id: Option<String>,
    pub version: Option<String>,
    pub is_app_store: bool,
    pub bytes: i64,
    pub modified: i64,
    pub ident: Ident,
}

pub struct RelatedFile {
    pub item: DevItem,
    /// Matched by exact bundle identifier (strong) rather than by app name (weak).
    pub strong_match: bool,
}

pub fn application_roots() -> Vec<String> {
    vec!["/Applications".into(), format!("{}/Applications", fsutil::real_home())]
}

fn plist_str(d: &plist::Dictionary, key: &str) -> Option<String> {
    d.get(key).and_then(|v| v.as_string()).map(String::from)
}

pub fn installed_apps(roots: Vec<String>) -> Vec<AppInfo> {
    let never = AtomicBool::new(false);
    let mut apps: Vec<AppInfo> = vec![];
    for root in roots {
        let Ok(rd) = std::fs::read_dir(&root) else { continue };
        let children: Vec<PathBuf> = rd.filter_map(Result::ok).map(|e| e.path()).filter(|p| !p.file_name().map(|n| n.to_string_lossy().starts_with('.')).unwrap_or(false)).collect();
        let mut candidates = children.clone();
        // One level of grouping folders such as /Applications/Utilities.
        for child in &children {
            if child.extension().map(|e| e != "app").unwrap_or(true) && ident(child).map(|i| i.is_dir).unwrap_or(false) {
                if let Ok(rd) = std::fs::read_dir(child) {
                    candidates.extend(rd.filter_map(Result::ok).map(|e| e.path()));
                }
            }
        }
        for url in candidates {
            if url.extension().map(|e| e != "app").unwrap_or(true) { continue; }
            let Some(identity) = ident(&url) else { continue };
            if !identity.is_dir { continue; }
            let info = plist::Value::from_file(url.join("Contents/Info.plist")).ok().and_then(|v| v.into_dictionary());
            let bundle_id = info.as_ref().and_then(|d| plist_str(d, "CFBundleIdentifier"));
            // Apple apps are never uninstall candidates.
            if bundle_id.as_deref().map(|b| b.starts_with("com.apple.")).unwrap_or(false) { continue; }
            let name = info.as_ref().and_then(|d| plist_str(d, "CFBundleDisplayName").or_else(|| plist_str(d, "CFBundleName")))
                .unwrap_or_else(|| url.file_stem().map(|s| s.to_string_lossy().into_owned()).unwrap_or_default());
            let version = info.as_ref().and_then(|d| plist_str(d, "CFBundleShortVersionString").or_else(|| plist_str(d, "CFBundleVersion")));
            apps.push(AppInfo {
                path: url.to_string_lossy().into_owned(), name, bundle_id, version,
                is_app_store: url.join("Contents/_MASReceipt/receipt").exists(),
                bytes: dir_size(&url, &never).unwrap_or(0), modified: modified_secs(&url), ident: identity,
            });
        }
    }
    apps.sort_by(|a, b| b.bytes.cmp(&a.bytes));
    apps
}

/// Support files for `app` that exist under `home`. Exact bundle-ID matches are strong; name matches are weak.
pub fn related_files(app: AppInfo, home: String) -> Vec<RelatedFile> {
    let never = AtomicBool::new(false);
    let mut specs: Vec<(String, &str, bool, String)> = vec![];
    if let Some(id) = &app.bundle_id {
        let strong = "Matches this app's bundle identifier.";
        let s = |extra: &str| if extra.is_empty() { strong.to_string() } else { format!("{strong} {extra}") };
        specs.extend([
            (format!("Library/Application Support/{id}"), "Application Support", true, s("Contains the app's data.")),
            (format!("Library/Caches/{id}"), "Caches", true, s("Rebuildable cache.")),
            (format!("Library/Preferences/{id}.plist"), "Preferences", true, s("The app's settings.")),
            (format!("Library/Containers/{id}"), "Sandbox container", true, s("The app's sandboxed data.")),
            (format!("Library/Saved Application State/{id}.savedState"), "Saved window state", true, s("")),
            (format!("Library/HTTPStorages/{id}"), "HTTP storage", true, s("")),
            (format!("Library/WebKit/{id}"), "WebKit data", true, s("")),
            (format!("Library/Application Scripts/{id}"), "Application scripts", true, s("")),
            (format!("Library/Logs/{id}"), "Logs", true, s("")),
            (format!("Library/LaunchAgents/{id}.plist"), "Launch agent", true, s("May start a helper at login.")),
        ]);
    }
    let weak = "Matches the app's name only, so it might belong to something else.";
    specs.push((format!("Library/Application Support/{}", app.name), "Application Support (by name)", false, weak.into()));
    specs.push((format!("Library/Logs/{}", app.name), "Logs (by name)", false, weak.into()));

    let mut seen = std::collections::HashSet::new();
    let mut out = vec![];
    for (rel, title, strong, reason) in specs {
        let url = Path::new(&home).join(rel);
        let path = url.to_string_lossy().into_owned();
        if !seen.insert(path.clone()) { continue; }
        let Some(identity) = ident(&url) else { continue };
        if !(identity.is_dir || identity.is_file) { continue; }
        let size = if identity.is_dir { dir_size(&url, &never).unwrap_or(0) } else { identity.size };
        out.push(RelatedFile {
            item: DevItem {
                path, title: title.into(), tool: app.name.clone(), group: DevGroup::Leftovers,
                risk: if strong { DevRisk::Regenerable } else { DevRisk::Caution }, reason, bytes: size,
                modified: modified_secs(&url), ident: identity, required_marker: None, selectable: true,
            },
            strong_match: strong,
        });
    }
    out
}

/// The app bundle itself as a cleanup item.
pub fn app_item(app: AppInfo) -> DevItem {
    DevItem {
        path: app.path, title: format!("{}.app", app.name), tool: "Application".into(), group: DevGroup::Leftovers, risk: DevRisk::Caution,
        reason: "The application itself.".into(), bytes: app.bytes, modified: app.modified, ident: app.ident, required_marker: None, selectable: true,
    }
}

/// Whether any process is running from inside this app bundle.
pub fn is_app_running(app_path: String) -> bool {
    let mut sys = sysinfo::System::new();
    sys.refresh_processes();
    let prefix = format!("{}/", app_path.trim_end_matches('/'));
    sys.processes().values().any(|p| p.exe().map(|e| e.to_string_lossy().starts_with(&prefix)).unwrap_or(false))
}

/// The app's real icon as a 128px PNG, read from its bundle's `.icns`. `None` if it can't be found or decoded
/// (e.g. icons that only exist in an asset catalog); the caller shows a generic icon then.
pub fn app_icon_png(app_path: String) -> Option<Vec<u8>> {
    let res = Path::new(&app_path).join("Contents/Resources");
    let info = plist::Value::from_file(Path::new(&app_path).join("Contents/Info.plist")).ok().and_then(|v| v.into_dictionary());
    let mut candidates: Vec<PathBuf> = vec![];
    if let Some(name) = info.as_ref().and_then(|d| plist_str(d, "CFBundleIconFile")) {
        candidates.push(if name.ends_with(".icns") { res.join(&name) } else { res.join(format!("{name}.icns")) });
    }
    if let Some(name) = info.as_ref().and_then(|d| plist_str(d, "CFBundleIconName")) {
        candidates.push(res.join(format!("{name}.icns")));
    }
    if let Ok(rd) = std::fs::read_dir(&res) {
        let mut any: Vec<PathBuf> = rd.filter_map(Result::ok).map(|e| e.path()).filter(|p| p.extension().map(|e| e == "icns").unwrap_or(false)).collect();
        any.sort();
        candidates.extend(any);
    }
    for file in candidates {
        let Ok(f) = std::fs::File::open(&file) else { continue };
        let Ok(family) = icns::IconFamily::read(std::io::BufReader::new(f)) else { continue };
        // Prefer the smallest image that is at least 128px, otherwise the largest available.
        let mut types = family.available_icons();
        types.sort_by_key(|t| t.pixel_width());
        let pick = types.iter().find(|t| t.pixel_width() >= 128).or(types.last()).copied();
        let Some(t) = pick else { continue };
        let Ok(img) = family.get_icon_with_type(t) else { continue };
        let mut png = vec![];
        if img.write_png(&mut png).is_err() { continue; }
        // Normalise to 128px so the Dart side keeps small, uniform images.
        if let Ok(dynimg) = image::load_from_memory(&png) {
            let small = dynimg.resize(128, 128, image::imageops::FilterType::Lanczos3);
            let mut out = std::io::Cursor::new(vec![]);
            if small.write_to(&mut out, image::ImageFormat::Png).is_ok() { return Some(out.into_inner()); }
        }
        return Some(png);
    }
    None
}
