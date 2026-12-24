//! Known cache locations and project-artifact rules (port of DevCatalog.swift).

use crate::api::types::{DevGroup, DevGroup as G, DevRisk, DevRisk::Caution as C, DevRisk::Regenerable as R};
use std::sync::OnceLock;

pub struct KnownLocation {
    pub rel: String,
    pub title: String,
    pub tool: String,
    pub group: DevGroup,
    pub risk: DevRisk,
    pub reason: String,
    pub selectable: bool,
}

pub struct ArtifactRule {
    pub folder: &'static str,
    pub markers: &'static [&'static str],
    pub marker_inside: bool,
    pub tool: &'static str,
    pub reason: &'static str,
    pub deep_only: bool,
}

const QUIT: &str = " Quit the app before cleaning.";

fn l(rel: &str, title: &str, tool: &str, group: DevGroup, risk: DevRisk, reason: &str) -> KnownLocation {
    KnownLocation { rel: rel.into(), title: title.into(), tool: tool.into(), group, risk, reason: reason.into(), selectable: true }
}
fn ro(rel: &str, title: &str, tool: &str, group: DevGroup, risk: DevRisk, reason: &str) -> KnownLocation {
    KnownLocation { selectable: false, ..l(rel, title, tool, group, risk, reason) }
}
fn q(s: &str) -> String { format!("{s}{QUIT}") }

pub fn locations() -> &'static Vec<KnownLocation> {
    static LOCS: OnceLock<Vec<KnownLocation>> = OnceLock::new();
    LOCS.get_or_init(build_locations)
}

