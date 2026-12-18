import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/ui/common.dart';
import 'package:provider/provider.dart';

class ProtectionView extends StatelessWidget {
  const ProtectionView({super.key});

  static const panes = [
    ('Privacy & Security', Icons.lock_outline, 'com.apple.preference.security?Privacy'),
    ('FileVault', Icons.key, 'com.apple.preference.security?FileVault'),
    ('Firewall', Icons.local_fire_department_outlined, 'com.apple.Network-Settings.extension?Firewall'),
    ('Login Items', Icons.how_to_reg_outlined, 'com.apple.LoginItems-Settings.extension'),
    ('Full Disk Access', Icons.admin_panel_settings_outlined, 'com.apple.preference.security?Privacy_AllFiles'),
  ];

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ProtectionModel>();
    final dev = context.read<DevModel>();
    final t = Theme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'Protection', subtitle: 'Review what starts on your Mac and jump to the right privacy settings', icon: Icons.shield,
            trailing: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: () => m.load(dev.home), icon: const Icon(Icons.refresh), label: const Text('Scan Startup Items')),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final p in panes)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OutlinedButton.icon(onPressed: () => sys.openUrl(url: 'x-apple.systempreferences:${p.$3}'), icon: Icon(p.$2, size: 18), label: Text(p.$1)),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Text("Orbit doesn't claim your Mac is “protected” and doesn't scan for malware. This page is read-only: it lists launch agents and daemons so you can spot ones whose program is missing.",
              style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: !m.loaded
            ? EmptyState(
                icon: Icons.shield, title: 'Review startup items', message: "Lists launch agents and daemons that run in the background, so you can see what's installed.",
                actions: [FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: () => m.load(dev.home), child: const Text('Scan Startup Items'))])
            : m.items.isEmpty
                ? const EmptyState(icon: Icons.verified_outlined, title: 'No startup items found')
                : ListView.builder(
                    itemCount: m.items.length,
                    itemBuilder: (_, i) {
                      final it = m.items[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(it.programExists ? Icons.settings : Icons.warning_amber_rounded, color: it.programExists ? t.colorScheme.onSurfaceVariant : Colors.orange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(it.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                              Text('${it.scope}${it.runsAtLoad ? ' · runs at load' : ''}', style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
                              PathText(it.program ?? 'No program listed'),
                              if (!it.programExists)
                                const Text("The program this item launches is missing. It's probably left over from an uninstalled app.", style: TextStyle(fontSize: 12, color: Colors.orange)),
                            ]),
                          ),
                          TextButton(onPressed: () => sys.revealInFinder(path: it.plistPath), child: const Text('Show in Finder')),
                        ]),
                      );
                    },
                  ),
      ),
    ]);
  }
}
