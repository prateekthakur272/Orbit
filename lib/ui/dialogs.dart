import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:provider/provider.dart';

/// Review sheet for plain files (large files, duplicates, similar photos).
/// [files] is re-read on every rebuild through [filesOf], so removing a row updates the list.
Future<void> showFileReview(BuildContext context, {
  required List<ScannedFile> Function() filesOf,
  required void Function(String path) remove,
  required Future<void> Function() confirm,
  required bool Function() busy,
  required Listenable listenable,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => ListenableBuilder(
      listenable: listenable,
      builder: (ctx, _) {
        final files = filesOf();
        final bytes = files.fold(0, (a, f) => a + f.allocated);
        if (files.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) { if (Navigator.canPop(ctx)) Navigator.pop(ctx); });
        }
        return AlertDialog(
          title: const Text('Review Cleanup'),
          content: SizedBox(
            width: 620,
            height: 380,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${files.length} file(s) · about ${fmtBytes(bytes)} will be moved to the Trash. Nothing is permanently deleted. '
                  'Files that moved or changed since the scan are skipped.'),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(children: [
                  for (final f in files)
                    ListTile(
                      dense: true,
                      title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: PathText(f.path),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(fmtBytes(f.allocated)),
                        IconButton(icon: const Icon(Icons.remove_circle_outline), tooltip: 'Remove from selection', onPressed: () => remove(f.path)),
                      ]),
                    ),
                ]),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            if (busy()) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: files.isEmpty || busy() ? null : () async { await confirm(); if (ctx.mounted && Navigator.canPop(ctx)) Navigator.pop(ctx); },
              child: Text('Move ${files.length} to Trash'),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> showFileReport(BuildContext context, List<FileResult> report) {
  final moved = report.where((r) => isCompleted(r.outcome)).toList();
  final problems = report.where((r) => !isCompleted(r.outcome)).toList();
  final skipped = problems.where((r) => r.outcome is Outcome_Skipped).length;
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Cleanup Results'),
      content: SizedBox(
        width: 520,
        height: 300,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Note('${moved.length} moved to Trash (about ${fmtBytes(moved.fold(0, (a, r) => a + r.file.allocated))}, an estimate; space is freed when you empty the Trash)', icon: Icons.check_circle_outline),
          const SizedBox(height: 6),
          Note('$skipped skipped, ${problems.length - skipped} failed', icon: Icons.subdirectory_arrow_right),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(children: [
              for (final r in problems)
                ListTile(dense: true, title: Text(r.file.name), subtitle: Text(describeOutcome(r.outcome))),
            ]),
          ),
        ]),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
    ),
  );
}

Future<void> showDevReview(BuildContext context) {
  return showDialog(
    context: context,
    builder: (ctx) => Consumer<DevModel>(builder: (ctx, dev, _) {
      final items = dev.selectedItems;
      if (items.isEmpty && !dev.isCleaning) {
        WidgetsBinding.instance.addPostFrameCallback((_) { if (Navigator.canPop(ctx)) Navigator.pop(ctx); });
      }
      final p = dev.cleanProgress;
      return AlertDialog(
        title: const Text('Review Cleanup'),
        content: SizedBox(
          width: 640,
          height: 400,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${items.length} folder(s), about ${fmtBytes(dev.selectedBytes)}, will be moved to the Trash. Nothing is permanently deleted, '
                'and you can put items back. Space is freed after you empty the Trash.'),
            if (items.any((i) => i.risk == DevRisk.caution)) ...[
              const SizedBox(height: 8),
              const Note('Includes items marked “Review carefully” that may hold data that can\'t be recreated.', icon: Icons.warning_amber_rounded, color: Colors.orange),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: ListView(children: [
                for (final i in items)
                  ListTile(
                    dense: true,
                    title: Row(children: [Flexible(child: Text(i.title, overflow: TextOverflow.ellipsis)), const SizedBox(width: 8), RiskBadge(i.risk)]),
                    subtitle: PathText(i.path),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(fmtBytes(i.bytes)),
                      IconButton(icon: const Icon(Icons.remove_circle_outline), tooltip: 'Remove from selection', onPressed: () => dev.setSelected(i, false)),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: dev.isCleaning ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
          if (p != null) ...[
            SizedBox(width: 120, child: LinearProgressIndicator(value: p.done / (p.total == 0 ? 1 : p.total))),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text('${p.done} of ${p.total}${p.current.isEmpty ? '' : ': ${p.current}'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            ),
            TextButton(onPressed: dev.cancelCleanup, child: const Text('Stop')),
          ],
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: items.isEmpty || dev.isCleaning
                ? null
                : () async {
                    await dev.executeCleanup();
                    if (ctx.mounted && Navigator.canPop(ctx)) Navigator.pop(ctx);
                    if (context.mounted && dev.report != null) showDevReport(context);
                  },
            child: Text('Move ${items.length} to Trash'),
          ),
        ],
      );
    }),
  );
}

Future<void> showDevReport(BuildContext context) {
  final dev = context.read<DevModel>();
  final report = dev.report;
  if (report == null) return Future.value();
  return showDialog(
    context: context,
    builder: (ctx) => DevReportDialog(
      report: report,
      title: 'Cleanup Results',
      onPutBack: report.any((r) => isCompleted(r.outcome) && r.trashedPath != null) ? () => dev.putBackAll(report) : null,
    ),
  );
}

class DevReportDialog extends StatelessWidget {
  const DevReportDialog({super.key, required this.report, required this.title, this.onPutBack});
  final List<DevItemResult> report;
  final String title;
  final Future<void> Function()? onPutBack;

  @override
  Widget build(BuildContext context) {
    final moved = report.where((r) => isCompleted(r.outcome)).toList();
    final notDone = report.where((r) => !isCompleted(r.outcome)).toList();
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 520,
        height: 300,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Note('${moved.length} moved to Trash (about ${fmtBytes(moved.fold(0, (a, r) => a + r.item.bytes))}; space is freed when you empty the Trash)', icon: Icons.check_circle_outline),
          const SizedBox(height: 6),
          Note('${notDone.length} skipped or failed', icon: Icons.subdirectory_arrow_right),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(children: [
              for (final r in notDone) ListTile(dense: true, title: Text(r.item.title), subtitle: Text(describeOutcome(r.outcome))),
            ]),
          ),
        ]),
      ),
      actions: [
        if (onPutBack != null)
          TextButton.icon(
            icon: const Icon(Icons.undo),
            label: const Text('Put Back All'),
            onPressed: () { onPutBack!(); Navigator.pop(context); },
          ),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ],
    );
  }
}