fn build_locations() -> Vec<KnownLocation> {
    let mut v: Vec<KnownLocation> = vec![
        // Build tools & package managers
        l(".gradle/caches", "Gradle caches", "Gradle", G::BuildTools, R, "Downloaded dependencies and build caches. Gradle re-downloads them on the next build, which needs network."),
        l(".gradle/daemon", "Gradle daemon logs", "Gradle", G::BuildTools, R, "Daemon logs and registry. Recreated when Gradle starts."),
        l(".gradle/wrapper/dists", "Gradle distributions", "Gradle", G::BuildTools, R, "Gradle versions fetched by project wrappers. Re-downloaded the next time a project uses one."),
        l(".m2/repository", "Maven local repository", "Maven", G::BuildTools, C, "Downloaded artifacts are re-fetched, but artifacts you installed locally with `mvn install` can't be, and offline builds will break."),
        l(".npm/_cacache", "npm cache", "npm", G::Node, R, "Content-addressed download cache. npm refills it as needed."),
        l("Library/Caches/Yarn", "Yarn cache", "Yarn", G::Node, R, "Package download cache. Yarn refills it as needed."),
        l("Library/pnpm/store", "pnpm store", "pnpm", G::Node, R, "Shared package store. Installed projects keep working; the next install re-downloads what's missing."),
        l("Library/Caches/pip", "pip cache", "Python", G::BuildTools, R, "Downloaded wheels and HTTP cache. pip refills it as needed."),
        l(".cargo/registry/cache", "Cargo registry cache", "Rust", G::BuildTools, R, "Downloaded crate archives. Cargo re-downloads them when a build needs them."),
        l("Library/Caches/go-build", "Go build cache", "Go", G::BuildTools, R, "Compiled package cache. Rebuilt on the next build."),
        l("Library/Caches/CocoaPods", "CocoaPods cache", "CocoaPods", G::BuildTools, R, "Downloaded pod sources. Re-fetched on the next `pod install`."),
        l("Library/Caches/org.swift.swiftpm", "SwiftPM cache", "Swift Package Manager", G::BuildTools, R, "Cached package repositories. Re-fetched on the next resolve."),
        l("Library/Caches/Homebrew", "Homebrew downloads", "Homebrew", G::Brew, R, "Downloaded bottles and sources. Re-downloaded on the next install or upgrade."),
        // Xcode
        l("Library/Developer/Xcode/DerivedData", "Xcode DerivedData", "Xcode", G::Xcode, R, &q("Build products and indexes. Xcode rebuilds them, so the next build is slower.")),
        l("Library/Developer/Xcode/iOS DeviceSupport", "iOS DeviceSupport", "Xcode", G::Xcode, R, "Device debug symbols. Copied again from the device the next time you connect it."),
        l("Library/Developer/CoreSimulator/Caches", "Simulator caches", "Xcode", G::Xcode, R, &q("Simulator runtime caches. Rebuilt when simulators launch.")),
        // More package managers & toolchains
        l(".bun/install/cache", "Bun cache", "Bun", G::Node, R, "Package download cache. Bun refills it as needed."),
        l("Library/Caches/deno", "Deno cache", "Deno", G::Node, R, "Downloaded modules and compiled output. Re-fetched on demand."),
        l(".yarn/berry/cache", "Yarn Berry cache", "Yarn", G::Node, R, "Global package archive cache. Re-downloaded on the next install."),
        l("Library/Caches/pypoetry", "Poetry cache", "Python", G::BuildTools, R, "Downloaded packages and virtualenvs created by Poetry. Recreated on the next install."),
        l(".conda/pkgs", "Conda package cache", "Conda", G::BuildTools, R, "Downloaded packages. Re-fetched when an environment needs them."),
        l(".composer/cache", "Composer cache", "PHP", G::BuildTools, R, "Downloaded package archives. Refilled on demand."),
        l(".nuget/packages", "NuGet packages", ".NET", G::BuildTools, R, "Restored packages. Re-created by `dotnet restore` (needs network)."),
        l(".pub-cache", "Dart / Flutter pub cache", "Flutter", G::BuildTools, C, "Re-downloaded by `pub get`, but globally activated tools must be activated again."),
        l(".ivy2/cache", "Ivy cache", "sbt", G::BuildTools, R, "Downloaded dependencies. Re-fetched on the next build."),
        l("Library/Caches/Coursier", "Coursier cache", "Scala", G::BuildTools, R, "Downloaded dependencies. Re-fetched on demand."),
        l(".terraform.d/plugin-cache", "Terraform plugin cache", "Terraform", G::BuildTools, R, "Provider binaries. Re-downloaded by `terraform init`."),
        l("Library/Caches/JetBrains", "JetBrains IDE caches", "JetBrains", G::Agents, R, &q("IDE indexes and caches. Rebuilt on next launch, which re-indexes projects.")),
        l("Library/Logs/JetBrains", "JetBrains logs", "JetBrains", G::Agents, R, "IDE logs only."),
        l("Library/Caches/Zed", "Zed cache", "Zed", G::Agents, R, &q("Editor cache. Recreated on use.")),
        l(".cache/huggingface", "Hugging Face model cache", "ML tooling", G::BuildTools, C, "Downloaded models and datasets. Re-downloadable, but can be very large and slow to fetch again."),
        l(".ollama/models", "Ollama models", "Ollama", G::Agents, C, "Locally pulled LLMs. Each must be pulled again, which can be many GB."),
        // Xcode: data that can't simply be rebuilt
        l("Library/Developer/Xcode/Archives", "Xcode Archives", "Xcode", G::Xcode, C, "App archives and dSYMs used for symbolication and re-submission. Can't be regenerated from source reliably."),
        l("Library/Developer/CoreSimulator/Devices", "Simulator devices & app data", "Xcode", G::Xcode, C, "Installed simulator apps and their data. Removing resets simulators and can leave Xcode confused; quit Xcode and Simulator first."),
        // Toolchain & test-runner caches
        l(".cargo/git", "Cargo git checkouts", "Rust", G::BuildTools, R, "Cloned git dependencies. Re-cloned when a build needs them."),
        l(".cargo/registry/src", "Cargo extracted sources", "Rust", G::BuildTools, R, "Unpacked crate sources. Re-extracted from the registry cache."),
        l(".rustup/toolchains", "Rust toolchains", "Rust", G::BuildTools, C, "Installed compilers. Reinstallable with rustup, but projects fail to build until you do."),
        l(".sdkman/archives", "SDKMAN downloads", "SDKMAN", G::BuildTools, R, "Downloaded SDK archives. Installed SDKs are kept elsewhere."),
        l(".nvm/.cache", "nvm download cache", "nvm", G::Node, R, "Downloaded Node tarballs. Re-fetched on install."),
        l("Library/Caches/node-gyp", "node-gyp headers", "Node.js", G::Node, R, "Node headers for native builds. Re-downloaded when needed."),
        l("Library/Caches/ms-playwright", "Playwright browsers", "Playwright", G::Node, R, "Downloaded test browsers. Re-installed with `npx playwright install`."),
        l(".cache/puppeteer", "Puppeteer browsers", "Puppeteer", G::Node, R, "Downloaded Chrome builds. Re-downloaded on demand."),
        l("Library/Caches/Cypress", "Cypress binaries", "Cypress", G::Node, R, "Downloaded Cypress app. Re-downloaded by `cypress install`."),
        l("Library/Caches/electron", "Electron downloads", "Electron", G::Node, R, "Downloaded Electron builds. Re-downloaded when packaging."),
        l("Library/Caches/uv", "uv cache", "Python", G::BuildTools, R, "Package cache. Refilled on demand."),
        l(".cache/uv", "uv cache (XDG)", "Python", G::BuildTools, R, "Package cache. Refilled on demand."),
        l(".cache/pre-commit", "pre-commit environments", "pre-commit", G::BuildTools, R, "Hook environments. Rebuilt on the next commit."),
        l(".local/share/virtualenvs", "Pipenv virtualenvs", "Python", G::BuildTools, C, "Environments for your projects. Recreating them needs a reinstall and may change pinned versions."),
        l(".kube/cache", "kubectl cache", "Kubernetes", G::BuildTools, R, "API discovery cache. Recreated on use."),
        l(".minikube/cache", "minikube cache", "Kubernetes", G::BuildTools, R, "Downloaded images and binaries. Re-downloaded on `minikube start`."),
        l(".aws/cli/cache", "AWS CLI cache", "AWS", G::BuildTools, R, "Cached credentials responses. You may need to sign in again."),
        // More Xcode
        l("Library/Developer/Xcode/macOS DeviceSupport", "macOS DeviceSupport", "Xcode", G::Xcode, R, "Debug symbols. Recreated when needed."),
        l("Library/Developer/Xcode/watchOS DeviceSupport", "watchOS DeviceSupport", "Xcode", G::Xcode, R, "Device debug symbols. Copied again when you connect the device."),
        l("Library/Developer/Xcode/tvOS DeviceSupport", "tvOS DeviceSupport", "Xcode", G::Xcode, R, "Device debug symbols. Copied again when you connect the device."),
        l("Library/Developer/Shared/Documentation/DocSets", "Xcode documentation sets", "Xcode", G::Xcode, R, "Downloaded documentation. Re-downloadable from Xcode."),
        l("Library/Caches/com.apple.dt.Xcode", "Xcode caches", "Xcode", G::Xcode, R, &q("Xcode cache. Rebuilt on use.")),
        // System junk (user-level)
        l("Library/Logs/DiagnosticReports", "Crash & diagnostic reports", "macOS", G::SystemJunk, R, "Crash reports. Useful only for troubleshooting."),
        l("Library/Application Support/CrashReporter", "Crash reporter data", "macOS", G::SystemJunk, R, "Crash reporter records. Useful only for troubleshooting."),
        l("Library/Caches/com.apple.QuickLook.thumbnailcache", "Quick Look thumbnails", "macOS", G::SystemJunk, R, "Preview thumbnails. Rebuilt as you browse files."),
        l("Library/Saved Application State", "Saved window state", "macOS", G::SystemJunk, R, "Window restore data. Apps reopen without their previous windows."),
        l("Library/Application Support/MobileSync/Backup", "iOS device backups", "Finder", G::SystemJunk, C, "Backups of iPhones and iPads. May be the only backup of a device."),
        // Mail
        l("Library/Containers/com.apple.mail/Data/Library/Mail Downloads", "Mail attachment copies", "Mail", G::MailFiles, C, "Copies of attachments you opened. Originals stay in your mailbox, but edits you made to these copies would be lost."),
        l("Library/Mail Downloads", "Mail attachment copies (legacy)", "Mail", G::MailFiles, C, "Copies of attachments you opened. Originals stay in your mailbox, but edits you made to these copies would be lost."),
        // Brew & Docker
        l("Library/Logs/Homebrew", "Homebrew logs", "Homebrew", G::Brew, R, "Install and upgrade logs. Recreated on use."),
        l(".cache/Homebrew", "Homebrew cache (XDG)", "Homebrew", G::Brew, R, "Downloaded bottles and sources. Re-downloaded on demand."),
        l("Library/Caches/com.docker.docker", "Docker Desktop cache", "Docker", G::Docker, R, "App cache. Recreated on launch. Quit Docker Desktop first."),
        l("Library/Containers/com.docker.docker/Data/log", "Docker Desktop logs", "Docker", G::Docker, R, "Diagnostic logs. Recreated on launch. Quit Docker Desktop first."),
        l(".docker/buildx", "Docker buildx state", "Docker", G::Docker, C, "Builder configuration and activity. Removing it resets custom builders."),
        ro("Library/Containers/com.docker.docker/Data/vms", "Docker Desktop VM disk", "Docker", G::Docker, C, "Images, containers and volumes live in this disk image. Deleting it would destroy them and break Docker, so Orbit only reports it. To reclaim space use Docker Desktop's Troubleshoot ▸ Clean / Purge data, or `docker system prune`."),
        ro(".colima", "Colima VM data", "Docker", G::Docker, C, "Colima's virtual machine and its images and containers. Orbit only reports it; use `docker system prune` or `colima delete`."),
        ro("Library/Group Containers/HUAQ24HBR6.dev.orbstack/data", "OrbStack data", "Docker", G::Docker, C, "OrbStack's machines, images and containers. Orbit only reports it; clean it from OrbStack."),
        // More cleanup rules: JVM, Python, Ruby, Go, Rust, Swift, mobile
        l(".gradle/jdks", "Gradle-provisioned JDKs", "Gradle", G::BuildTools, R, "JDKs Gradle toolchains downloaded. Re-downloaded when a build needs one."),
        l(".gradle/native", "Gradle native libraries", "Gradle", G::BuildTools, R, "Extracted native helpers. Recreated on the next run."),
        l(".m2/wrapper", "Maven wrapper distributions", "Maven", G::BuildTools, R, "Maven versions fetched by project wrappers. Re-downloaded when a project uses one."),
        l(".konan", "Kotlin/Native cache", "Kotlin", G::BuildTools, R, "Downloaded Kotlin/Native toolchains and dependencies. Re-downloaded on demand."),
        l(".sbt/boot", "sbt boot cache", "sbt", G::BuildTools, R, "sbt launcher downloads. Re-fetched on the next run."),
        l(".cache/pip", "pip cache (XDG)", "Python", G::BuildTools, R, "Downloaded wheels. pip refills it as needed."),
        l("Library/Caches/pipenv", "Pipenv cache", "Python", G::BuildTools, R, "Pipenv download cache. Refilled as needed."),
        l(".pyenv/cache", "pyenv download cache", "Python", G::BuildTools, R, "Downloaded Python source archives. Re-downloaded on install."),
        l(".cache/torch", "PyTorch model cache", "ML tooling", G::BuildTools, C, "Downloaded pretrained weights. Re-downloadable but can be large and slow to fetch again."),
        l(".keras/models", "Keras model cache", "ML tooling", G::BuildTools, C, "Downloaded pretrained models. Re-downloadable but can be large."),
        l(".jupyter/runtime", "Jupyter runtime files", "Jupyter", G::BuildTools, R, "Kernel connection files. Recreated when kernels start."),
        l(".bundle/cache", "Bundler cache", "Ruby", G::BuildTools, R, "Downloaded gems. Re-fetched by `bundle install`."),
        l(".cocoapods/repos", "CocoaPods spec repos", "CocoaPods", G::BuildTools, R, "Local copy of the pod specs. Re-cloned on the next `pod install` (slow, large download)."),
        l("go/pkg/mod/cache", "Go module cache", "Go", G::BuildTools, R, "Downloaded modules. Re-fetched by `go mod download`."),
        l(".cargo/registry/index", "Cargo registry index", "Rust", G::BuildTools, R, "Crate index. Re-fetched on the next build."),
        l("Library/Caches/typescript", "TypeScript cache", "TypeScript", G::Node, R, "Type acquisition cache. Recreated by the editor."),
        l(".npm/_logs", "npm logs", "npm", G::Node, R, "Debug logs from past npm runs."),
        l(".npm/_npx", "npx cache", "npm", G::Node, R, "Temporary packages fetched by `npx`. Re-downloaded when used again."),
        l("Library/Caches/pnpm", "pnpm metadata cache", "pnpm", G::Node, R, "Registry metadata. Refilled as needed."),
        l(".pnpm-store", "pnpm store (legacy location)", "pnpm", G::Node, R, "Shared package store. Installed projects keep working; the next install re-downloads what's missing."),
        l("Library/Developer/Xcode/UserData/Previews", "SwiftUI preview data", "Xcode", G::Xcode, R, &q("Preview build caches and simulators. Rebuilt when previews run.")),
        l("Library/Developer/Xcode/DocumentationCache", "Xcode documentation cache", "Xcode", G::Xcode, R, "Cached documentation indexes. Rebuilt on demand."),
        l("Library/Developer/Xcode/UserData/IB Support", "Interface Builder support", "Xcode", G::Xcode, R, "Interface Builder caches. Rebuilt on demand."),
        l("Library/Logs/CoreSimulator", "Simulator logs", "Xcode", G::Xcode, R, "Simulator diagnostic logs."),
        // Android Studio & SDK
        l(".android/avd", "Android virtual devices", "Android Studio", G::AndroidStudio, C, "Emulator devices and their data. Recreating them takes time and loses the apps and files inside each emulator."),
        l("Library/Android/sdk/system-images", "Android system images", "Android Studio", G::AndroidStudio, C, "Emulator system images. Re-downloadable in the SDK Manager, but large."),
        l("Library/Android/sdk/ndk", "Android NDK versions", "Android Studio", G::AndroidStudio, C, "Installed NDK versions. Re-downloadable in the SDK Manager, but projects that pin a version will fetch it again."),
        l("Library/Android/sdk/.downloadIntermediates", "SDK download leftovers", "Android Studio", G::AndroidStudio, R, "Partial and finished SDK downloads. Safe to remove."),
        l("Library/Android/sdk/.temp", "SDK temporary files", "Android Studio", G::AndroidStudio, R, "Temporary files from SDK installs."),
        l(".android/cache", "Android SDK cache", "Android Studio", G::AndroidStudio, R, "SDK manager download cache. Refilled on demand."),
        l(".android/build-cache", "Android build cache", "Android Studio", G::AndroidStudio, R, "Legacy Android Gradle plugin build cache. Recreated by builds."),
        l(".claude/debug", "Claude Code debug logs", "Claude Code", G::Agents, R, "Debug logs from past sessions."),
        l(".claude/statsig", "Claude Code feature cache", "Claude Code", G::Agents, R, "Cached feature-flag data. Recreated on use."),
        l(".claude/todos", "Claude Code task lists", "Claude Code", G::Agents, C, "Per-session task lists. Removing them loses the to-do state of past sessions."),
        l(".ollama/logs", "Ollama logs", "Ollama", G::Agents, R, "Server logs only."),
        // AI coding agents & editors (paths are best effort; only folders that exist are listed)
        l("Library/Caches/claude-cli-nodejs", "Claude Code cache", "Claude Code", G::Agents, R, "Cached data. Recreated on use."),
        l("Library/Logs/Claude", "Claude logs", "Claude", G::Agents, R, "Diagnostic logs only."),
        l(".claude/shell-snapshots", "Claude Code shell snapshots", "Claude Code", G::Agents, R, "Temporary shell environment snapshots. Recreated per session."),
        l(".claude/projects", "Claude Code session history", "Claude Code", G::Agents, C, "Conversation transcripts per project. Removing them deletes your history and the ability to resume past sessions."),
        l("Library/Caches/com.todesktop.230313mzl4w4u92", "Cursor app cache", "Cursor", G::Agents, R, &q("Application cache. Recreated on use.")),
    ];
    // Android Studio keeps one folder per installed version, e.g. AndroidStudio2026.2.3.
    for (base, what, risk, note) in [
        ("Library/Caches/Google", "caches", R, "IDE indexes and caches. Rebuilt on next launch, which re-indexes projects."),
        ("Library/Logs/Google", "logs", R, "IDE logs only."),
        ("Library/Application Support/Google", "settings and plugins", C, "Settings, keymaps, plugins and local history for this version. Delete only versions you no longer use."),
    ] {
        let Some(home) = dirs::home_dir() else { continue };
        let Ok(rd) = std::fs::read_dir(home.join(base)) else { continue };
        let mut names: Vec<String> = rd.flatten().filter_map(|e| e.file_name().into_string().ok()).filter(|n| n.starts_with("AndroidStudio")).collect();
        names.sort();
        for n in names {
            let note = if risk == R { q(note) } else { note.to_string() };
            v.push(l(&format!("{base}/{n}"), &format!("{n} {what}"), "Android Studio", G::AndroidStudio, risk, &note));
        }
    }
    for (folder, title) in [("Cursor", "Cursor"), ("Antigravity", "Antigravity"), ("Code", "VS Code"), ("Windsurf", "Windsurf"), ("Claude", "Claude")] {
        for sub in ["Cache", "CachedData", "Code Cache", "GPUCache", "logs", "CachedExtensionVSIXs", "Crashpad", "DawnCache", "Service Worker/CacheStorage"] {
            let what = if sub == "logs" { "logs" } else { "cache" };
            v.push(l(
                &format!("Library/Application Support/{folder}/{sub}"),
                &format!("{title} {sub}"),
                title,
                G::Agents,
                R,
                &q(&format!("Editor/app {what} (Electron layout). Recreated on launch.")),
            ));
        }
    }
    for app in ["Cursor", "Antigravity", "Code", "Windsurf"] {
        let name = if app == "Code" { "VS Code" } else { app };
        v.push(l(
            &format!("Library/Application Support/{app}/User/workspaceStorage"),
            &format!("{name} workspace storage"),
            name,
            G::Agents,
            C,
            &q("Per-workspace state, including editor and chat history for each project. Removing it resets that state."),
        ));
    }
    v
}

