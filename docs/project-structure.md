# Project structure

```
Orbit/                            repository root
├── lib/
│   ├── main.dart                 startup, providers, theme, interface zoom
│   ├── core/
│   │   ├── app_config.dart       name, links, AppMetadata (version from the platform)
│   │   ├── format.dart           byte, date and duration formatting
│   │   ├── history.dart          cleanup history (JSON) + ToastCenter
│   │   ├── models.dart           feature models, Nav, ShellUi, helpers
│   │   ├── prefs.dart            preferences (shared_preferences)
│   │   ├── update_checker.dart   GitHub release check
│   │   └── window.dart           window_manager setup, bounds, drag
│   ├── ui/
│   │   ├── theme.dart            Pal, PalScope, OrbitTheme
│   │   ├── widgets.dart          HoverBuilder, T, Btn, IconBtn, AppSwitch
│   │   ├── context_menu.dart     ContextMenu, PickerButton, SearchField
│   │   ├── common.dart           cards, headers, empty states, DevGroup info
│   │   ├── shell.dart            title bar, header, sidebar, status bar, onboarding, toast
│   │   ├── command_palette.dart  ⌘K palette
│   │   ├── modals.dart           Preferences, About, Developer, Update dialogs
│   │   ├── dialogs.dart          review and report dialogs for cleanups
│   │   ├── scan_orb.dart         animated scan view
│   │   ├── app_icon.dart         real app icons (from Rust)
│   │   ├── github_icon.dart      GitHub mark
│   │   └── pages/                one file per page
│   └── src/rust/                 GENERATED bridge (do not edit)
├── rust/
│   ├── Cargo.toml
│   └── src/
│       ├── lib.rs
│       ├── api/                  exposed to Dart: apps, dev, duplicates, explorer,
│       │                         large_files, photos, system, trash_bins, types
│       ├── engine/               catalog, dev_scan, exec, fsutil, large, trashing
│       └── frb_generated.rs      GENERATED
├── rust_builder/                 Flutter plugin that builds the Rust crate (cargokit)
├── macos/                        Runner; MainFlutterWindow.swift, entitlements, icon set
├── windows/  linux/  web/        platform runners (macOS is the supported target)
├── assets/icons/                 app icon used inside the UI
├── integration_test/             Dart ➜ Rust tests and the screenshot generator
├── flutter_rust_bridge.yaml      bridge configuration
└── docs/                         this documentation
```

## Where to change things

| To… | Edit |
|---|---|
| Add or change a cleanup location | `rust/src/engine/catalog.rs` (`build_locations`) |
| Add a project-artifact rule | `rust/src/engine/catalog.rs` (`artifact_rules`) |
| Change what a scan does | `rust/src/engine/dev_scan.rs` / `large.rs` |
| Change what may be moved | `rust/src/engine/exec.rs` |
| Add a Rust function for Dart | `rust/src/api/<feature>.rs`, then regenerate the bridge |
| Add a page | `lib/ui/pages/`, a `Section` in `lib/core/models.dart`, a case in `shell.dart` and a palette entry |
| Change colours | `lib/ui/theme.dart` |
| Change app name, links, repository | `lib/core/app_config.dart` |
| Change bundle id or product name | `macos/Runner/Configs/AppInfo.xcconfig` |
| Change the app icon | `macos/Runner/Assets.xcassets/AppIcon.appiconset`, `assets/icons/` |
