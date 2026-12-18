# Orbit (Flutter + Rust)

A port of the SwiftUI app in [`../swiftui`](../swiftui). The UI is Flutter; every scan, hash and move-to-Trash runs in Rust, bridged with [`flutter_rust_bridge`](https://cjycode.com/flutter_rust_bridge/).

## Layout

```
rust/src/api/      functions and types exposed to Dart (one file per feature)
rust/src/engine/   scanning logic: catalog of cache locations, dev scanner, large-file scanner, executor, trashing
lib/core/          state (ChangeNotifier models), history, preferences
lib/ui/            shell, shared widgets, dialogs and one file per page (lib/ui/pages)
lib/src/rust/      GENERATED Dart bindings (do not edit)
```

## Run

```sh
. "$HOME/.cargo/env"                      # Rust toolchain
flutter run -d macos
```

After changing anything under `rust/src/api`, regenerate the bindings:

```sh
flutter_rust_bridge_codegen generate
```

## Tests

```sh
(cd rust && cargo test)                                      # Rust unit tests
flutter test integration_test/simple_test.dart -d macos      # Dart -> Rust end to end
```

## Feature parity with the SwiftUI app

| Feature | Status |
|---|---|
| Smart Care (Quick / Developer / Full / Deep strategies, storage ring, animated scan orb) | Ported |
| System, user cache, Mail, leftovers and developer cleanup (same catalog of ~140 locations and ~45 project-artifact rules, same risk labels, report-only items, marker re-checks) | Ported |
| Large & Old Files (filters, sort, retain-top-5,000, skipped-item report, drag-and-drop) | Ported |
| Space Explorer, Duplicate Finder (size → 64 KB hash → full hash), Uninstaller, App Updates, Trash Bins, Protection, Performance, History, Settings / exclusions | Ported |
| Review sheet → revalidate each item → move to Trash → report, "Put Back All" | Ported |

## Differences from the SwiftUI app

- **No App Sandbox.** Folder access is not granted per folder with security-scoped bookmarks; the app reads your home folder directly. Grant **Full Disk Access** for protected folders and the Trash. The entitlements disable the sandbox, so this build can't go on the Mac App Store.
- **Similar Photos** uses a 64-bit perceptual hash (difference hash + Hamming distance) instead of Apple's Vision feature prints. It handles JPEG, PNG, GIF, BMP, TIFF and WebP; **HEIC is not supported**. Matches are suggestions, as before.
- **Leftovers** ask Spotlight (`mdfind`) whether a bundle ID is installed, instead of LaunchServices.
- **Mac storage** shows Used / Available; the "purgeable" slice isn't available outside AppKit.
- **Performance** reads memory from `vm_stat`, and thermal state / Low Power Mode from `pmset`.
- **Trash moves** use `NSFileManager` through the `trash` crate (so Finder's "Put Back" still works). Where the item lands is found by diffing `~/.Trash`, which needs Full Disk Access; without it, "Put Back All" is unavailable.
