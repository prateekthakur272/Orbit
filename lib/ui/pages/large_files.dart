import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/context_menu.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/large_files.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/dialogs.dart';
import 'package:provider/provider.dart';

class LargeFilesPage extends StatelessWidget {
  const LargeFilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<AppModel>();
    final t = Theme.of(context);
    final result = m.result;
    return FolderDrop(
      onDrop: m.use,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PageHeader(
              title: 'Large & Old Files',
              subtitle: 'Big or stale files in a folder you choose, or your whole Mac',
              icon: Icons.insert_drive_file,
              trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  OutlinedButton(onPressed: m.scanning ? null : m.scanEntireMac, child: const Text('Scan Entire Mac')),
                  const SizedBox(width: 8),
                  OutlinedButton(onPressed: m.scanning ? null : m.chooseFolder, child: const Text('Choose Folder…')),
                  const SizedBox(width: 8),
                  if (m.scanning)
                    OutlinedButton(onPressed: m.cancelScan, child: const Text('Cancel Scan'))
                  else
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: kAccent),
                      onPressed: m.scope == null ? null : m.startScan,
                      icon: const Icon(Icons.refresh),
                      label: Text(result == null ? 'Scan' : 'Scan Again'),
                    ),
                ]),
                const SizedBox(height: 4),
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 320), child: PathText(m.scope ?? 'No folder selected')),
              ]),
            ),
            if (m.scanning) ...[
              const SizedBox(height: 10),
              StreamBuilder<int>(
                stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
                builder: (_, _) => ScanActivityBanner(
                  title: 'Scanning · ${DateTime.now().difference(m.scanStartedAt).inSeconds}s · files examined',
                  detail: m.currentFolder.isEmpty ? (m.scope ?? '') : m.currentFolder, count: m.filesExamined),
              ),
            ],
            if (result != null && !m.scanning) ...[
              const SizedBox(height: 10),
              result.status.when(
                completed: () => Note('Scan finished ${fmtDateTime(fromSecs(result.finishedAt))}: ${result.filesExamined} files, ${fmtBytes(result.bytesExamined)} on disk (accessible items only).', icon: Icons.check_circle_outline),
                cancelled: () => Note('Scan cancelled ${fmtDateTime(fromSecs(result.finishedAt))}. Results are partial.', icon: Icons.warning_amber_rounded, color: Colors.orange),
                failed: (msg) => Note('Scan failed: $msg', icon: Icons.error_outline, color: Colors.red),
              ),
            ],
            if (m.isWholeMac && !m.hasFullDiskAccess) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  const Icon(Icons.lock_outline, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Without Full Disk Access, protected folders (Mail, Photos, Safari and others) are skipped and the scan will be incomplete.')),
                  OutlinedButton(onPressed: m.openFullDiskAccessSettings, child: const Text('Open Settings')),
                ]),
              ),
            ],
          ]),
        ),
        const Divider(height: 1),
        Expanded(child: _results(context, m, result, t)),
      ]),
    );
  }

  Widget _results(BuildContext context, AppModel m, LargeResult? result, ThemeData t) {
    final failed = result?.status.when(completed: () => null, cancelled: () => null, failed: (s) => s);
    if (failed != null) {
      return EmptyState(icon: Icons.lock_outline, title: "Couldn't scan this folder", message: failed,
          actions: [OutlinedButton(onPressed: m.chooseFolder, child: const Text('Choose Another Folder…')), FilledButton(onPressed: m.startScan, child: const Text('Try Again'))]);
    }
    if (result != null) return _LargeFilesList(result: result);
    if (m.scanning) return const SizedBox();
    return EmptyState(
      icon: Icons.insert_drive_file,
      title: 'See what is taking up space',
      message: 'Scan first, then review the exact files before removing anything.',
      actions: [
        m.scope == null
            ? FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: m.chooseFolder, child: const Text('Choose a Folder…'))
            : FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: m.startScan, child: const Text('Scan this folder')),
      ],
    );
  }
}

class _LargeFilesList extends StatelessWidget {
  const _LargeFilesList({required this.result});
  final LargeResult result;

  static const thresholds = [('10 MB', 10000000), ('50 MB', 50000000), ('100 MB', 100000000), ('500 MB', 500000000), ('1 GB', 1000000000)];

