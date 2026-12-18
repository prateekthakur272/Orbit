import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:orbit_flutter/core/app_config.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/core/update_checker.dart';
import 'package:orbit_flutter/src/rust/api/apps.dart';
import 'package:orbit_flutter/src/rust/api/dev.dart';
import 'package:orbit_flutter/src/rust/api/duplicates.dart';
import 'package:orbit_flutter/src/rust/api/explorer.dart';
import 'package:orbit_flutter/src/rust/api/large_files.dart';
import 'package:orbit_flutter/src/rust/api/photos.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/src/rust/api/trash_bins.dart' as tb;
import 'package:orbit_flutter/src/rust/api/types.dart';

Future<String?> pickFolder(String message, {String? start}) =>
    FilePicker.platform.getDirectoryPath(dialogTitle: message, initialDirectory: start);

bool isGone(Outcome o) => o.when(completed: () => true, skipped: (why) => why.startsWith('No longer exists'), failed: (_) => false);
bool isCompleted(Outcome o) => o.when(completed: () => true, skipped: (_) => false, failed: (_) => false);
String describeOutcome(Outcome o) =>
    o.when(completed: () => 'Moved to Trash', skipped: (w) => 'Skipped: $w', failed: (w) => 'Failed: $w');

enum Section {
  smartCare, protection, performance, uninstaller, appUpdates, spaceExplorer, duplicates, similarPhotos,
  group, trashBins, largeFiles, history
}

class Nav extends ChangeNotifier {
  Section section = Section.smartCare;
  /// Only meaningful for [Section.group]; null is the developer overview.
  DevGroup? group;

  void go(Section s, {DevGroup? group}) {
    section = s;
    this.group = group;
    notifyListeners();
  }
}

enum ModalKind { settings, about, developer, update }

class ShellUi extends ChangeNotifier {
  ShellUi(this.prefs, this.toast) : _checker = UpdateChecker(prefs);
  final PrefsModel prefs;
  final ToastCenter toast;
  final UpdateChecker _checker;

  bool paletteOpen = false;
  ModalKind? modal;
  /// Version offered by the update dialog.
  String? updateVersion;
  /// Newer version found by a check; shown as a download icon in the status bar.
  String? availableUpdate;
  bool checkingUpdates = false;

  void setPalette(bool v) {
    paletteOpen = v;
    notifyListeners();
  }

  void togglePalette() => setPalette(!paletteOpen);

  void openModal(ModalKind k) {
    paletteOpen = false;
    modal = k;
    notifyListeners();
  }

  void closeModal() {
    modal = null;
    notifyListeners();
  }

  /// "Later": remember the dismissal so the dialog isn't shown again for this version.
  void dismissUpdate() {
    final v = updateVersion;
    if (v != null) _checker.dismissVersion(v);
    closeModal();
  }

  void downloadUpdate(void Function(String url) open) {
    availableUpdate = null;
    modal = null;
    notifyListeners();
    open(AppConfig.RELEASES_URL);
  }

  /// Quiet check at startup: only shows the dialog for a newer, not-yet-dismissed version.
  Future<void> checkOnLaunch() async {
    if (!prefs.autoCheckUpdates) return;
    final r = await _checker.check(AppMetadata.version);
    if (!r.hasUpdate) return;
    availableUpdate = r.version;
    if (r.shouldShowDialog && modal == null) {
      updateVersion = r.version;
      modal = ModalKind.update;
    }
    notifyListeners();
  }

  /// Manual "Check for Updates…": ignores earlier dismissals and always reports the outcome.
  Future<void> checkNow() async {
    if (checkingUpdates) return;
    checkingUpdates = true;
    notifyListeners();
    _checker.clearDismissed();
    final r = await _checker.check(AppMetadata.version);
    checkingUpdates = false;
    if (r.failed) {
      toast.show("Couldn't check for updates: ${r.error}", isWarning: true);
    } else if (r.hasUpdate) {
      availableUpdate = r.version;
      updateVersion = r.version;
      modal = ModalKind.update;
    } else {
      availableUpdate = null;
      toast.show('${AppConfig.NAME} is up to date (${AppMetadata.version})');
    }
    notifyListeners();
  }
}