macro_rules! rule {
    ($f:expr, [$($m:expr),*], $inside:expr, $tool:expr, $reason:expr) => {
        ArtifactRule { folder: $f, markers: &[$($m),*], marker_inside: $inside, tool: $tool, reason: $reason, deep_only: false }
    };
    ($f:expr, [$($m:expr),*], $inside:expr, $tool:expr, $reason:expr, deep) => {
        ArtifactRule { folder: $f, markers: &[$($m),*], marker_inside: $inside, tool: $tool, reason: $reason, deep_only: true }
    };
}

pub fn artifact_rules() -> &'static Vec<ArtifactRule> {
    static RULES: OnceLock<Vec<ArtifactRule>> = OnceLock::new();
    RULES.get_or_init(|| vec![
        rule!("node_modules", ["package.json"], false, "Node.js", "Installed dependencies. Restore with your package manager's install command."),
        rule!(".next", ["package.json"], false, "Next.js", "Build output and cache. Recreated by the next build or dev run."),
        rule!("target", ["Cargo.toml", "pom.xml"], false, "Rust / Maven", "Compiler output. Recreated by the next build."),
        rule!("build", ["build.gradle", "build.gradle.kts", "pubspec.yaml", "CMakeLists.txt"], false, "Gradle / Flutter", "Build output. Recreated by the next build."),
        rule!(".dart_tool", ["pubspec.yaml"], false, "Dart", "Tooling cache. Recreated by `pub get`."),
        rule!(".build", ["Package.swift"], false, "SwiftPM", "Swift package build output. Recreated by the next build."),
        rule!(".turbo", ["package.json"], false, "Turborepo", "Task cache. Recreated by the next run."),
        rule!(".nuxt", ["package.json"], false, "Nuxt", "Build output. Recreated by the next build or dev run."),
        rule!(".angular", ["angular.json"], false, "Angular", "Build cache. Recreated by the next build."),
        rule!(".terraform", ["main.tf", "versions.tf"], false, "Terraform", "Downloaded providers and modules. Restore with `terraform init`."),
        rule!(".gradle", ["build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts"], false, "Gradle", "Project-level Gradle cache. Recreated by the next build."),
        rule!("__pycache__", ["*.py"], false, "Python", "Compiled bytecode. Regenerated automatically.", deep),
        rule!(".pytest_cache", ["*.py"], false, "pytest", "Test run cache. Recreated by the next run.", deep),
        rule!(".mypy_cache", ["*.py"], false, "mypy", "Type-check cache. Recreated by the next run.", deep),
        rule!(".ruff_cache", ["*.py"], false, "Ruff", "Lint cache. Recreated by the next run.", deep),
        rule!(".tox", ["tox.ini"], false, "tox", "Test environments. Recreated by `tox`.", deep),
        rule!("obj", ["*.csproj", "*.fsproj"], false, ".NET", "Intermediate build output. Recreated by the next build.", deep),
        rule!("bin", ["*.csproj", "*.fsproj"], false, ".NET", "Build output. Recreated by the next build.", deep),
        rule!(".parcel-cache", ["package.json"], false, "Parcel", "Build cache. Recreated by the next build."),
        rule!(".svelte-kit", ["package.json"], false, "SvelteKit", "Generated output. Recreated by the next dev run or build."),
        rule!(".expo", ["package.json"], false, "Expo", "Local Expo state. Recreated on the next start."),
        rule!(".docusaurus", ["package.json"], false, "Docusaurus", "Generated output. Recreated by the next build."),
        rule!("DerivedData", ["*.xcodeproj", "*.xcworkspace", "Package.swift"], false, "Xcode", "Project-local build products. Rebuilt by Xcode."),
        rule!("cmake-build-debug", ["CMakeLists.txt"], false, "CMake", "CLion/CMake build output. Recreated by the next build."),
        rule!("cmake-build-release", ["CMakeLists.txt"], false, "CMake", "CLion/CMake build output. Recreated by the next build."),
        rule!(".serverless", ["serverless.yml", "serverless.yaml"], false, "Serverless", "Packaged deployment artifacts. Recreated on deploy."),
        rule!(".aws-sam", ["template.yaml", "template.yml"], false, "AWS SAM", "Build artifacts. Recreated by `sam build`."),
        rule!("elm-stuff", ["elm.json"], false, "Elm", "Compiler cache. Recreated by the next build."),
        rule!("_build", ["mix.exs"], false, "Elixir", "Compiled output. Recreated by `mix compile`."),
        rule!("deps", ["mix.exs"], false, "Elixir", "Fetched dependencies. Restore with `mix deps.get`."),
        rule!(".stack-work", ["stack.yaml"], false, "Haskell", "Stack build output. Recreated by the next build."),
        rule!("dist-newstyle", ["*.cabal", "cabal.project"], false, "Haskell", "Cabal build output. Recreated by the next build."),
        rule!(".zig-cache", ["build.zig"], false, "Zig", "Compiler cache. Recreated by the next build."),
        rule!("zig-cache", ["build.zig"], false, "Zig", "Compiler cache. Recreated by the next build."),
        rule!(".eggs", ["setup.py"], false, "Python", "Build-time eggs. Recreated by `setup.py`."),
        rule!("coverage", ["package.json"], false, "Test coverage", "Generated coverage reports. Recreated by the next test run.", deep),
        rule!("htmlcov", ["*.py"], false, "Test coverage", "Generated coverage report. Recreated by the next test run.", deep),
        rule!(".ipynb_checkpoints", ["*.ipynb"], false, "Jupyter", "Notebook autosave checkpoints. Your notebooks are not in this folder.", deep),
        rule!("Pods", ["Podfile"], false, "CocoaPods", "Installed pods. Restore with `pod install`."),
        rule!(".venv", ["pyvenv.cfg"], true, "Python", "Virtual environment. Recreate it and reinstall requirements."),
        rule!("venv", ["pyvenv.cfg"], true, "Python", "Virtual environment. Recreate it and reinstall requirements."),
    ])
}
