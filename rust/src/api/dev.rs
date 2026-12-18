//! Developer / system cleanup scanning and the shared move-to-Trash executor.

use crate::api::types::*;
use crate::engine::{dev_scan, exec, fsutil};
use crate::frb_generated::StreamSink;
use std::collections::HashMap;
use std::sync::atomic::Ordering;

pub struct DevScanResult {
    pub items: Vec<DevItem>,
    pub skipped_count: i64,
    pub status: ScanStatus,
    /// Unix seconds.
    pub finished_at: i64,
}

pub enum DevEvent {
    Progress { items_found: i64, current: String },
    Done(DevScanResult),
}

pub enum CleanEvent {
    Progress { done: i64, total: i64, current: String },
    Done(Vec<DevItemResult>),
}

pub struct PutBackResult {
    pub restored: Vec<String>,
    pub blocked: i64,
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

#[flutter_rust_bridge::frb(sync)]
pub fn cancel_task(kind: TaskKind) {
    fsutil::flag(kind).store(true, Ordering::SeqCst);
}

/// Scans only `groups`. Read-only.
pub fn scan_dev(home: String, groups: Vec<DevGroup>, deep: bool, sink: StreamSink<DevEvent>) {
    fsutil::CANCEL_DEV.store(false, Ordering::SeqCst);
    let result = dev_scan::run(&home, &groups, deep, &|found, current| {
        let _ = sink.add(DevEvent::Progress { items_found: found, current });
    });
    let _ = sink.add(DevEvent::Done(result));
}

/// Moves reviewed items to the Trash after revalidating each one.
/// `blocked` maps item path -> reason; those are skipped untouched.
pub fn execute_dev_cleanup(
    items: Vec<DevItem>,
    home: String,
    extra_roots: Vec<String>,
    blocked: HashMap<String, String>,
    excluded: Vec<String>,
    sink: StreamSink<CleanEvent>,
) {
    fsutil::CANCEL_CLEAN.store(false, Ordering::SeqCst);
    let total = items.len() as i64;
    let mut results = Vec::with_capacity(items.len());
    for (i, item) in items.into_iter().enumerate() {
        if fsutil::cancelled(&fsutil::CANCEL_CLEAN) {
            results.push(DevItemResult { item, outcome: Outcome::Skipped("Cancelled before this item was reached".into()), trashed_path: None });
            continue;
        }
        let _ = sink.add(CleanEvent::Progress { done: i as i64, total, current: item.title.clone() });
        if let Some(why) = blocked.get(&item.path) {
            results.push(DevItemResult { item, outcome: Outcome::Skipped(why.clone()), trashed_path: None });
            continue;
        }
        let (outcome, landed) = exec::process_dev(&item, &home, &extra_roots, &excluded);
        results.push(DevItemResult { item, outcome, trashed_path: landed });
    }
    let _ = sink.add(CleanEvent::Progress { done: total, total, current: String::new() });
    let _ = sink.add(CleanEvent::Done(results));
}

/// Moves reviewed plain files (large files, duplicates, similar photos) to the Trash.
pub fn execute_file_cleanup(files: Vec<ScannedFile>, scope: String) -> Vec<FileResult> {
    files
        .into_iter()
        .map(|file| {
            let outcome = exec::process_file(&file, &scope);
            FileResult { file, outcome }
        })
        .collect()
}

/// Moves items from a finished cleanup back to where they were. Never overwrites anything.
pub fn put_back(pairs: Vec<PutBackPair>) -> PutBackResult {
    let mut restored = Vec::new();
    let mut blocked = 0;
    for p in pairs {
        let from = std::path::Path::new(&p.trashed_path);
        let to = std::path::Path::new(&p.original_path);
        if !from.exists() || to.exists() {
            blocked += 1;
            continue;
        }
        match std::fs::rename(from, to) {
            Ok(_) => restored.push(p.original_path),
            Err(_) => blocked += 1,
        }
    }
    PutBackResult { restored, blocked }
}

pub struct PutBackPair {
    pub trashed_path: String,
    pub original_path: String,
}