// MARK: Large & old files + volume

class AppModel extends ChangeNotifier {
  AppModel() {
    refreshVolume();
    checkFullDiskAccess();
  }

  String? scope;
  bool scanning = false;
  LargeResult? result;
  int filesExamined = 0, bytesExamined = 0;
  String currentFolder = '';
  DateTime scanStartedAt = DateTime.now();
  sys.VolumeInfo? volume;
  bool hasFullDiskAccess = true;

  // Presentation
  final Set<String> selection = {};
  int thresholdBytes = 100000000;
  String searchText = '';
  FileKind? kindFilter;
  int minimumAgeDays = 0;
  String sortKey = 'size';
  bool sortAsc = false;

  // Cleanup
  bool isCleaning = false;
  List<FileResult>? report;

  bool get isWholeMac => scope == '/';

  Future<void> refreshVolume() async {
    volume = await sys.volumeInfo();
    notifyListeners();
  }

  Future<void> checkFullDiskAccess() async {
    final v = await sys.hasFullDiskAccess();
    if (v != hasFullDiskAccess) {
      hasFullDiskAccess = v;
      notifyListeners();
    }
  }

  void openFullDiskAccessSettings() =>
      sys.openUrl(url: 'x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles');

  Future<void> chooseFolder() async {
    final p = await pickFolder('Choose a folder for Orbit to scan. Orbit only reads inside the folder you pick.');
    if (p != null) setScope(p);
  }

  void setScope(String path) {
    if (scanning) return;
    scope = path;
    result = null;
    selection.clear();
    notifyListeners();
  }

  void scanEntireMac() {
    if (scanning) return;
    scope = '/';
    startScan();
  }

  void use(String path) {
    if (scanning) return;
    setScope(path);
    startScan();
  }

  void startScan() {
    final root = scope;
    if (root == null || scanning) return;
    scanning = true;
    filesExamined = 0;
    bytesExamined = 0;
    currentFolder = '';
    scanStartedAt = DateTime.now();
    selection.clear();
    notifyListeners();
    scanLargeFiles(root: root).listen((e) {
      e.when(
        progress: (files, bytes, folder) {
          filesExamined = files;
          bytesExamined = bytes;
          currentFolder = folder;
          notifyListeners();
        },
        done: (r) {
          result = r;
          scanning = false;
          notifyListeners();
          refreshVolume();
        },
      );
    });
  }

  void cancelScan() => cancelTask(kind: TaskKind.largeFiles);

