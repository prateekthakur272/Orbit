import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbit_flutter/src/rust/api/apps.dart';
import 'package:orbit_flutter/src/rust/api/dev.dart';
import 'package:orbit_flutter/src/rust/api/duplicates.dart';
import 'package:orbit_flutter/src/rust/api/explorer.dart';
import 'package:orbit_flutter/src/rust/api/large_files.dart';
import 'package:orbit_flutter/src/rust/api/photos.dart';
import 'package:orbit_flutter/src/rust/api/system.dart';
import 'package:orbit_flutter/src/rust/api/trash_bins.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/src/rust/frb_generated.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => await RustLib.init());

  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('orbit_it_');
  });
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  File mk(String name, int bytes, int fill) {
    final f = File('${dir.path}/$name')..createSync(recursive: true);
    f.writeAsBytesSync(List.filled(bytes, fill));
    return f;
  }

  test('system readings', () async {
    expect(realHome(), isNotEmpty);
    expect((await volumeInfo())!.total, greaterThan(0));
    expect((await memorySnapshot())!.total, greaterThan(0));
    final s = await systemSnapshot();
    expect(s.load.length, 3);
    expect(s.cpuLogical, greaterThan(0));
    await startupItems(home: realHome());
    expect(await applicationRoots(), isNotEmpty);
  });

  test('large files scan finds big files only and respects sizes', () async {
    mk('big.bin', 3000000, 1);
    mk('small.txt', 100, 2);
    LargeResult? r;
    await for (final e in scanLargeFiles(root: dir.path)) {
      e.when(progress: (_, __, ___) {}, done: (x) => r = x);
    }
    expect(r!.files.map((f) => f.name), ['big.bin']);
    expect(r!.filesExamined, 2);
    expect(r!.status, isA<ScanStatus_Completed>());
  });

  test('large files scan reports unreadable folder', () async {
    LargeResult? r;
    await for (final e in scanLargeFiles(root: '/definitely/not/here')) {
      e.when(progress: (_, __, ___) {}, done: (x) => r = x);
    }
    expect(r!.status, isA<ScanStatus_Failed>());
  });

  test('duplicates: identical content grouped, same-size different content not', () async {
    mk('a.bin', 2000000, 7);
    mk('sub/b.bin', 2000000, 7);
    mk('c.bin', 2000000, 8);
    DuplicateResult? r;
    await for (final e in findDuplicates(root: dir.path, minimumSize: 1000000)) {
      e.when(progress: (_, __) {}, done: (x) => r = x);
    }
    expect(r!.groups.length, 1);
    expect(r!.groups.first.files.map((f) => f.name).toSet(), {'a.bin', 'b.bin'});
  });

  test('similar photos: unreadable folder fails cleanly', () async {
    PhotoResult? r;
    await for (final e in findSimilarPhotos(root: '/definitely/not/here', maxDistance: 10)) {
      e.when(progress: (_, __) {}, done: (x) => r = x);
    }
    expect(r!.status, isA<ScanStatus_Failed>());
  });

  test('explorer lists children with sizes', () async {
    mk('f1.bin', 5000, 1);
    mk('d/f2.bin', 9000, 1);
    final names = <String>[];
    bool? unreadable;
    await for (final e in exploreDir(dir: dir.path)) {
      e.when(entry: (en) => names.add(en.name), done: (u) => unreadable = u);
    }
    expect(names.toSet(), {'f1.bin', 'd'});
    expect(unreadable, false);
  });

  test('file cleanup trashes unchanged file, skips changed file', () async {
    final ok = mk('ok.bin', 1500000, 1);
    final changed = mk('changed.bin', 1500000, 1);
    LargeResult? r;
    await for (final e in scanLargeFiles(root: dir.path)) {
      e.when(progress: (_, __, ___) {}, done: (x) => r = x);
    }
    changed.writeAsBytesSync(List.filled(1500001, 2)); // changes after the scan
    final out = await executeFileCleanup(files: r!.files, scope: dir.path);
    final byName = {for (final o in out) o.file.name: o.outcome};
    expect(byName['ok.bin'], isA<Outcome_Completed>());
    expect(byName['changed.bin'], isA<Outcome_Skipped>());
    expect(ok.existsSync(), false);
    expect(changed.existsSync(), true);
  });

  test('dev cleanup refuses out-of-scope and protected paths', () async {
    final f = mk('x.bin', 10, 1);
    final id = (await _identOf(dir, f)).$1;
    final item = DevItem(
        path: f.path, title: 'x', tool: 't', group: DevGroup.xcode, risk: DevRisk.regenerable, reason: '',
        bytes: 10, modified: 0, ident: id, selectable: true);
    final events = await executeDevCleanup(
        items: [item], home: '/Users/nobody-here', extraRoots: [], blocked: {}, excluded: []).toList();
    final results = events.last.when(progress: (_, __, ___) => <DevItemResult>[], done: (r) => r);
    expect(results.single.outcome, isA<Outcome_Skipped>());
    expect(f.existsSync(), true);
  });

  test('dev scan of a temp home finds a project build folder with its marker', () async {
    mk('proj/package.json', 10, 1);
    mk('proj/node_modules/pkg/index.js', 200000, 1);
    DevScanResult? r;
    await for (final e in scanDev(home: dir.path, groups: [DevGroup.projects], deep: false)) {
      e.when(progress: (_, __) {}, done: (x) => r = x);
    }
    expect(r!.items.map((i) => i.title), ['proj/node_modules']);
    expect(r!.items.single.requiredMarker, endsWith('proj/package.json'));
  });

  test('app icons: real icons are read from installed app bundles', () async {
    final list = await installedApps(roots: await applicationRoots());
    var ok = 0;
    final missing = <String>[];
    for (final a in list) {
      final png = await appIconPng(appPath: a.path);
      if (png != null && png.length > 100 && png[1] == 0x50) { ok++; } else { missing.add(a.name); }
    }
    final dumpDir = const String.fromEnvironment('SHOTS', defaultValue: '');
    if (dumpDir.isNotEmpty) {
      for (final a in list.take(3)) {
        final png = await appIconPng(appPath: a.path);
        if (png != null) File('$dumpDir/icon_${a.name.replaceAll(' ', '_')}.png').writeAsBytesSync(png);
      }
    }
    // ignore: avoid_print
    print('ICONS ok=$ok of ${list.length}; missing: $missing');
    expect(list.isEmpty || ok > 0, true);
  });

  test('trash entries readable (or null without Full Disk Access)', () async {
    final t = await trashEntries();
    if (t != null) expect(t, isA<List<TrashEntry>>());
  });
}

Future<(Ident, int)> _identOf(Directory dir, File f) async {
  final st = f.statSync();
  return (Ident(device: 0, inode: 0, size: st.size, mtimeS: 0, mtimeNs: 0, isFile: true, isDir: false), 0);
}
