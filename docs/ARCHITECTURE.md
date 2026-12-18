# Orbit architecture

Orbit is a macOS disk-cleanup app. **Rust does the work; Flutter draws it.** Every scan, hash, size calculation and move-to-Trash runs in a Rust library bundled into the app, and a generated bridge ([`flutter_rust_bridge`](https://cjycode.com/flutter_rust_bridge/)) exposes it to Dart as ordinary async functions and streams.

```
┌──────────────────────── one app process ────────────────────────┐
│  Flutter (Dart)                         Rust (native library)   │
│  lib/ui      widgets, pages, dialogs    rust/src/api    bridge  │
│  lib/core    state (ChangeNotifier)     rust/src/engine logic   │
│        │                                      ▲                 │
│        └────── lib/src/rust (generated) ──────┘                 │
└─────────────────────────────────────────────────────────────────┘
```

## Layers

| Layer | Owns | May depend on |
|---|---|---|
| `rust/src/engine/` | Scanning and cleanup logic: location catalog, dev scanner, large-file scanner, revalidating executor, Trash handling, file-system helpers | std and crates only |
| `rust/src/api/` | The public surface: one file per feature, plus shared `types.rs`. Thin wrappers that stream progress | `engine/` |
| `lib/src/rust/` | **Generated** Dart bindings. Never edited by hand | the Rust `api/` |
| `lib/core/` | Application state, preferences, history, window control, update checker, formatting | generated bindings, Flutter foundation |
| `lib/ui/` | Theme and palette, shared widgets, shell, dialogs, pages | `lib/core/`, generated bindings |
| `lib/main.dart` | Startup, providers, theme, zoom | everything |

### Invariant: Rust computes, Dart renders

File-system logic never lives in Dart. Dart passes a request ("scan this folder", "move these reviewed items") and receives data. Large results are summarised in Rust (for example, only the largest 5,000 files are returned) so the bridge stays cheap.

### Invariant: nothing is deleted

Orbit moves items to the Trash through `NSFileManager` (via the `trash` crate). The only permanent removal is **Empty Trash**, which is a separate, explicitly confirmed action in `api/trash_bins.rs`.

## The scan and cleanup lifecycle

1. **Scan** (read-only). Dart calls a streaming function such as `scanDev(...)`. Rust walks the file system on a worker thread, sends `Progress` events, and ends with one `Done` event holding the result. Cancellation is an atomic flag per task kind (`cancelTask(kind: …)`) checked inside the loops.
2. **Review.** Dart shows the result; the user selects items. Nothing has been touched.
3. **Execute.** Dart sends the selected items back. `engine/exec.rs` **revalidates each one immediately before moving it**: the path must be inside an allowed root and not excluded, not a protected system path or app bundle, still exist with the same device/inode (and size and mtime for files), and still have its marker file for project artifacts. Anything that fails is reported as *skipped* with a reason; only then does `engine/trashing.rs` move it.
4. **Report.** Results (moved / skipped / failed) are shown, recorded in History, and offered for **Put Back**.

## State management

- A `ChangeNotifier` per feature in `lib/core/models.dart` (`AppModel`, `DevModel`, `DuplicatesModel`, `PhotosModel`, `ExplorerModel`, `AppsModel`, `ProtectionModel`), plus `Nav` (current page), `ShellUi` (palette, modals, updates), `PrefsModel`, `HistoryModel`, `ToastCenter` and `WindowController`.
- They are provided with `provider` in `lib/main.dart`; widgets use `context.watch` / `context.read`.
- Models never import widgets. Dialogs are shown by the pages that own the action.

## Design system

- `lib/ui/theme.dart` defines the semantic palette (`Pal`, `DarkPal`, `LightPal`), `PalScope` (an `InheritedTheme` so popups and dialogs inherit it) and `OrbitTheme`, which themes Material controls to match. The palette follows the app icon: a slightly cool charcoal for dark, navy text for light, and the planet's blue as the accent.
- Prefer the shared widgets in `lib/ui/widgets.dart` and `lib/ui/context_menu.dart` (`Btn`, `IconBtn`, `AppSwitch`, `PickerButton`, `SearchField`, `ContextMenu`) over raw Material equivalents.
- **Interface zoom** is applied once in `lib/main.dart` (`_Zoom`) by laying the app out in a larger logical space and scaling it, so dialogs, menus and hit-testing stay correct. Only the presets in Preferences are allowed (80 / 90 / 100%).

## Desktop shell

- **Window**: hidden native title bar via `window_manager`; a custom 31-unit title bar (28 real pixels at the default zoom) with drag, double-click zoom and right-click window menu. The window is shown only after the first frame.
- **Frame persistence (macOS)**: AppKit autosave (`setFrameAutosaveName("OrbitMainWindow")` in `MainFlutterWindow.swift`), the same mechanism SwiftUI uses. Other platforms use geometry saved in preferences.
- **Tiling**: `MainFlutterWindow` enforces `.fullScreenPrimary` so macOS's green-button menu is offered, and the minimum size is 720×520 so half-screen tiles are possible.
- **Layout**: the sidebar auto-hides below about 860 px; the Developer Cleanup page scrolls as one piece in short windows.

## Concurrency

Rust calls that aren't marked `sync` run on the bridge's thread pool, so the UI never blocks. Heavy work uses `rayon` (location sizing, duplicate hashing, photo hashing). Progress events are throttled in Rust. Explorer listings use a generation counter so starting a new listing cancels the previous one.

## Data on disk

Orbit keeps only a history file and preferences; see [Troubleshooting](troubleshooting.md#where-orbit-keeps-its-files). The app runs **without** the App Sandbox (a disk cleaner has to read `~/Library`), so macOS access is controlled by Full Disk Access instead of per-folder bookmarks.

## Network

The only network request is the optional update check (`lib/core/update_checker.dart`): it asks GitHub's `releases/latest` page (falling back to the REST API) for the newest tag and compares versions. It sends a generic `User-Agent` (`Orbit/<version>`) and nothing about the user or their files.
