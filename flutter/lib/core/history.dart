import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:path_provider/path_provider.dart';

class HistoryLine {
  HistoryLine(this.title, this.path, this.bytes, this.status, this.detail);
  final String title, path, status;
  final int bytes;
  final String? detail;

  Map<String, dynamic> toJson() => {'title': title, 'path': path, 'bytes': bytes, 'status': status, 'detail': detail};
  factory HistoryLine.fromJson(Map<String, dynamic> j) =>
      HistoryLine(j['title'], j['path'], j['bytes'], j['status'], j['detail']);
}

class HistoryEntry {
  HistoryEntry(this.id, this.date, this.source, this.lines);
  final String id;
  final DateTime date;
  final String source;
  final List<HistoryLine> lines;

  Iterable<HistoryLine> get moved => lines.where((l) => l.status == 'moved');
  int get movedBytes => moved.fold(0, (a, l) => a + l.bytes);
  int get problemCount => lines.length - moved.length;

  Map<String, dynamic> toJson() =>
      {'id': id, 'date': date.toIso8601String(), 'source': source, 'lines': lines.map((l) => l.toJson()).toList()};
  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(j['id'], DateTime.parse(j['date']), j['source'],
      (j['lines'] as List).map((l) => HistoryLine.fromJson(l as Map<String, dynamic>)).toList());
}

/// Local-only operation log. Nothing here is ever uploaded.
class HistoryModel extends ChangeNotifier {
  List<HistoryEntry> entries = [];
  File? _file;
  String? get filePath => _file?.path;

  Future<void> load() async {
    try {
      final dir = await getApplicationSupportDirectory();
      _file = File('${dir.path}/Orbit/history.json');
      if (await _file!.exists()) {
        final list = jsonDecode(await _file!.readAsString()) as List;
        entries = list.map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
        notifyListeners();
      }
    } catch (_) {}
  }

  int get totalMovedBytes => entries.fold(0, (a, e) => a + e.movedBytes);

  void record(String source, List<DevItemResult> results) {
    if (results.isEmpty) return;
    final lines = results.map((r) {
      final (status, detail) = r.outcome.when(
        completed: () => ('moved', null),
        skipped: (why) => ('skipped', why),
        failed: (why) => ('failed', why),
      );
      return HistoryLine(r.item.title, r.item.path, r.item.bytes, status, detail);
    }).toList();
    entries.insert(0, HistoryEntry(DateTime.now().microsecondsSinceEpoch.toString(), DateTime.now(), source, lines));
    if (entries.length > 200) entries.removeRange(200, entries.length);
    _save();
    notifyListeners();
  }

  void clear() {
    entries = [];
    _save();
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final f = _file;
      if (f == null) return;
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode(entries.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }
}

class ToastCenter extends ChangeNotifier {
  String? message;
  bool warn = false;
  int _gen = 0;

  void show(String m, {bool isWarning = false}) {
    message = m;
    warn = isWarning;
    final mine = ++_gen;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (_gen == mine) dismiss();
    });
  }

  void dismiss() {
    message = null;
    notifyListeners();
  }
}
