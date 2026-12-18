# Orbit

A macOS app for reclaiming disk space and keeping your Mac tidy. Orbit scans your system, shows you exactly what is taking up room, and moves cleanup candidates to the Trash so you can review before anything is gone for good.

Built with **Flutter** (UI) and **Rust** (scanning and cleanup), bridged with [`flutter_rust_bridge`](https://cjycode.com/flutter_rust_bridge/).

<p align="center">
  <img src="docs/screenshots/smart-care.png" alt="Orbit Smart Care" width="900">
</p>

## Features

- **Smart Care**: one-click scan across the common junk categories, at four depths (Quick, Developer, Full, Deep).
- **System cleanup**: system junk (logs, crash reports), user caches, Mail attachments and leftovers from uninstalled apps.
- **Developer cleanup**: Xcode (DerivedData, device support, simulators, archives), Homebrew, Node tooling (npm, Yarn, pnpm, Bun, Deno), Docker caches, language toolchains (Gradle, Maven, Python, Rust, Go), AI apps and editors, and project build artifacts such as `node_modules`, `build` and `target`.
- **Space Explorer**: visualize where your disk space is going.
- **Large & Old Files**: find big files you haven't touched in a while.
- **Duplicate Finder** and **Similar Photos**: reclaim space from copies and near-copies.
- **Uninstaller**: remove apps together with their support files, containers and caches.
- **App Updates**, **Trash Bins**, **Protection**, **Performance** and **History** views.
- **Command palette** (`⌘K`), custom title bar, dark and light themes.

> Scans are read-only. Every cleanup shows a review first, each item is re-checked right before it moves, and everything goes to the Trash so it can be put back. Docker container data is shown but never removed.

## Install

Download the latest `.dmg` or `.pkg` from the [Releases page](https://github.com/prateekthakur272/Orbit/releases/latest). Builds are universal (Apple Silicon and Intel) and signed ad hoc, so macOS asks you to confirm the first launch (right-click **Orbit** ▸ **Open**). Requires macOS 12 or later.

## Build and run

You need Xcode, [Flutter](https://docs.flutter.dev/get-started/install/macos) (stable) and [Rust](https://rustup.rs) with both Apple targets (`rustup target add aarch64-apple-darwin x86_64-apple-darwin`).

```sh
git clone https://github.com/prateekthakur272/Orbit.git
cd Orbit
flutter pub get
flutter run -d macos
```

After changing anything under `rust/src/api`, regenerate the bridge with `flutter_rust_bridge_codegen generate`. See [Building and releasing](docs/building-and-releasing.md).

## Permissions

Orbit is not sandboxed (a disk cleaner has to read `~/Library`). Grant **Full Disk Access** so protected folders (Mail, Safari, Photos) and your Trash can be read: **System Settings ▸ Privacy & Security ▸ Full Disk Access**, then reopen Orbit. Without it Orbit still works but results are incomplete and *Put Back* is unavailable.

## Tests

```sh
(cd rust && cargo test)                                    # Rust unit tests
flutter analyze --no-fatal-infos                           # static analysis
flutter test integration_test/simple_test.dart -d macos    # Dart -> Rust, end to end
```

## Documentation

- [User manual](docs/user-manual.md), [Getting started](docs/getting-started.md), [Features](docs/features.md), [Keyboard shortcuts](docs/keyboard-shortcuts.md), [Troubleshooting](docs/troubleshooting.md)
- [Architecture](docs/ARCHITECTURE.md), [Project structure](docs/project-structure.md), [Engineering guidelines](docs/guidelines.md), [Building and releasing](docs/building-and-releasing.md), [Contributing](docs/contributing.md), [Product specification](docs/product-specification.md)

## History

Orbit began as a SwiftUI app. That version was replaced by this Flutter + Rust one; its code remains available in the git history.
