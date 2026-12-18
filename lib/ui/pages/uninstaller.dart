import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/context_menu.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/ui/app_icon.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/dialogs.dart';
import 'package:provider/provider.dart';

class UninstallerView extends StatefulWidget {
  const UninstallerView({super.key});
  @override
  State<UninstallerView> createState() => _UninstallerViewState();
}

class _UninstallerViewState extends State<UninstallerView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final a = context.read<AppsModel>();
      if (!a.loaded) a.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final apps = context.watch<AppsModel>();
    final dev = context.read<DevModel>();
    final t = Theme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'Uninstaller', subtitle: 'Remove an app together with its support files', icon: Icons.apps,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              SearchField(text: apps.searchText, hint: 'Search apps', width: 220, onChanged: apps.setSearch),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: apps.addRoot, child: const Text('Add Folder…')),
            ]),
          ),
          const SizedBox(height: 8),
          Text("Apple's own apps are never listed. Everything moves to the Trash, so you can restore it. Running apps are skipped.",
              style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: apps.loading && apps.apps.isEmpty
            ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 12), Text('Reading installed apps…')]))
            : apps.apps.isEmpty
                ? const EmptyState(icon: Icons.apps, title: 'No apps found', message: 'Orbit looks in /Applications and ~/Applications. Use “Add Folder…” to include another folder.')
                : ListView.builder(
                    itemCount: apps.visibleApps.length,
                    itemBuilder: (_, i) {
                      final a = apps.visibleApps[i];
                      return ListTile(
                        leading: AppIconView(a.path, size: 36),
                        title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${a.version != null ? 'v${a.version} · ' : ''}${a.isAppStore ? 'App Store' : 'Direct download'} · ${parentPath(a.path)}', maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(fmtBytes(a.bytes)),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: () async {
                              await apps.beginUninstall(a, dev.home);
                              if (context.mounted) _showPlan(context);
                            },
                            child: const Text('Uninstall…'),
                          ),
                        ]),
                      );
                    },
                  ),
      ),
    ]);
  }

  void _showPlan(BuildContext context) {
    final dev = context.read<DevModel>();
    showDialog(
      context: context,
      builder: (ctx) => Consumer<AppsModel>(builder: (ctx, apps, _) {
        final plan = apps.plan;
        if (plan == null) return const SizedBox();
        return AlertDialog(
          title: Text('Uninstall ${plan.app.name}'),
          content: SizedBox(
            width: 640, height: 400,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("These items will be moved to the Trash. Exact matches for the app's identifier are pre-selected because you chose to uninstall it. "
                  'Items matched by name only are not, so check them first.'),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(children: [
                  ListTile(dense: true, leading: AppIconView(plan.app.path, size: 28), title: Text('${plan.app.name}.app'), trailing: Text(fmtBytes(plan.app.bytes))),
                  for (final rel in plan.related)
                    CheckboxListTile(
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: plan.selection.contains(rel.item.path),
                      onChanged: (v) => apps.toggle(rel.item.path, v ?? false),
                      title: Text(rel.item.title),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        PathText(rel.item.path),
                        Text(rel.item.reason, style: const TextStyle(fontSize: 11)),
                      ]),
                      secondary: Text(fmtBytes(rel.item.bytes)),
                    ),
                ]),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: apps.isWorking ? null : () { apps.cancelPlan(); Navigator.pop(ctx); }, child: const Text('Cancel')),
            if (apps.isWorking) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: apps.isWorking
                  ? null
                  : () async {
                      await apps.executeUninstall(dev.home);
                      if (ctx.mounted && Navigator.canPop(ctx)) Navigator.pop(ctx);
                      final rep = apps.report;
                      if (context.mounted && rep != null) {
                        await showDialog(context: context, builder: (_) => DevReportDialog(report: rep, title: 'Results'));
                        apps.clearReport();
                      }
                    },
              child: Text('Move ${plan.chosen.length} Item(s) to Trash (${fmtBytes(plan.bytes)})'),
            ),
          ],
        );
      }),
    );
  }
}
