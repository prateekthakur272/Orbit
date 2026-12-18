//! Read-only system readings and small OS helpers. Orbit never changes system state from these.

use crate::engine::fsutil;
use std::process::Command;

pub struct MemorySnapshot {
    pub total: i64,
    pub wired: i64,
    pub active: i64,
    pub inactive: i64,
    pub compressed: i64,
    pub free: i64,
}

pub struct SystemSnapshot {
    pub cpu_cores: i64,
    pub cpu_logical: i64,
    pub load: Vec<f64>,
    pub uptime_secs: i64,
    pub thermal: String,
    pub low_power: Option<bool>,
}

pub struct StartupItem {
    pub plist_path: String,
    pub label: String,
    pub program: Option<String>,
    pub program_exists: bool,
    pub scope: String,
    pub runs_at_load: bool,
}

pub struct VolumeInfo {
    pub total: i64,
    pub available: i64,
}

#[flutter_rust_bridge::frb(sync)]
pub fn real_home() -> String {
    fsutil::real_home()
}

/// Whether this process can read TCC-protected locations (Full Disk Access).
pub fn has_full_disk_access() -> bool {
    std::fs::read_dir(format!("{}/Library/Safari", fsutil::real_home())).is_ok()
}

pub fn volume_info() -> Option<VolumeInfo> {
    let c = std::ffi::CString::new("/").ok()?;
    let mut s: libc::statvfs = unsafe { std::mem::zeroed() };
    if unsafe { libc::statvfs(c.as_ptr(), &mut s) } != 0 { return None; }
    let frsize = s.f_frsize as i64;
    Some(VolumeInfo { total: s.f_blocks as i64 * frsize, available: s.f_bavail as i64 * frsize })
}

fn sh(cmd: &str, args: &[&str]) -> Option<String> {
    Command::new(cmd).args(args).output().ok().filter(|o| o.status.success()).map(|o| String::from_utf8_lossy(&o.stdout).into_owned())
}

pub fn memory_snapshot() -> Option<MemorySnapshot> {
    let total: i64 = sh("sysctl", &["-n", "hw.memsize"])?.trim().parse().ok()?;
    let out = sh("vm_stat", &[])?;
    let page: i64 = out.lines().next()?.split("page size of").nth(1)?.trim().split_whitespace().next()?.parse().ok()?;
    let pages = |key: &str| -> i64 {
        out.lines().find(|l| l.starts_with(key)).and_then(|l| l.split(':').nth(1)).and_then(|v| v.trim().trim_end_matches('.').parse::<i64>().ok()).unwrap_or(0) * page
    };
    Some(MemorySnapshot {
        total,
        wired: pages("Pages wired down"),
        active: pages("Pages active"),
        inactive: pages("Pages inactive"),
        compressed: pages("Pages occupied by compressor"),
        free: pages("Pages free"),
    })
}

pub fn system_snapshot() -> SystemSnapshot {
    let la = sysinfo::System::load_average();
    let thermal = match sh("pmset", &["-g", "therm"]) {
        Some(t) => match t.lines().find(|l| l.contains("CPU_Speed_Limit")).and_then(|l| l.split('=').nth(1)).and_then(|v| v.trim().parse::<i64>().ok()) {
            Some(limit) if limit < 100 => "Throttled".to_string(),
            _ => "Normal".to_string(),
        },
        None => "Unavailable".to_string(),
    };
    let low_power = sh("pmset", &["-g"]).and_then(|t| t.lines().find(|l| l.contains("lowpowermode")).map(|l| l.trim().ends_with('1')));
    SystemSnapshot {
        cpu_cores: sysinfo::System::new().physical_core_count().unwrap_or(0) as i64,
        cpu_logical: std::thread::available_parallelism().map(|n| n.get() as i64).unwrap_or(0),
        load: vec![la.one, la.five, la.fifteen],
        uptime_secs: sysinfo::System::uptime() as i64,
        thermal,
        low_power,
    }
}

pub fn startup_items(home: String) -> Vec<StartupItem> {
    let dirs: Vec<(String, &str)> = vec![
        (format!("{home}/Library/LaunchAgents"), "User launch agent"),
        ("/Library/LaunchAgents".into(), "System-wide launch agent"),
        ("/Library/LaunchDaemons".into(), "System-wide launch daemon"),
    ];
    let mut items = vec![];
    for (dir, scope) in dirs {
        let Ok(rd) = std::fs::read_dir(&dir) else { continue };
        for e in rd.filter_map(Result::ok) {
            let p = e.path();
            if p.extension().map(|x| x != "plist").unwrap_or(true) { continue; }
            let Ok(plist::Value::Dictionary(d)) = plist::Value::from_file(&p) else { continue };
            let program = d.get("Program").and_then(|v| v.as_string()).map(String::from).or_else(|| {
                d.get("ProgramArguments").and_then(|v| v.as_array()).and_then(|a| a.first()).and_then(|v| v.as_string()).map(String::from)
            });
            items.push(StartupItem {
                plist_path: p.to_string_lossy().into_owned(),
                label: d.get("Label").and_then(|v| v.as_string()).map(String::from)
                    .unwrap_or_else(|| p.file_stem().map(|s| s.to_string_lossy().into_owned()).unwrap_or_default()),
                program_exists: program.as_ref().map(|x| std::path::Path::new(x).exists()).unwrap_or(true),
                program,
                scope: scope.into(),
                runs_at_load: d.get("RunAtLoad").and_then(|v| v.as_boolean()).unwrap_or(false),
            });
        }
    }
    items.sort_by(|a, b| (a.program_exists, &a.label).cmp(&(b.program_exists, &b.label)));
    items
}

pub fn reveal_in_finder(path: String) {
    let _ = Command::new("open").args(["-R", &path]).spawn();
}

pub fn open_url(url: String) {
    let _ = Command::new("open").arg(url).spawn();
}
