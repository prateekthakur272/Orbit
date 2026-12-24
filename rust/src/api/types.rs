//! Shared data types crossing the Dart/Rust boundary.

/// Snapshot of a file's identity from `lstat`, used to detect changes between scan and cleanup.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Ident {
    pub device: i64,
    pub inode: i64,
    pub size: i64,
    pub mtime_s: i64,
    pub mtime_ns: i64,
    pub is_file: bool,
    pub is_dir: bool,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum FileKind {
    Video,
    Image,
    Audio,
    Archive,
    Document,
    Other,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ScannedFile {
    pub path: String,
    pub name: String,
    pub kind: FileKind,
    /// Size on disk (allocated).
    pub allocated: i64,
    pub logical: i64,
    /// Unix seconds.
    pub modified: i64,
    pub ident: Ident,
}

#[derive(Clone, Debug, PartialEq)]
pub enum ScanStatus {
    Completed,
    Cancelled,
    Failed(String),
}

#[derive(Clone, Debug, PartialEq)]
pub struct SkippedItem {
    pub path: String,
    pub reason: String,
}

#[derive(Clone, Debug, PartialEq)]
pub enum Outcome {
    Completed,
    Skipped(String),
    Failed(String),
}

#[derive(Clone, Debug, PartialEq)]
pub struct FileResult {
    pub file: ScannedFile,
    pub outcome: Outcome,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum TaskKind {
    LargeFiles,
    Dev,
    Duplicates,
    Photos,
    Cleanup,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum DevGroup {
    Agents,
    Xcode,
    Brew,
    Node,
    Docker,
    AndroidStudio,
    BuildTools,
    Projects,
    Deep,
    SystemJunk,
    UserCache,
    MailFiles,
    Leftovers,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DevRisk {
    /// Rebuilt or re-downloaded automatically by the tool.
    Regenerable,
    /// May contain data that can't be recreated.
    Caution,
}

#[derive(Clone, Debug, PartialEq)]
pub struct DevItem {
    pub path: String,
    pub title: String,
    pub tool: String,
    pub group: DevGroup,
    pub risk: DevRisk,
    pub reason: String,
    pub bytes: i64,
    pub modified: i64,
    pub ident: Ident,
    /// For project artifacts: a sibling file that must still exist at cleanup time.
    pub required_marker: Option<String>,
    /// False for items Orbit only reports (e.g. Docker's VM disk).
    pub selectable: bool,
}

#[derive(Clone, Debug, PartialEq)]
pub struct DevItemResult {
    pub item: DevItem,
    pub outcome: Outcome,
    /// Where the item sits in the Trash after a successful move, when known.
    pub trashed_path: Option<String>,
}
