//! Large & Old Files scanner (port of FileScanner.swift). Read-only.

use crate::api::types::*;
use crate::engine::{fsutil, large};
use crate::frb_generated::StreamSink;
use std::sync::atomic::Ordering;

pub struct LargeResult {
    pub files: Vec<ScannedFile>,
    pub files_examined: i64,
    pub bytes_examined: i64,
    pub skipped_count: i64,
    pub skipped_sample: Vec<SkippedItem>,
    /// True when more candidates were found than `files` retains.
    pub truncated: bool,
    pub status: ScanStatus,
    pub finished_at: i64,
}

pub enum LargeEvent {
    Progress { files_examined: i64, bytes_examined: i64, current_folder: String },
    Done(LargeResult),
}

pub fn scan_large_files(root: String, sink: StreamSink<LargeEvent>) {
    fsutil::CANCEL_LARGE.store(false, Ordering::SeqCst);
    let result = large::run(&root, &|files, bytes, folder| {
        let _ = sink.add(LargeEvent::Progress { files_examined: files, bytes_examined: bytes, current_folder: folder });
    });
    let _ = sink.add(LargeEvent::Done(result));
}
