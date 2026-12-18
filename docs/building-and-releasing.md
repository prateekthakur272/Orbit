# Building and releasing

## Requirements

- **macOS 12+** with **Xcode** (latest stable) and its command-line tools.
- **Flutter** stable channel (3.50 at the time of writing); the Dart SDK must satisfy `sdk: ^3.14.0` in `pubspec.yaml`.
- **Rust** stable with both Apple targets:

  ```bash
  rustup target add aarch64-apple-darwin x86_64-apple-darwin
  ```

- **`flutter_rust_bridge_codegen` 2.13.0**, only if you change the Rust API:

  ```bash
  cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked
  ```

## Everyday commands

```bash
. "$HOME/.cargo/env"                     # make cargo available
flutter pub get                          # install dependencies
flutter run -d macos                     # run (full restart needed after Swift or Rust changes)
flutter analyze --no-fatal-infos         # static analysis
(cd rust && cargo test)                  # Rust tests
flutter_rust_bridge_codegen generate     # after editing anything under rust/src/api
```

## Where the app's identity comes from

| What | Where |
|---|---|
| **Version** and build number | `version:` in `pubspec.yaml`; a release build can override them with `--build-name` / `--build-number`. `AppMetadata` reads them back at runtime |
| Name, vendor, links | `AppConfig` in `lib/core/app_config.dart` |
| Product name and bundle id | `PRODUCT_NAME` and `PRODUCT_BUNDLE_IDENTIFIER` in `macos/Runner/Configs/AppInfo.xcconfig` (`Orbit`, `dev.prateekthakur.Orbit`) |
| Minimum macOS | `MACOSX_DEPLOYMENT_TARGET` in the Xcode project (12.0) |
| Icon | `macos/Runner/Assets.xcassets/AppIcon.appiconset` |

## Building

```bash
flutter build macos --release
# ➜ build/macos/Build/Products/Release/Orbit.app  (universal: arm64 + x86_64)
```

The Rust library is compiled for both architectures by the `rust_builder` plugin (cargokit) as part of the Xcode build.

Check the result:

```bash
APP=build/macos/Build/Products/Release/Orbit.app
lipo -archs "$APP/Contents/MacOS/Orbit"          # x86_64 arm64
codesign --verify --deep --strict "$APP"
```

## Continuous integration

`.github/workflows/ci.yml` runs on every push to `main` and every pull request:

`flutter analyze --no-fatal-infos`, `cargo test --locked`, and a debug `flutter build macos`.

## Installers

Installers are made with [Fastforge](https://fastforge.dev), which builds the release app and packages it. Settings for each format live under `macos/packaging/`:

| Format | Config | What it is |
|---|---|---|
| `dmg` | `macos/packaging/dmg/make_config.yaml` | Drag-to-Applications disk image |
| `pkg` | `macos/packaging/pkg/make_config.yaml` | macOS installer package |

```bash
dart pub global activate fastforge
npm install -g appdmg
fastforge package --platform macos --targets dmg,pkg
```

The files are written to `dist/<version>/` (git-ignored). The app is a universal binary (Apple silicon and Intel), so one DMG and one PKG cover both. Windows and Linux installers are not produced: the cleanup catalog and Trash handling target macOS.

## Releasing a new version

Releases are built by GitHub Actions (`.github/workflows/release.yml`) when you push a version tag.

1. Set the new version in `pubspec.yaml` (for example `version: 1.3.0+1`), commit and merge it.
2. Tag the commit with the same version and push the tag:

   ```bash
   git tag v1.3.0
   git push origin v1.3.0
   ```

3. The workflow then:
   1. **verifies** that the tag matches the `pubspec.yaml` version (a suffix like `v1.3.0-beta.1` is allowed and marks a pre-release), then runs `flutter analyze --no-fatal-infos`;
   2. on macOS, runs the Rust tests, builds and packages the DMG and PKG with Fastforge, and checks that the app is universal (arm64 + x86_64), has the right bundle id and a valid signature;
   3. names the installers `Orbit-<version>-macos-universal.dmg` / `.pkg`, writes `SHA256SUMS.txt`, and publishes a **GitHub Release** with generated notes. It only publishes if every earlier job succeeded.

You can also run the **Release** workflow manually from the GitHub Actions tab: it builds the installers and keeps them as downloadable workflow artifacts without publishing.

### Notes

- Builds are **ad-hoc signed** and not notarized, so macOS shows an "unidentified developer" prompt on first launch. Adding a Developer ID certificate and notarization would remove it.
- The in-app update check compares the running version with the latest release tag, so keep release tags in the form `vMAJOR.MINOR.PATCH`, and keep `pubspec.yaml` in step with them.
- The first run on a fresh runner is slow (Rust and Flutter caches are empty).
