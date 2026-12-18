import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/ui/app_icon.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:provider/provider.dart';

class AppUpdatesView extends StatefulWidget {
  const AppUpdatesView({super.key});
  @override
  State<AppUpdatesView> createState() => _AppUpdatesViewState();
}

class _AppUpdatesViewState extends State<AppUpdatesView> {
  int filter = 0;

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
    final t = Theme.of(context);
    final list = apps.apps.where((a) => filter == 0 || (filter == 1 ? a.isAppStore : !a.isAppStore)).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'App Updates', subtitle: 'Installed apps, their versions and where they came from', icon: Icons.sync,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              SegmentedButton<int>(
                segments: const [ButtonSegment(value: 0, label: Text('All')), ButtonSegment(value: 1, label: Text('App Store')), ButtonSegment(value: 2, label: Text('Direct'))],
                selected: {filter},
                onSelectionChanged: (s) => setState(() => filter = s.first),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: () => sys.openUrl(url: 'macappstore://showUpdatesPage'), child: const Text('Open App Store Updates')),
            ]),
          ),
          const SizedBox(height: 8),
          const Note("Orbit works offline and doesn't check for new versions itself. App Store apps update from the App Store; for direct downloads, use each app's own “Check for Updates”.", icon: Icons.cloud_off),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: list.isEmpty
            ? EmptyState(icon: Icons.apps, title: 'No apps to show', message: apps.loading ? 'Reading installed apps…' : 'No installed apps were found.')
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final a = list[i];
                  return ListTile(
                    leading: AppIconView(a.path, size: 30),
                    title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(a.bundleId ?? ''),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(a.version != null ? 'v${a.version}' : 'Unknown version', style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
                      const SizedBox(width: 16),
                      SizedBox(width: 100, child: Row(children: [Icon(a.isAppStore ? Icons.shopping_bag_outlined : Icons.download, size: 14), const SizedBox(width: 4), Text(a.isAppStore ? 'App Store' : 'Direct', style: const TextStyle(fontSize: 12))])),
                      TextButton(onPressed: () => sys.revealInFinder(path: a.path), child: const Text('Show in Finder')),
                    ]),
                  );
                },
              ),
      ),
    ]);
  }
}
