import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/context_menu.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/dialogs.dart';
import 'package:provider/provider.dart';

class SimilarPhotosView extends StatelessWidget {
  const SimilarPhotosView({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<PhotosModel>();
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
                title: 'Similar Photos', subtitle: 'Visually similar images in a folder you choose', icon: Icons.photo_library,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  PickerButton<Strictness>(
                    icon: Icons.tune_rounded, prefix: 'Match:', value: m.strictness, enabled: !m.scanning,
                    options: [for (final s in Strictness.values) (s, s.label)],
                    onChanged: m.setStrictness,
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
              if (m.scanning) ...[const SizedBox(height: 10), ScanActivityBanner(title: 'Comparing photos', detail: m.scope ?? '', count: m.done)],
              if (r != null && !m.scanning) ...[
                const SizedBox(height: 10),
                r.status.when(
                  completed: () => Note('Examined ${r.photosExamined} photo(s); found ${r.groups.length} group(s).${r.truncated ? ' Only the first 2,500 photos were compared.' : ''} '
                      'Matches are suggestions: review each one. JPEG, PNG, GIF, BMP, TIFF and WebP are supported.', icon: Icons.check_circle_outline),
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

  Widget _body(BuildContext context, PhotosModel m, FileCleanupRunner runner, ToastCenter toast, ThemeData t) {
    final r = m.result;
    if (r != null && r.groups.isNotEmpty) {
      final blocked = m.fullySelectedGroups;
      return Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            for (final g in r.groups) ...[
              Text('${g.files.length} similar photos · ${fmtBytes(g.files.fold(0, (a, f) => a + f.allocated))}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (final f in g.files)
                  SizedBox(
                    width: 130,
                    child: InkWell(
                      onTap: () => runner.toggle(f.path, !runner.selection.contains(f.path)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 130, height: 130,
                              child: Image.file(File(f.path), fit: BoxFit.cover, cacheWidth: 260, errorBuilder: (_, _, _) => Container(color: t.colorScheme.surfaceContainerHighest, child: const Icon(Icons.broken_image))),
                            ),
                          ),
                          Positioned(top: 2, left: 2, child: Checkbox(value: runner.selection.contains(f.path), onChanged: (v) => runner.toggle(f.path, v ?? false))),
                        ]),
                        const SizedBox(height: 4),
                        Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                        Text('${fmtBytes(f.allocated)} · ${fmtDate(fromSecs(f.modified))}', style: TextStyle(fontSize: 11, color: t.colorScheme.onSurfaceVariant)),
                      ]),
                    ),
                  ),
              ]),
              const Divider(height: 28),
            ],
          ]),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: blocked > 0
                  ? Note('$blocked group(s) have every photo selected. Deselect at least one in each to continue.', icon: Icons.warning_amber_rounded, color: Colors.orange)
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
      return const EmptyState(icon: Icons.verified_outlined, title: 'No similar photos found', message: 'Try the "Loose" setting, or choose a folder with more photos.');
    }
    if (!m.scanning) {
      return EmptyState(
        icon: Icons.photo_library,
        title: 'Find similar photos',
        message: 'Orbit compares how photos look, on this Mac. Matches are suggestions only. Nothing is selected for you, and one photo in each group always stays.',
        actions: [FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: m.choose, child: const Text('Choose a Folder…'))],
      );
    }
    return const SizedBox();
  }
}
