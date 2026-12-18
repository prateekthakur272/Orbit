# User manual

## Navigating

- The **sidebar** lists every page. After a scan, a **Cleanup** and a **Developer Cleanup** section appear with a size badge per category.
- Drag the sidebar's right edge to resize it, or toggle it with **⌘B**. In a narrow window it hides itself.
- Press **⌘K** to search pages and actions. **⌘1** to **⌘9** jump to the main pages.
- The status bar (bottom) shows current activity, free space, selection size, Trash size and Full Disk Access.

## Smart Care

1. Pick a depth (**Quick**, **Developer**, **Full**, **Deep**). Hover a chip for its description. The choice is remembered and used by the sidebar's **Smart Scan** button.
2. Click **Scan Mac**. Use **Stop Scan** to cancel; results found so far are kept and marked partial.
3. Review the summary tiles and open any category card.

## Reviewing and cleaning a category

Each item shows its name, tool, **risk label**, why it's safe or risky, its path, size and how long it has been untouched.

- Tick items one by one, or use **Select Safe** (regenerable items in that category), **Select All Regenerable** (everything visible), or **Select All**. **Select All** warns you first if it includes "Review carefully" items.
- Search, filter by age and sort with the toolbar above the list.
- Click **Review…** at the bottom. The sheet shows every item and the total. Remove rows you changed your mind about.
- Click **Move N to Trash**. Orbit rechecks each item and reports what moved, what was skipped and why.
- Click **Put Back All** in the results dialog to undo, or empty the Trash later to free the space.

Right-click an item (or use its **…** button) for **Show in Finder**, **Copy path** and **Always leave this alone**. Excluded paths are listed under **Preferences ▸ Cleanup** and are checked again right before anything moves.

## Large & Old Files

Choose a folder (or **Scan Entire Mac**) and click **Scan**. Filter by name, type, age and minimum size; click a column header to sort. Only the largest 5,000 files are kept. Select files, click **Review…**, and confirm. Files outside the scanned folder, inside app bundles or in protected system locations are never moved.

## Duplicate Finder and Similar Photos

Pick a folder and click **Scan**. In each group, tick the copies to remove; **Keep oldest, select the rest** does that for a duplicate group in one click. Orbit refuses to review a group where every copy is selected. Similar Photos supports JPEG, PNG, GIF, BMP, TIFF and WebP (not HEIC) and compares up to 2,500 photos per scan.

## Space Explorer

Choose a folder or **Home Folder**. Click a folder to open it, **Up** to go back, right-click for **Show in Finder**. It is read-only.

## Uninstaller

Click **Uninstall…** next to an app. Exact matches for the app's identifier are pre-selected; items matched by name only are not, so check them. Everything moves to the Trash. Apple's own apps are never listed, and a running app is skipped.

## Trash Bins

Shows what is in `~/.Trash`. **Empty Trash…** permanently deletes everything in it after a separate confirmation. Orbit never empties the Trash as part of another action.

## Preferences (⌘,)

| Tab | What it controls |
|---|---|
| **General** | Theme (System / Dark / Light), interface size (80 / 90 / 100%), sidebar, automatic update check, **Check for Updates…**, About |
| **Cleanup** | Default scan strategy, excluded folders |
| **Access** | Full Disk Access status, home folder, Trash readability |
| **Storage & Data** | Where history is kept, clear history, reset preferences |

![Preferences](screenshots/preferences.png)

## About and the developer

The status bar's **ⓘ** opens About; the GitHub mark opens the developer and project links (source, releases, report an issue).

![Developer](screenshots/developer.png)
