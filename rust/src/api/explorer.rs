//! Space Explorer: sizes of the immediate children of a folder. Read-only.

use crate::engine::fsutil;
use crate::frb_generated::StreamSink;
use rayon::prelude::*;
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};

static GEN: AtomicU64 = AtomicU64::new(0);

pub struct ExplorerEntry {
    pub path: String,
    pub name: String,
    pub bytes: i64,
    pub is_dir: bool,
}

pub enum ExplorerEvent {
    Entry(ExplorerEntry),
    Done { unreadable: bool },
}

/// Starting a new listing cancels any listing still running.
pub fn explore_dir(dir: String, sink: StreamSink<ExplorerEvent>) {
    let mine = GEN.fetch_add(1, Ordering::SeqCst) + 1;
    let Ok(rd) = std::fs::read_dir(&dir) else {
        let _ = sink.add(ExplorerEvent::Done { unreadable: true });
        return;
    };
    let children: Vec<_> = rd.filter_map(Result::ok).map(|e| e.path()).collect();
    let stale = AtomicBool::new(false);
    children.par_iter().for_each(|child| {
        if GEN.load(Ordering::Relaxed) != mine { stale.store(true, Ordering::Relaxed); return; }
        let Some(id) = fsutil::ident(child) else { return };
        let bytes = if id.is_dir {
            // A throwaway flag per call; staleness is checked between children.
            let cancel = AtomicBool::new(false);
            match fsutil::dir_size(child, &cancel) { Some(s) => s, None => return }
        } else if id.is_file { id.size } else { return };
        if GEN.load(Ordering::Relaxed) != mine { return; }
        let _ = sink.add(ExplorerEvent::Entry(ExplorerEntry {
            path: child.to_string_lossy().into_owned(),
            name: Path::new(child).file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default(),
            bytes, is_dir: id.is_dir,
        }));
    });
    if GEN.load(Ordering::Relaxed) == mine && !stale.load(Ordering::Relaxed) {
        let _ = sink.add(ExplorerEvent::Done { unreadable: false });
    }
}