  List<ScannedFile> get visibleFiles {
    final files = result?.files ?? [];
    final q = searchText.trim().toLowerCase();
    final cutoff = DateTime.now().subtract(Duration(days: minimumAgeDays));
    final list = files.where((f) {
      if (f.allocated < thresholdBytes) return false;
      if (kindFilter != null && f.kind != kindFilter) return false;
      if (minimumAgeDays != 0 && fromSecs(f.modified).isAfter(cutoff)) return false;
      if (q.isNotEmpty && !f.name.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
    int cmp(ScannedFile a, ScannedFile b) => switch (sortKey) {
          'name' => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          'modified' => a.modified.compareTo(b.modified),
          _ => a.allocated.compareTo(b.allocated),
        };
    list.sort((a, b) => sortAsc ? cmp(a, b) : cmp(b, a));
    return list;
  }

  List<ScannedFile> get selectedFiles =>
      (result?.files ?? []).where((f) => selection.contains(f.path)).toList()..sort((a, b) => b.allocated.compareTo(a.allocated));
  int get selectedBytes => selectedFiles.fold(0, (a, f) => a + f.allocated);

  void setSort(String key) {
    if (sortKey == key) {
      sortAsc = !sortAsc;
    } else {
      sortKey = key;
      sortAsc = key == 'name';
    }
    notifyListeners();
  }

  void setSelected(String path, bool on) {
    on ? selection.add(path) : selection.remove(path);
    notifyListeners();
  }

  void changed() => notifyListeners();

  Future<List<FileResult>?> executeCleanup(ToastCenter toast) async {
    final root = scope;
    final files = selectedFiles;
    if (isCleaning || root == null || files.isEmpty) return null;
    isCleaning = true;
    notifyListeners();
    final out = await executeFileCleanup(files: files, scope: root);
    final gone = out.where((r) => isGone(r.outcome)).map((r) => r.file.path).toSet();
    final r = result;
    if (r != null) {
      result = LargeResult(
        files: r.files.where((f) => !gone.contains(f.path)).toList(), filesExamined: r.filesExamined, bytesExamined: r.bytesExamined,
        skippedCount: r.skippedCount, skippedSample: r.skippedSample, truncated: r.truncated, status: r.status, finishedAt: r.finishedAt);
    }
    selection.removeAll(gone);
    report = out;
    toast.show('Moved ${out.where((r) => isCompleted(r.outcome)).length} file(s) to the Trash');
    isCleaning = false;
    notifyListeners();
    refreshVolume();
    return out;
  }
}

// MARK: Developer / system cleanup

enum DevSort { size, name, age }

class DevModel extends ChangeNotifier {
  DevModel(this.prefs, this.history, this.toast) {
    refreshTrash();
  }
  final PrefsModel prefs;
  final HistoryModel history;
  final ToastCenter toast;

  final String home = sys.realHome();
  bool scanning = false;
  DevScanResult? result;
  int itemsFound = 0;
  String current = '';
  DateTime startedAt = DateTime.now();
  bool isCleaning = false;
  String searchText = '';
  bool deepScan = false;
  DevSort sort = DevSort.size;
  int minimumAgeDays = 0;
  List<tb.TrashEntry> trashEntries = [];
  bool trashReadable = true;
  bool trashLoaded = false;
  final Set<DevGroup> scannedGroups = {};
  String? emptyTrashSummary;
  final Set<String> selection = {};
  List<DevItemResult>? report;
  ({int done, int total, String current})? cleanProgress;

  int get trashItemCount => trashEntries.length;
  int get trashBytes => trashEntries.fold(0, (a, e) => a + e.bytes);

  List<DevItem> get items => result?.items ?? [];
  int get totalBytes => items.fold(0, (a, i) => a + i.bytes);
  List<DevItem> itemsIn(DevGroup g) => items.where((i) => i.group == g).toList();
  bool hasScanned(DevGroup g) => scannedGroups.contains(g);
  int bytesIn(DevGroup g) => itemsIn(g).fold(0, (a, i) => a + i.bytes);

  List<DevItem> get visibleItems {
    final q = searchText.trim().toLowerCase();
    final cutoff = DateTime.now().subtract(Duration(days: minimumAgeDays));
    final list = items.where((i) {
      if (minimumAgeDays != 0 && fromSecs(i.modified).isAfter(cutoff)) return false;
      return q.isEmpty || i.title.toLowerCase().contains(q) || i.tool.toLowerCase().contains(q) || i.path.toLowerCase().contains(q);
    }).toList();
    switch (sort) {
      case DevSort.size: list.sort((a, b) => b.bytes.compareTo(a.bytes));
      case DevSort.name: list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case DevSort.age: list.sort((a, b) => a.modified.compareTo(b.modified));
    }
    return list;
  }

  List<DevItem> get selectedItems => items.where((i) => selection.contains(i.path)).toList();
  int get selectedBytes => selectedItems.fold(0, (a, i) => a + i.bytes);

  void changed() => notifyListeners();

  void selectVisibleRegenerable() {
    selection.addAll(visibleItems.where((i) => i.risk == DevRisk.regenerable && i.selectable).map((i) => i.path));
    notifyListeners();
  }

  void setSelected(DevItem item, bool on) {
    if (on && item.selectable) {
      selection.add(item.path);
    } else {
      selection.remove(item.path);
    }
    notifyListeners();
  }

  Future<void> refreshTrash() async {
    final entries = await tb.trashEntries();
    trashReadable = entries != null;
    trashEntries = entries ?? [];
    trashLoaded = true;
    notifyListeners();
  }

  /// Permanent. The view must have shown a separate confirmation first.
  Future<void> emptyTrashNow() async {
    if (isCleaning) return;
    isCleaning = true;
    notifyListeners();
    final out = await tb.emptyTrash();
    toast.show('Trash emptied: ${out.removed} item(s) removed');
    emptyTrashSummary = 'Removed ${out.removed} item(s) permanently.'
        '${out.failed.isEmpty ? '' : " ${out.failed.length} couldn't be removed: ${out.failed.first.reason}"}';
    isCleaning = false;
    await refreshTrash();
  }

  /// Scans only [groups]; results for other groups from earlier scans are kept.
  void scan(Set<DevGroup> groups) {
    if (scanning) return;
    scanning = true;
    itemsFound = 0;
    current = '';
    startedAt = DateTime.now();
    notifyListeners();
    scanDev(home: home, groups: groups.toList(), deep: deepScan).listen((e) {
      e.when(
        progress: (found, cur) {
          itemsFound = found;
          current = cur;
          notifyListeners();
        },
        done: (r) {
          final failed = r.status.when(completed: () => false, cancelled: () => false, failed: (_) => true);
          final scannedItems = r.items.where((i) => !prefs.isExcluded(i.path)).toList();
          var merged = scannedItems;
          if (!failed) {
            merged = [...items.where((i) => !groups.contains(i.group)), ...scannedItems]..sort((a, b) => b.bytes.compareTo(a.bytes));
          }
          result = DevScanResult(items: merged, skippedCount: r.skippedCount, status: r.status, finishedAt: r.finishedAt);
          selection.retainAll(merged.map((i) => i.path).toSet());
          final done = r.status.when(completed: () => true, cancelled: () => false, failed: (_) => false);
          if (done) {
            scannedGroups.addAll(groups);
            final found = merged.where((i) => groups.contains(i.group)).fold<int>(0, (a, i) => a + i.bytes);
            toast.show('Scan complete: ${fmtBytes(found)} found');
          }
          scanning = false;
          notifyListeners();
          refreshTrash();
        },
      );
    });
  }

  void cancel() => cancelTask(kind: TaskKind.dev);

  Future<void> executeCleanup({String source = 'Cleanup'}) async {
    final chosen = selectedItems;
    if (isCleaning || chosen.isEmpty) return;
    isCleaning = true;
    cleanProgress = (done: 0, total: chosen.length, current: '');
    notifyListeners();
    final done = Completer<List<DevItemResult>>();
    executeDevCleanup(items: chosen, home: home, extraRoots: const [], blocked: const {}, excluded: prefs.excluded).listen((e) {
      e.when(
        progress: (d, t, c) {
          cleanProgress = (done: d, total: t, current: c);
          notifyListeners();
        },
        done: (r) => done.complete(r),
      );
    });
    final out = await done.future;
    final gone = out.where((r) => isGone(r.outcome)).map((r) => r.item.path).toSet();
    final r = result;
    if (r != null) {
      result = DevScanResult(items: r.items.where((i) => !gone.contains(i.path)).toList(), skippedCount: r.skippedCount, status: r.status, finishedAt: r.finishedAt);
    }
    selection.removeAll(gone);
    report = out;
    history.record(source, out);
    final moved = out.where((r) => isCompleted(r.outcome));
    toast.show('Moved ${moved.length} item(s) to the Trash (about ${fmtBytes(moved.fold(0, (a, r) => a + r.item.bytes))})');
    isCleaning = false;
    cleanProgress = null;
    notifyListeners();
    refreshTrash();
  }

  /// Stops after the item in flight; everything not yet reached is reported as skipped.
  void cancelCleanup() => cancelTask(kind: TaskKind.cleanup);

  Future<void> putBackAll(List<DevItemResult> rep) async {
    final pairs = rep
        .where((r) => isCompleted(r.outcome) && r.trashedPath != null)
        .map((r) => PutBackPair(trashedPath: r.trashedPath!, originalPath: r.item.path))
        .toList();
    final out = await putBack(pairs: pairs);
    final restored = rep.where((r) => out.restored.contains(r.item.path)).map((r) => r.item);
    final r = result;
    if (r != null) {
      final existing = r.items.map((i) => i.path).toSet();
      final all = [...r.items, ...restored.where((i) => !existing.contains(i.path))]..sort((a, b) => b.bytes.compareTo(a.bytes));
      result = DevScanResult(items: all, skippedCount: r.skippedCount, status: r.status, finishedAt: r.finishedAt);
    }
    var msg = 'Put back ${out.restored.length} item(s)';
    if (out.blocked > 0) msg += '; ${out.blocked} could not be restored (already moved, emptied, or something is in the way)';
    toast.show(msg);
    report = null;
    notifyListeners();
    refreshTrash();
  }

  /// Adds the item's folder to the user's exclusions and drops it from the current results.
  void exclude(DevItem item) {
    prefs.addExclusion(item.path);
    final r = result;
    if (r != null) {
      result = DevScanResult(items: r.items.where((i) => i.path != item.path).toList(), skippedCount: r.skippedCount, status: r.status, finishedAt: r.finishedAt);
    }
    selection.remove(item.path);
    toast.show('Orbit will leave ${item.title} alone. Manage this in Settings.');
    notifyListeners();
  }
}

// MARK: Shared runner for duplicates / similar photos

class FileCleanupRunner extends ChangeNotifier {
  final Set<String> selection = {};
  bool isCleaning = false;
  List<FileResult>? report;

  void clear() {
    selection.clear();
    notifyListeners();
  }

  void toggle(String path, bool on) {
    on ? selection.add(path) : selection.remove(path);
    notifyListeners();
  }

  void setAll(Iterable<String> paths, bool on) {
    on ? selection.addAll(paths) : selection.removeAll(paths);
    notifyListeners();
  }

  Future<void> run(List<ScannedFile> files, String scope, ToastCenter toast, void Function(Set<String>) onGone) async {
    if (isCleaning || files.isEmpty) return;
    isCleaning = true;
    notifyListeners();
    final out = await executeFileCleanup(files: files, scope: scope);
    final gone = out.where((r) => isGone(r.outcome)).map((r) => r.file.path).toSet();
    selection.removeAll(gone);
    onGone(gone);
    report = out;
    toast.show('Moved ${out.where((r) => isCompleted(r.outcome)).length} file(s) to the Trash');
    isCleaning = false;
    notifyListeners();
  }
}

class DuplicatesModel extends ChangeNotifier {
  String? scope;
  DuplicateResult? result;
  bool scanning = false;
  String stage = 'Listing files';
  int done = 0;
  int minimumMB = 1;
  final runner = FileCleanupRunner();

  Future<void> choose() async {
    if (scanning) return;
    final p = await pickFolder('Choose a folder to search for duplicate files.');
    if (p != null) use(p);
  }

  void use(String path) {
    if (scanning) return;
    scope = path;
    result = null;
    runner.clear();
    notifyListeners();
  }

  void setMinimum(int mb) {
    minimumMB = mb;
    notifyListeners();
  }

  void scan() {
    final root = scope;
    if (root == null || scanning) return;
    scanning = true;
    runner.clear();
    notifyListeners();
    findDuplicates(root: root, minimumSize: minimumMB * 1000000).listen((e) {
      e.when(
        progress: (s, d) {
          stage = s;
          done = d;
          notifyListeners();
        },
        done: (r) {
          result = r;
          scanning = false;
          notifyListeners();
        },
      );
    });
  }

  void cancel() => cancelTask(kind: TaskKind.duplicates);

  List<ScannedFile> get allFiles => result?.groups.expand((g) => g.files).toList() ?? [];
  List<ScannedFile> get selectedFiles => allFiles.where((f) => runner.selection.contains(f.path)).toList();
  int get selectedBytes => selectedFiles.fold(0, (a, f) => a + f.allocated);
  /// Groups where every copy is selected. Orbit refuses to review these: at least one copy must stay.
  List<DuplicateGroup> get fullySelectedGroups =>
      (result?.groups ?? []).where((g) => g.files.every((f) => runner.selection.contains(f.path))).toList();

  void keepOldest(DuplicateGroup g) {
    runner.selection.removeAll(g.files.map((f) => f.path));
    runner.selection.addAll(g.files.skip(1).map((f) => f.path));
    runner.notifyListeners();
  }

  void removeGone(Set<String> gone) {
    final r = result;
    if (r == null) return;
    final groups = <DuplicateGroup>[];
    for (final g in r.groups) {
      final files = g.files.where((f) => !gone.contains(f.path)).toList();
      if (files.length > 1) groups.add(DuplicateGroup(id: g.id, fileSize: g.fileSize, files: files));
    }
    result = DuplicateResult(status: r.status, groups: groups, filesExamined: r.filesExamined);
    notifyListeners();
  }
}

enum Strictness {
  veryClose('Very close', 4), close('Close', 10), loose('Loose', 16);

  const Strictness(this.label, this.distance);
  final String label;
  final int distance;
}

class PhotosModel extends ChangeNotifier {
  String? scope;
  PhotoResult? result;
  bool scanning = false;
  int done = 0, total = 0;
  Strictness strictness = Strictness.close;
  final runner = FileCleanupRunner();

  Future<void> choose() async {
    if (scanning) return;
    final p = await pickFolder('Choose a folder of photos to compare.');
    if (p != null) use(p);
  }

  void use(String path) {
    if (scanning) return;
    scope = path;
    result = null;
    runner.clear();
    notifyListeners();
  }

  void setStrictness(Strictness s) {
    strictness = s;
    notifyListeners();
  }

  void scan() {
    final root = scope;
    if (root == null || scanning) return;
    scanning = true;
    done = 0;
    total = 0;
    runner.clear();
    notifyListeners();
    findSimilarPhotos(root: root, maxDistance: strictness.distance).listen((e) {
      e.when(
        progress: (d, t) {
          done = d;
          total = t;
          notifyListeners();
        },
        done: (r) {
          result = r;
          scanning = false;
          notifyListeners();
        },
      );
    });
  }

  void cancel() => cancelTask(kind: TaskKind.photos);

  List<ScannedFile> get selectedFiles =>
      (result?.groups.expand((g) => g.files) ?? []).where((f) => runner.selection.contains(f.path)).toList();
  int get selectedBytes => selectedFiles.fold(0, (a, f) => a + f.allocated);
  int get fullySelectedGroups =>
      (result?.groups ?? []).where((g) => g.files.every((f) => runner.selection.contains(f.path))).length;

  void removeGone(Set<String> gone) {
    final r = result;
    if (r == null) return;
    final groups = <SimilarPhotoGroup>[];
    for (final g in r.groups) {
      final files = g.files.where((f) => !gone.contains(f.path)).toList();
      if (files.length > 1) groups.add(SimilarPhotoGroup(id: g.id, files: files));
    }
    result = PhotoResult(status: r.status, groups: groups, photosExamined: r.photosExamined, truncated: r.truncated);
    notifyListeners();
  }
}

// MARK: Space explorer

class ExplorerModel extends ChangeNotifier {
  String? root;
  String? current;
  List<ExplorerEntry> entries = [];
  bool loading = false;
  bool unreadable = false;
  StreamSubscription<ExplorerEvent>? _sub;

  Future<void> choose({String? start}) async {
    final p = await pickFolder('Choose a folder to explore. Orbit only reads it.', start: start);
    if (p != null) use(p);
  }

  void use(String path) {
    root = path;
    open(path);
  }

  void up() {
    final c = current;
    if (c == null || c == root) return;
    open(parentPath(c));
  }

  bool get canGoUp => current != null && current != root;

  void open(String dir) {
    _sub?.cancel();
    current = dir;
    entries = [];
    unreadable = false;
    loading = true;
    notifyListeners();
    _sub = exploreDir(dir: dir).listen((e) {
      e.when(
        entry: (en) {
          entries = [...entries, en]..sort((a, b) => b.bytes.compareTo(a.bytes));
          notifyListeners();
        },
        done: (u) {
          unreadable = u;
          loading = false;
          notifyListeners();
        },
      );
    });
  }
}

// MARK: Apps

class UninstallPlan {
  UninstallPlan(this.app, this.related) : selection = related.where((r) => r.strongMatch).map((r) => r.item.path).toSet();
  final AppInfo app;
  final List<RelatedFile> related;
  final Set<String> selection;

  DevItem get appItem => DevItem(
      path: app.path, title: '${app.name}.app', tool: 'Application', group: DevGroup.leftovers, risk: DevRisk.caution,
      reason: 'The application itself.', bytes: app.bytes, modified: app.modified, ident: app.ident, selectable: true);
  List<DevItem> get chosen => [appItem, ...related.where((r) => selection.contains(r.item.path)).map((r) => r.item)];
  int get bytes => chosen.fold(0, (a, i) => a + i.bytes);
}

class AppsModel extends ChangeNotifier {
  AppsModel(this.prefs, this.history, this.toast);
  final PrefsModel prefs;
  final HistoryModel history;
  final ToastCenter toast;

  List<AppInfo> apps = [];
  bool loaded = false, loading = false, isWorking = false;
  String searchText = '';
  UninstallPlan? plan;
  List<DevItemResult>? report;
  final List<String> extraRoots = [];

  List<AppInfo> get visibleApps {
    final q = searchText.trim().toLowerCase();
    return q.isEmpty ? apps : apps.where((a) => a.name.toLowerCase().contains(q) || (a.bundleId ?? '').toLowerCase().contains(q)).toList();
  }

  Future<void> load() async {
    if (loading) return;
    loading = true;
    notifyListeners();
    apps = await installedApps(roots: [...await applicationRoots(), ...extraRoots]);
    loaded = true;
    loading = false;
    notifyListeners();
  }

  Future<void> addRoot() async {
    final p = await pickFolder('Select an additional folder that contains apps.', start: '/Applications');
    if (p == null) return;
    extraRoots.add(p);
    loaded = false;
    await load();
  }

  Future<void> beginUninstall(AppInfo app, String home) async {
    final related = await relatedFiles(app: app, home: home);
    plan = UninstallPlan(app, related);
    notifyListeners();
  }

  void setSearch(String v) {
    searchText = v;
    notifyListeners();
  }

  void cancelPlan() {
    plan = null;
    notifyListeners();
  }

  void toggle(String path, bool on) {
    on ? plan?.selection.add(path) : plan?.selection.remove(path);
    notifyListeners();
  }

  Future<void> executeUninstall(String home) async {
    final p = plan;
    if (p == null || isWorking) return;
    isWorking = true;
    notifyListeners();
    final blocked = <String, String>{};
    if (await isAppRunning(appPath: p.app.path)) blocked[p.appItem.path] = 'The app is running. Quit it first.';
    final roots = [...await applicationRoots(), ...extraRoots];
    final done = Completer<List<DevItemResult>>();
    executeDevCleanup(items: p.chosen, home: home, extraRoots: roots, blocked: blocked, excluded: prefs.excluded).listen((e) {
      e.when(progress: (a, b, c) {}, done: (r) => done.complete(r));
    });
    final out = await done.future;
    if (out.any((r) => r.item.path == p.appItem.path && isCompleted(r.outcome))) {
      apps = apps.where((a) => a.path != p.app.path).toList();
      toast.show('${p.app.name} moved to the Trash');
    }
    report = out;
    history.record('Uninstall ${p.app.name}', out);
    plan = null;
    isWorking = false;
    notifyListeners();
  }

  void clearReport() {
    report = null;
    notifyListeners();
  }
}

class ProtectionModel extends ChangeNotifier {
  List<sys.StartupItem> items = [];
  bool loaded = false;

  Future<void> load(String home) async {
    items = await sys.startupItems(home: home);
    loaded = true;
    notifyListeners();
  }
}
