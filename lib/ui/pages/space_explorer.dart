import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/context_menu.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/ui/common.dart';
import 'package:provider/provider.dart';

class SpaceExplorerView extends StatelessWidget {
  const SpaceExplorerView({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ExplorerModel>();
    final t = Theme.of(context);
    final maxBytes = (m.entries.isEmpty ? 1 : m.entries.first.bytes).clamp(1, 1 << 62);
    return FolderDrop(
      onDrop: m.use,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PageHeader(
              title: 'Space Explorer', subtitle: 'See which folders and files use the most space', icon: Icons.pie_chart,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                OutlinedButton(onPressed: () => m.choose(), child: const Text('Choose Folder…')),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: () => m.use(sys.realHome()), child: const Text('Home Folder')),
              ]),
            ),
            if (m.current != null) ...[
              const SizedBox(height: 10),
              Row(children: [
                OutlinedButton.icon(onPressed: m.canGoUp ? m.up : null, icon: const Icon(Icons.keyboard_arrow_up), label: const Text('Up')),
                const SizedBox(width: 12),
                Expanded(child: PathText(m.current!, style: TextStyle(color: t.colorScheme.onSurfaceVariant))),
                if (m.loading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              ]),
            ],
            const SizedBox(height: 8),
            Text('Read-only: nothing here is changed. Sizes are on-disk estimates for items Orbit can read.', style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: m.current == null
              ? EmptyState(icon: Icons.pie_chart, title: 'Explore a folder', message: "Choose a folder to see a size breakdown of what's inside.",
                  actions: [FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: () => m.choose(), child: const Text('Choose a Folder…'))])
              : m.unreadable
                  ? const EmptyState(icon: Icons.lock_outline, title: "Can't read this folder", message: "macOS didn't allow access. Choose a different folder.")
                  : m.entries.isEmpty && !m.loading
                      ? const EmptyState(icon: Icons.folder_open, title: 'Empty folder')
                      : ListView.builder(
                          itemCount: m.entries.length,
                          itemBuilder: (_, i) {
                            final e = m.entries[i];
                            return GestureDetector(
                              onSecondaryTapDown: (d) => ContextMenu.show(context, d.globalPosition, [
                                ContextMenuItem(label: 'Show in Finder', icon: Icons.folder_open_rounded, action: () => sys.revealInFinder(path: e.path)),
                                if (e.isDir) ContextMenuItem(label: 'Open folder', icon: Icons.open_in_new_rounded, action: () => m.open(e.path)),
                              ]),
                              child: InkWell(
                                onTap: e.isDir ? () => m.open(e.path) : null,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  child: Row(children: [
                                    Icon(e.isDir ? Icons.folder : Icons.insert_drive_file, color: e.isDir ? kAccent : t.colorScheme.onSurfaceVariant),
                                    const SizedBox(width: 12),
                                    SizedBox(width: 200, child: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    Expanded(
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween(end: e.bytes / maxBytes),
                                        duration: const Duration(milliseconds: 350),
                                        builder: (_, v, __) => ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: v, minHeight: 6, color: kAccent)),
                                      ),
                                    ),
                                    SizedBox(width: 90, child: Text(fmtBytes(e.bytes), textAlign: TextAlign.right)),
                                    SizedBox(width: 24, child: e.isDir ? const Icon(Icons.chevron_right, size: 18) : null),
                                  ]),
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ]),
    );
  }
}
