# Features

Orbit reclaims disk space on macOS. Scans are read-only, every cleanup is reviewed first, and everything moves to the Trash so it can be restored.

## 1. Smart Care

- **Storage overview**: free space, used percentage and a usage bar for your startup volume.
- **Scan depth**: **Quick** (system junk, app caches, Mail downloads), **Developer** (Xcode, Gradle, npm, Docker, AI tools, project build folders), **Full** (everything plus app leftovers) and **Deep** (adds `~/.cache`, stale installers and Python/.NET build junk).
- **Results dashboard**: total found, how much is safe to regenerate, how much needs careful review, and category cards ranked by size.
- **Animated scan view** while a scan runs, with live progress.

![Smart Care](screenshots/smart-care.png)
![Scan in progress](screenshots/scan-in-progress.png)

## 2. System and developer cleanup

- **156 known locations** across Xcode, Homebrew, Node tooling (npm, Yarn, pnpm, Bun, Deno), Gradle, Maven, Python, Rust, Go, Docker, JetBrains, VS Code, Cursor, Claude Code, Mail, crash reports and more.
- **41 project-artifact rules** that find `node_modules`, `build`, `target`, `.dart_tool`, `Pods`, virtual environments and similar folders, but only when a marker file (for example `package.json`) proves what they belong to.
- **Leftovers**: support files of apps that are no longer installed (checked against Spotlight).
- **Risk labels**: every item is **Regenerable** (rebuilt by the tool) or **Review carefully** (may hold data you can't recreate). Nothing is selected by default.
- **Report-only items**: Docker's VM disk, Colima and OrbStack data are shown but can never be removed by Orbit.
- **Select Safe**, **Select All Regenerable**, and a per-category **Select All** that asks for confirmation when it includes "Review carefully" items.
- **Per-item menu**: Show in Finder, Copy path, Always leave this alone.

## 3. Safe cleanup

- **Review sheet** lists exactly what will move and how much space it represents.
- **Revalidation**: each item is checked again immediately before it moves. Anything that changed, moved, was replaced, or fell outside the scanned folder is skipped, never deleted.
- **Move to Trash only**; emptying the Trash is a separate, confirmed step.
- **Put Back All** restores everything from the last cleanup (needs Full Disk Access).
- **History** records every cleanup on this Mac.

## 4. Tools

- **Space Explorer**: sizes of the folders and files inside any folder, with drill-down.
- **Large & Old Files**: big or stale files, filtered by type, age and size, sortable by name, size or modified date.
- **Duplicate Finder**: identical files confirmed by content (size ➜ first 64 KB ➜ full BLAKE3 hash). One copy in each group always stays.
- **Similar Photos**: groups visually similar images using an on-device perceptual hash. Matches are suggestions only.
- **Uninstaller**: remove an app with its support files, containers and caches. Shows each app's real icon. Running apps are skipped.
- **App Updates**: installed apps with version and source (App Store or direct).
- **Trash Bins**: what's in your Trash, with a separate confirmed "Empty Trash".
- **Protection**: launch agents and daemons, flagging ones whose program is missing. Read-only; Orbit does not scan for malware.
- **Performance**: live memory breakdown, load average, uptime and thermal state. Measurements only.

![Performance](screenshots/performance.png)

## 5. Desktop experience

- **Command palette** (**⌘K**) for pages and actions.
- **Custom title bar**, resizable sidebar, status bar with live activity, free space and Trash size.
- **Dark and light themes** (or follow the system), three interface sizes, tile-friendly window.
- **Drag a folder** onto Space Explorer, Large & Old Files, Duplicate Finder or Similar Photos to use it.
- **Update check**: optionally asks GitHub once at launch whether a newer release exists.

![Command palette](screenshots/command-palette.png)
