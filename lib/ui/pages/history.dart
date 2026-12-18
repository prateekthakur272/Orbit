import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:provider/provider.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final h = context.watch<HistoryModel>();
    final t = Theme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'History', subtitle: 'Every cleanup Orbit has performed, stored only on this Mac', icon: Icons.history,
            trailing: OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              onPressed: h.entries.isEmpty
                  ? null
                  : () async {
                      if (await confirmDialog(context, title: 'Clear the cleanup history?', message: "This only removes Orbit's log. It does not touch any files or the Trash.", action: 'Clear History')) {
                        h.clear();
                      }
                    },
              child: const Text('Clear History…'),
            ),
          ),
          if (h.entries.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(children: [const Icon(Icons.inbox, size: 18), const SizedBox(width: 8), Text('${h.entries.length} operation(s), ${fmtBytes(h.totalMovedBytes)} moved to the Trash in total')]),
            const SizedBox(height: 4),
            Text('Sizes are what was moved to the Trash. Space is freed only once the Trash is emptied.', style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
          ],
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: h.entries.isEmpty
            ? const EmptyState(icon: Icons.history, title: 'No cleanups yet', message: 'Completed, skipped and failed items will be listed here after your first cleanup.')
            : ListView(children: [
                for (final e in h.entries)
                  ExpansionTile(
                    title: Text(e.source, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(fmtDateTime(e.date)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (e.problemCount > 0) Text('${e.problemCount} not moved  ', style: const TextStyle(fontSize: 12, color: Colors.orange)),
                      Text(fmtBytes(e.movedBytes)),
                    ]),
                    children: [
                      for (final l in e.lines)
                        ListTile(
                          dense: true,
                          leading: Icon(
                            l.status == 'moved' ? Icons.check_circle : l.status == 'skipped' ? Icons.remove_circle_outline : Icons.warning_amber_rounded,
                            color: l.status == 'moved' ? Colors.green : l.status == 'skipped' ? t.colorScheme.onSurfaceVariant : Colors.orange, size: 20),
                          title: Text(l.title),
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [PathText(l.path), if (l.detail != null) Text(l.detail!, style: const TextStyle(fontSize: 12, color: Colors.orange))]),
                          trailing: Text(fmtBytes(l.bytes), style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
                        ),
                    ],
                  ),
              ]),
      ),
    ]);
  }
}
