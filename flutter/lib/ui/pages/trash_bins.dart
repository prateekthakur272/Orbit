import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:provider/provider.dart';

class TrashBinsView extends StatefulWidget {
  const TrashBinsView({super.key});
  @override
  State<TrashBinsView> createState() => _TrashBinsViewState();
}

class _TrashBinsViewState extends State<TrashBinsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DevModel>().refreshTrash());
  }

  @override
  Widget build(BuildContext context) {
    final dev = context.watch<DevModel>();
    final t = Theme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'Trash Bins', subtitle: "What's in your Trash, and a separate, confirmed way to empty it", icon: Icons.delete,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              OutlinedButton.icon(onPressed: dev.refreshTrash, icon: const Icon(Icons.refresh), label: const Text('Refresh')),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: dev.trashItemCount == 0 || dev.isCleaning
                    ? null
                    : () async {
                        if (await confirmDialog(context, title: 'Permanently empty the Trash?',
                            message: "This permanently deletes everything in your Trash, including items not moved by Orbit. It can't be undone.",
                            action: 'Empty Trash Permanently')) {
                          dev.emptyTrashNow();
                        }
                      },
                child: const Text('Empty Trash…'),
              ),
            ]),
          ),
          if (dev.trashReadable) ...[
            const SizedBox(height: 10),
            Row(children: [const Icon(Icons.delete_outline, size: 18), const SizedBox(width: 8), Text('${dev.trashItemCount} item(s), ${fmtBytes(dev.trashBytes)}')]),
          ],
          if (dev.emptyTrashSummary != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(dev.emptyTrashSummary!, style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant))),
          const SizedBox(height: 6),
          Text('Emptying the Trash permanently deletes everything in it. Orbit never does this as part of another cleanup.', style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: !dev.trashLoaded
            ? const Center(child: CircularProgressIndicator())
            : !dev.trashReadable
                ? const EmptyState(icon: Icons.lock_outline, title: "Trash can't be read", message: 'macOS protects the Trash. Grant Orbit Full Disk Access in System Settings, then refresh.')
                : dev.trashEntries.isEmpty
                    ? const EmptyState(icon: Icons.verified_outlined, title: 'Trash is empty')
                    : ListView.builder(
                        itemCount: dev.trashEntries.length,
                        itemBuilder: (_, i) {
                          final e = dev.trashEntries[i];
                          return ListTile(
                            dense: true,
                            leading: Icon(e.isDir ? Icons.folder_outlined : Icons.insert_drive_file_outlined),
                            title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: Text(fmtBytes(e.bytes)),
                          );
                        },
                      ),
      ),
    ]);
  }
}
