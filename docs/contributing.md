# Contributing

Bug reports, ideas and pull requests are welcome.

## Set up

1. Install the [requirements](building-and-releasing.md#requirements).
2. Clone the repository and `cd Orbit`.
3. `flutter pub get`, then `flutter run -d macos`.

## Before you open a pull request

- `flutter analyze --no-fatal-infos` reports no errors or warnings.
- `cd rust && cargo test` passes.
- If you changed `rust/src/api`, run `flutter_rust_bridge_codegen generate` and commit the regenerated files.
- If you changed behaviour that crosses the bridge, add or update a test in `integration_test/simple_test.dart` and run it.
- If you changed UI, run the screenshot test and look at the result in dark and light themes, and at 720×520.
- Read the [engineering guidelines](guidelines.md), especially the safety rules.

## Pull request checklist

- One focused change per pull request, with a clear description of what and why.
- New cleanup locations: say why the item is safe (or why it needs **Review carefully**) and include the tool that recreates it.
- UI changes: attach a screenshot. Don't include screenshots that show personal paths.
- Don't commit build output (`build/`, `rust/target/`, `.dart_tool/`).

## Commit messages

Short imperative subject line (for example, `Add Bun cache to catalog`), with details in the body when helpful.

## Reporting a bug

Open an issue at <https://github.com/prateekthakur272/Orbit/issues/new> with your macOS version, the Orbit version (**About**), what you did, and what you expected. Please don't paste file paths you consider private.
