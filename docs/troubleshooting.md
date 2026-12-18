# Troubleshooting

## Where Orbit keeps its files

Orbit stores only a small amount of data on your Mac. Nothing is uploaded.

| What | Where |
|---|---|
| Cleanup history | `~/Library/Application Support/dev.prateekthakur.Orbit/Orbit/history.json` (shown under **Preferences ▸ Storage & Data**) |
| Preferences (theme, scan strategy, excluded folders, interface size, sidebar) | `~/Library/Preferences/dev.prateekthakur.Orbit.plist` |
| Window size and position | The same preferences file (`NSWindow Frame OrbitMainWindow`) |

Orbit never moves your files into these folders. To reset the app, use **Preferences ▸ Storage & Data ▸ Reset Preferences…**, or quit Orbit and delete the files above.

## Scans

- **"Limited access" in the status bar / protected folders are skipped**: grant Full Disk Access (see [Getting started](getting-started.md)) and **reopen Orbit**.
- **A category is empty**: Orbit lists only folders that exist and are not empty. Developer groups need a scan that covers them (Developer, Full or Deep). **Deep Cleanup** needs the **Deep cleanup** switch or the Deep strategy.
- **Leftovers look wrong**: Orbit asks Spotlight whether an app with that bundle identifier is installed. Apps on external drives or excluded from Spotlight can look uninstalled, which is why every leftover is marked **Review carefully**.
- **Scan Entire Mac is slow**: it reads every accessible file. Use **Stop Scan**; partial results are kept.

## Cleanup

- **An item was skipped**: the report says why. Common reasons: it changed after the scan, it no longer exists, it is outside the scanned folder, it is inside an app bundle, or it is in your exclusion list.
- **No space was freed**: moving to the Trash doesn't free space until you empty it (**Trash Bins**).
- **Put Back All isn't offered**: Orbit finds where an item landed by reading `~/.Trash`, which needs Full Disk Access.
- **"Trash can't be read"**: same cause; grant Full Disk Access.

## Similar Photos

HEIC photos are skipped and are not compared. Only the first 2,500 photos in a folder are examined; choose a smaller folder for more.

## The window and display

- **Interface looks too large or small**: **Preferences ▸ General ▸ Interface Size**.
- **No tiling menu on the green button**: the window can only tile to sizes it can shrink to; it can't go below 720×520.
- **Sidebar disappeared**: it hides automatically below about 860 px wide. Widen the window.

## Updates

**Check for Updates…** asks GitHub for the latest release. If it fails, Orbit reports why (no connection, rate limited, and so on). Turn off **Check for updates automatically** under **Preferences ▸ General** to stay fully offline.

## Reporting a bug

Use the bug icon in the status bar, or open an issue at <https://github.com/prateekthakur272/Orbit/issues/new>. Include your macOS version and what the report dialog said.
