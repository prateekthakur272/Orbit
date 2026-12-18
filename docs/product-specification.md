# Product specification

## Summary

Orbit is a native-feeling macOS app that finds what is using disk space and moves reviewed items to the Trash. It is built with Flutter (UI) and Rust (scanning and cleanup). It replaces the original SwiftUI version, whose code is now only in git history.

## Goals

- Show exactly what is taking space, with a plain-language reason for every item.
- Make cleanup safe: read-only scans, an explicit review, revalidation, Trash only, easy undo.
- Cover everyday junk and the large caches developers accumulate (Xcode, package managers, build folders, AI tools).
- Stay private and offline apart from an optional update check.

## Non-goals

- Malware scanning, "memory boosting" or any claim that the Mac is "protected". Protection and Performance pages are read-only information.
- Cloud sync, accounts or telemetry.
- Deleting data permanently as part of cleanup.
- Managing Docker, VMs or databases: Orbit reports them and tells you how to reclaim space with the right tool.

## Users

Mac users who want more free space, and developers whose caches, simulators and `node_modules` folders grow into tens of gigabytes.

## Functional requirements

| Area | Requirement |
|---|---|
| Smart Care | Four scan depths; storage overview; results by category with safe vs review totals |
| Catalog | 156 known locations and 41 artifact rules; each has a tool, reason, risk label and selectability |
| Leftovers | Support files of uninstalled apps, verified against Spotlight; always "Review carefully" |
| Cleanup | Review ➜ revalidate ➜ move to Trash ➜ report; Put Back; History |
| Large & Old Files | Folder or whole-Mac scan; filters; keep the largest 5,000; skip cloud placeholders and symlinks |
| Duplicates | Size ➜ first 64 KB ➜ full BLAKE3; hard links counted once; one copy always kept |
| Similar Photos | Perceptual hash (dHash), JPEG/PNG/GIF/BMP/TIFF/WebP, up to 2,500 photos |
| Uninstaller | Real app icons; strong vs weak related-file matches; skip running apps |
| Trash | Inspect; separate confirmed permanent empty |
| System | Startup items, memory, load, uptime, thermal state |
| Settings | Theme, interface size, default scan strategy, exclusions, update check, reset |
| Shell | Custom title bar, command palette, status bar, resizable sidebar, tiling-friendly window |

## Safety requirements

See the [engineering guidelines](guidelines.md#safety-rules-never-relax-these). In short: read-only scans, no permanent deletion, revalidation, protected locations, exclusions honoured twice, honest risk labels, no data leaves the Mac.

## Platform and permissions

- macOS 12 or later, Apple Silicon and Intel.
- Not sandboxed. Full Disk Access is recommended for protected folders and the Trash.
- Windows, Linux and web runners exist in the project but the cleanup catalog and Trash behaviour target macOS.

## Differences from the earlier SwiftUI version

| Area | SwiftUI version | Flutter + Rust version |
|---|---|---|
| Folder access | App Sandbox with security-scoped bookmarks | No sandbox; Full Disk Access |
| Similar Photos | Apple Vision feature prints (includes HEIC) | Perceptual hash; no HEIC |
| Leftovers | LaunchServices | Spotlight (`mdfind`) |
| Mac storage | Used / Purgeable / Available | Used / Available |
| Distribution | Mac App Store capable | Direct download (ad-hoc signed) |

## Quality bar

- Rust unit tests and Dart ➜ Rust integration tests pass; analysis has no errors or warnings.
- The main screens render correctly at 720×520 and at full size, in dark and light.
- A release build is universal and launches with the right bundle id and version.
