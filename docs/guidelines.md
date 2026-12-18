# Engineering guidelines

## Safety rules (never relax these)

1. **Scans are read-only.** A scan must not create, modify or delete anything.
2. **Never delete.** Cleanup moves to the Trash. Permanent removal exists only in `empty_trash` and must stay a separate, confirmed user action.
3. **Revalidate before acting.** Re-check every item right before it moves; skip (with a reason) rather than guess.
4. **Protect the system.** `/System`, `/usr`, `/Volumes` and similar locations, and anything inside a `.app` bundle (except an app being uninstalled), are never candidates.
5. **Honour exclusions** at scan time and again at move time.
6. **Label risk honestly.** New catalog entries are **Regenerable** only if the tool recreates them without data loss; otherwise **Review carefully**. Anything that could destroy a container, VM or database is **report-only** (`selectable: false`).
7. **Nothing leaves the Mac.** The only network call is the optional update check.

## Architecture

- Rust computes, Dart renders. Don't put file-system logic in Dart.
- `rust/src/engine/` doesn't depend on the bridge types beyond `api::types`; keep logic testable with plain `cargo test`.
- Models in `lib/core/` never import widgets. Pages own their dialogs.
- Keep generated code out of reviews: `lib/src/rust/**` and `rust/src/frb_generated.rs` come from `flutter_rust_bridge_codegen generate`.

## Rust

- Long loops check the task's cancel flag (`fsutil::cancelled`) at least every few hundred entries.
- Don't follow symlinks; count hard links once (inode set) when summing or comparing files.
- Use `rayon` for independent per-item work; throttle progress events.
- Return `i64` for sizes and unix seconds for dates (they cross the bridge as `int`).
- Add a unit test for pure logic and an integration test (below) for behaviour that crosses the bridge.

## Dart and UI

- Colours come from `context.pal`; never hard-code a colour that should follow the theme.
- Use the shared widgets (`Btn`, `IconBtn`, `AppSwitch`, `PickerButton`, `SearchField`, `ContextMenu`) instead of Material dropdowns, switches or popup menus.
- Drag handles pass `supportedDevices: kDragDevices` so trackpad scrolling can't resize panes.
- Keep text in `T(...)` with explicit sizes; headings use the page header pattern in `common.dart`.
- A `Column` inside a `Row` needs `mainAxisSize: MainAxisSize.min` unless it should fill the height.
- Lay out for a 720×520 window: use `Wrap` for toolbars, never rely on a fixed width.
- Interface size changes only through the Preferences presets; there is no keyboard zoom.

## macOS specifics

- The window frame is autosaved by AppKit; don't set a size from Dart on macOS.
- `MainFlutterWindow.swift` enforces full-screen/tiling behaviour; don't remove it.
- The app is not sandboxed. If you add a capability that needs an entitlement, edit both `DebugProfile.entitlements` and `Release.entitlements`.

## Tests

| Command | What it covers |
|---|---|
| `cd rust && cargo test` | Rust unit tests |
| `flutter analyze --no-fatal-infos` | Static analysis (errors and warnings fail CI) |
| `flutter test integration_test/simple_test.dart -d macos` | Dart ➜ Rust end to end on real temp files |
| `flutter test integration_test/screens_test.dart -d macos --dart-define=SHOTS=/some/dir` | Renders the main screens and dialogs to PNGs (add `--dart-define=W=720 --dart-define=H=520` to check small-window layout) |

Run the integration tests on a Mac; they launch the app. Don't run two Flutter builds at once in the same folder (Xcode locks its build database).
