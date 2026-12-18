import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/context_menu.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/dialogs.dart';
import 'package:provider/provider.dart';

class DuplicatesView extends StatelessWidget {
  const DuplicatesView({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<DuplicatesModel>();
    final runner = m.runner;
    final toast = context.read<ToastCenter>();
    final t = Theme.of(context);
    final r = m.result;
    return ListenableBuilder(
      listenable: runner,
      builder: (context, _) => FolderDrop(
        onDrop: m.use,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageHeader(
                title: 'Duplicate Finder', subtitle: 'Files with identical contents in a folder you choose', icon: Icons.file_copy,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  PickerButton<int>(
                    icon: Icons.straighten_rounded, prefix: 'Minimum', value: m.minimumMB, enabled: !m.scanning,
                    options: const [(1, '1 MB+'), (10, '10 MB+'), (100, '100 MB+')],
                    onChanged: m.setMinimum,
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(onPressed: m.scanning ? null : m.choose, child: const Text('Choose Folder…')),
                  const SizedBox(width: 8),
                  if (m.scanning)
                    OutlinedButton(onPressed: m.cancel, child: const Text('Cancel'))
                  else
                    FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: m.scope == null ? null : m.scan, icon: const Icon(Icons.refresh), label: const Text('Scan')),
                ]),
              ),
              if (m.scanning) ...[const SizedBox(height: 10), ScanActivityBanner(title: m.stage, detail: m.scope ?? '', count: m.done)],
              if (r != null && !m.scanning) ...[
                const SizedBox(height: 10),
                r.status.when(
                  completed: () => Note('Found ${r.groups.length} group(s). Copies are confirmed identical by content hash.', icon: Icons.check_circle_outline),
                  cancelled: () => const Note('Scan cancelled. Results are partial.', icon: Icons.warning_amber_rounded, color: Colors.orange),
                  failed: (msg) => Note(msg, icon: Icons.error_outline, color: Colors.red),
                ),
              ],
            ]),
          ),
          const Divider(height: 1),
          Expanded(child: _body(context, m, runner, toast, t)),
        ]),
      ),
    );
  }

  Widget _body(BuildContext context, DuplicatesModel m, FileCleanupRunner runner, ToastCenter toast, ThemeData t) {
    final r = m.result;
    if (r != null && r.groups.isNotEmpty) {
      final blocked = m.fullySelectedGroups.length;
      return Column(children: [
        Expanded(
          child: ListView(children: [
            for (final g in r.groups) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(children: [
                  Expanded(child: Text('${g.files.length} copies · ${fmtBytes(g.fileSize)} each · ${fmtBytes(g.fileSize * (g.files.length - 1))} reclaimable', style: const TextStyle(fontWeight: FontWeight.w600))),
                  TextButton(onPressed: () => m.keepOldest(g), child: const Text('Keep oldest, select the rest', style: TextStyle(fontSize: 12))),
                ]),
              ),
              for (final f in g.files)
                CheckboxListTile(
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: runner.selection.contains(f.path),
                  onChanged: (v) => runner.toggle(f.path, v ?? false),
                  title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: PathText(parentPath(f.path)),
                  secondary: Text(fmtDate(fromSecs(f.modified)), style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
                ),
              const Divider(height: 1),
            ],
          ]),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: blocked > 0
                  ? Note('$blocked group(s) have every copy selected. Deselect at least one copy in each to continue.', icon: Icons.warning_amber_rounded, color: Colors.orange)
                  : PathText(m.scope ?? ''),
            ),
            Text('${runner.selection.length} selected · ${fmtBytes(m.selectedBytes)}'),
            const SizedBox(width: 12),
            TextButton(onPressed: runner.selection.isEmpty ? null : runner.clear, child: const Text('Deselect All')),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kAccent),
              onPressed: runner.selection.isEmpty || blocked > 0
                  ? null
                  : () => showFileReview(
                        context,
                        filesOf: () => m.selectedFiles,
                        remove: (p) => runner.toggle(p, false),
                        confirm: () async {
                          await runner.run(m.selectedFiles, m.scope ?? '/', toast, m.removeGone);
                          if (context.mounted && runner.report != null) showFileReport(context, runner.report!);
                        },
                        busy: () => runner.isCleaning,
                        listenable: runner,
                      ),
              child: const Text('Review…'),
            ),
          ]),
        ),
      ]);
    }
    if (r != null && !m.scanning) {
      return EmptyState(icon: Icons.verified_outlined, title: 'No duplicates found', message: 'No identical files of at least ${m.minimumMB} MB were found in this folder.');
    }
    if (!m.scanning) {
      return EmptyState(
        icon: Icons.file_copy,
        title: 'Find duplicate files',
        message: 'Orbit compares file contents, never just names or dates. Nothing is selected for you, and one copy in each group always stays.',
        actions: [FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: m.choose, child: const Text('Choose a Folder…'))],
      );
    }
    return const SizedBox();
  }
}