  @override
  Widget build(BuildContext context) {
    final m = context.watch<AppModel>();
    final toast = context.read<ToastCenter>();
    final rows = m.visibleFiles;
    final hiddenSelected = m.selection.length - rows.where((f) => m.selection.contains(f.path)).length;
    final partial = result.status.when(completed: () => false, cancelled: () => true, failed: (_) => true);

    Widget sortHeader(String label, String key, {double? width}) {
      final active = m.sortKey == key;
      final cell = InkWell(
        onTap: () => m.setSort(key),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
          if (active) Icon(m.sortAsc ? Icons.arrow_drop_up : Icons.arrow_drop_down, size: 18),
        ]),
      );
      return width == null ? Expanded(child: cell) : SizedBox(width: width, child: cell);
    }

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          SearchField(text: m.searchText, hint: 'Search by name', width: 230, onChanged: (v) { m.searchText = v; m.changed(); }),
          const SizedBox(width: 8),
          PickerButton<FileKind?>(
            icon: Icons.category_rounded, value: m.kindFilter,
            options: [(null, 'All types'), for (final k in FileKind.values) (k, k.label)],
            onChanged: (v) { m.kindFilter = v; m.changed(); },
          ),
          const SizedBox(width: 8),
          PickerButton<int>(
            icon: Icons.schedule_rounded, value: m.minimumAgeDays,
            options: const [(0, 'Any age'), (90, '90+ days'), (365, '1+ year')],
            onChanged: (v) { m.minimumAgeDays = v; m.changed(); },
          ),
          const SizedBox(width: 8),
          PickerButton<int>(
            icon: Icons.straighten_rounded, prefix: 'At least', value: m.thresholdBytes,
            options: [for (final th in thresholds) (th.$2, th.$1)],
            onChanged: (v) { m.thresholdBytes = v; m.changed(); },
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          const SizedBox(width: 48),
          sortHeader('Name', 'name'),
          const SizedBox(width: 130, child: Text('Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5))),
          sortHeader('Size on Disk', 'size', width: 110),
          sortHeader('Modified', 'modified', width: 110),
        ]),
      ),
      const Divider(height: 8),
      Expanded(
        child: rows.isEmpty
            ? EmptyState(
                icon: Icons.help_outline,
                title: partial ? 'No large files found so far' : 'No matching files',
                message: partial ? 'The scan was cancelled, so results are partial.' : 'Try lowering the size threshold or clearing the filters. ${result.filesExamined} files were examined.')
            : ListView.builder(
                itemCount: rows.length,
                itemBuilder: (_, i) {
                  final f = rows[i];
                  return GestureDetector(
                    onSecondaryTapDown: (d) => ContextMenu.show(context, d.globalPosition, [
                      ContextMenuItem(label: 'Show in Finder', icon: Icons.folder_open_rounded, action: () => sys.revealInFinder(path: f.path)),
                      ContextMenuItem(label: 'Copy path', icon: Icons.content_copy_rounded, action: () => Clipboard.setData(ClipboardData(text: f.path))),
                    ]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      child: Row(children: [
                        SizedBox(width: 48, child: Checkbox(value: m.selection.contains(f.path), onChanged: (v) => m.setSelected(f.path, v ?? false))),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            PathText(parentPath(f.path)),
                          ]),
                        ),
                        SizedBox(width: 130, child: Text(f.kind.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        SizedBox(width: 110, child: Text(fmtBytes(f.allocated))),
                        SizedBox(width: 110, child: Text(fmtDate(fromSecs(f.modified)))),
                      ]),
                    ),
                  );
                },
              ),
      ),
      const Divider(height: 1),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${rows.length} shown${result.truncated ? ' · only the largest ${result.files.length} are kept' : ''}', style: const TextStyle(fontSize: 12)),
            if (result.skippedCount > 0) Text("${result.skippedCount} item(s) couldn't be read and were skipped", style: const TextStyle(fontSize: 12, color: Colors.orange)),
            if (hiddenSelected > 0) Text('$hiddenSelected selected item(s) are hidden by filters', style: const TextStyle(fontSize: 12)),
          ]),
          const Spacer(),
          Text('${m.selection.length} selected · ${fmtBytes(m.selectedBytes)}'),
          const SizedBox(width: 12),
          TextButton(onPressed: m.selection.isEmpty ? null : () { m.selection.clear(); m.changed(); }, child: const Text('Deselect All')),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kAccent),
            onPressed: m.selection.isEmpty
                ? null
                : () => showFileReview(
                      context,
                      filesOf: () => m.selectedFiles,
                      remove: (p) => m.setSelected(p, false),
                      confirm: () async {
                        final out = await m.executeCleanup(toast);
                        if (out != null && context.mounted) showFileReport(context, out);
                      },
                      busy: () => m.isCleaning,
                      listenable: m,
                    ),
            child: const Text('Review…'),
          ),
        ]),
      ),
    ]);
  }
}
