import 'package:desktop_drop/desktop_drop.dart' as dd;
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';

const kAccent = Color(0xFF4B94EE);

extension DevGroupInfo on DevGroup {
  String get label => switch (this) {
        DevGroup.agents => 'AI Apps, Agents & Editors',
        DevGroup.xcode => 'Xcode Junk',
        DevGroup.brew => 'Brew Cache',
        DevGroup.node => 'Node Cache',
        DevGroup.docker => 'Docker Cache',
        DevGroup.androidStudio => 'Android Studio',
        DevGroup.buildTools => 'Languages & Build Tools',
        DevGroup.projects => 'Project Build Artifacts',
        DevGroup.deep => 'Deep Cleanup: ~/.cache & Stale Installers',
        DevGroup.systemJunk => 'System Junk',
        DevGroup.userCache => 'User Cache',
        DevGroup.mailFiles => 'Mail Files',
        DevGroup.leftovers => 'Leftovers',
      };

  static const developerGroups = [
    DevGroup.agents, DevGroup.xcode, DevGroup.brew, DevGroup.node, DevGroup.docker, DevGroup.androidStudio, DevGroup.buildTools, DevGroup.projects, DevGroup.deep,
  ];
  bool get isDeveloper => developerGroups.contains(this);

  String get shortName => switch (this) {
        DevGroup.agents => 'AI Apps',
        DevGroup.projects => 'Project Artifacts',
        DevGroup.deep => 'Deep Cleanup',
        _ => label,
      };

  String get subtitle => switch (this) {
        DevGroup.systemJunk => 'Logs, crash reports and other diagnostic leftovers in your user account',
        DevGroup.userCache => 'Per-app cache folders in ~/Library/Caches',
        DevGroup.mailFiles => 'Attachments Mail saved when you opened them',
        DevGroup.leftovers => 'Support files from apps that are no longer installed',
        DevGroup.buildTools => 'Gradle, Maven, Python, Rust, Go and other language toolchain caches',
        DevGroup.agents => 'Caches, logs and state from Claude, Cursor, Antigravity, Windsurf, VS Code, JetBrains and more',
        DevGroup.xcode => 'DerivedData, device support, simulators and archives',
        DevGroup.brew => 'Homebrew downloads and logs',
        DevGroup.node => 'npm, Yarn, pnpm, Bun, Deno and Node tooling caches',
        DevGroup.docker => 'Docker Desktop logs and caches. Container data is shown but never removed by Orbit',
        DevGroup.androidStudio => 'Emulator devices, system images, NDKs, SDK downloads and IDE caches. Project build folders stay under Project Artifacts',
        DevGroup.projects => 'node_modules, build and target folders inside your projects',
        DevGroup.deep => "~/.cache tool folders and stale installers in Downloads: items Orbit can't fully verify",
      };

  IconData get icon => switch (this) {
        DevGroup.systemJunk => Icons.settings,
        DevGroup.userCache => Icons.storage,
        DevGroup.mailFiles => Icons.mail,
        DevGroup.leftovers => Icons.folder_off,
        DevGroup.buildTools => Icons.build,
        DevGroup.agents => Icons.memory,
        DevGroup.xcode => Icons.hardware,
        DevGroup.brew => Icons.local_cafe,
        DevGroup.node => Icons.eco,
        DevGroup.docker => Icons.inventory_2,
        DevGroup.androidStudio => Icons.android,
        DevGroup.projects => Icons.folder_special,
        DevGroup.deep => Icons.manage_search,
      };

  Color get tint => switch (this) {
        DevGroup.buildTools => Colors.orange,
        DevGroup.agents => Colors.cyan,
        DevGroup.xcode => Colors.blue,
        DevGroup.brew => Colors.greenAccent.shade400,
        DevGroup.node => Colors.red,
        DevGroup.docker => Colors.indigo,
        DevGroup.androidStudio => Colors.teal,
        DevGroup.projects => Colors.green,
        DevGroup.deep => Colors.brown,
        DevGroup.systemJunk => Colors.purple,
        DevGroup.userCache => Colors.blue,
        DevGroup.mailFiles => Colors.orange,
        DevGroup.leftovers => Colors.red,
      };
}

extension KindLabel on FileKind {
  String get label => switch (this) {
        FileKind.video => 'Video',
        FileKind.image => 'Images',
        FileKind.audio => 'Audio',
        FileKind.archive => 'Archives & Disk Images',
        FileKind.document => 'Documents',
        FileKind.other => 'Other',
      };
}

extension RiskLabel on DevRisk {
  String get label => this == DevRisk.regenerable ? 'Regenerable' : 'Review carefully';
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, this.color, {super.key, this.size = 36});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(size * 0.27)),
        child: Icon(icon, color: color, size: size * 0.52),
      );
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.subtitle, required this.icon, this.trailing});
  final String title, subtitle;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Row(children: [
      IconTile(icon, kAccent, size: 48),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          Text(subtitle, style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ]);
  }
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color});
  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: child,
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.title, required this.value, required this.caption, required this.icon, required this.tint});
  final String title, value, caption;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return CardBox(
      child: Row(children: [
        IconTile(icon, tint, size: 34),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            Text(value, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(caption, style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
    );
  }
}

class RiskBadge extends StatelessWidget {
  const RiskBadge(this.risk, {super.key});
  final DevRisk risk;

  @override
  Widget build(BuildContext context) {
    final c = risk == DevRisk.regenerable ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(risk == DevRisk.regenerable ? Icons.autorenew : Icons.warning_amber_rounded, size: 12, color: c),
        const SizedBox(width: 4),
        Text(risk.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c)),
      ]),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.actions = const []});
  final IconData icon;
  final String title;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: t.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(title, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!, style: TextStyle(color: t.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: actions),
            ],
          ]),
        ),
      ),
    );
  }
}

class Note extends StatelessWidget {
  const Note(this.text, {super.key, this.icon, this.color});
  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (icon != null) ...[Icon(icon, size: 16, color: c), const SizedBox(width: 6)],
      Expanded(child: Text(text, style: TextStyle(fontSize: 12.5, color: c))),
    ]);
  }
}

/// Live status shown while a scan runs: a counter and an indeterminate bar.
class ScanActivityBanner extends StatelessWidget {
  const ScanActivityBanner({super.key, required this.title, required this.detail, this.count});
  final String title, detail;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: kAccent.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.wifi_tethering, color: kAccent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (count != null) ...[const SizedBox(width: 8), Text('$count', style: TextStyle(color: t.colorScheme.onSurfaceVariant))],
            ]),
            const SizedBox(height: 4),
            const LinearProgressIndicator(color: kAccent),
            const SizedBox(height: 4),
            Text(detail, style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
    );
  }
}

/// Lets the user drop a folder onto a page to use it.
class FolderDrop extends StatefulWidget {
  const FolderDrop({super.key, required this.onDrop, required this.child});
  final void Function(String path) onDrop;
  final Widget child;

  @override
  State<FolderDrop> createState() => _FolderDropState();
}

class _FolderDropState extends State<FolderDrop> {
  bool targeted = false;

  @override
  Widget build(BuildContext context) => dd.DropTarget(
        acceptedKinds: const {dd.DropItemKind.directory},
        onEnter: (_) => setState(() => targeted = true),
        onLeave: () => setState(() => targeted = false),
        onDrop: (details) {
          setState(() => targeted = false);
          for (final item in details.items) {
            if (item is dd.DropDirectoryItem && item.localPath != null) {
              widget.onDrop(item.localPath!);
              break;
            }
          }
        },
        child: Stack(children: [
          widget.child,
          if (targeted)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kAccent.withValues(alpha: 0.08),
                    border: Border.all(color: kAccent, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(child: Text('Drop a folder to use it', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: kAccent))),
                ),
              ),
            ),
        ]),
      );
}

Future<bool> confirmDialog(BuildContext context, {required String title, required String message, required String action}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Text(message)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(c, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// A folder path with leading-ellipsis truncation like Finder's.
class PathText extends StatelessWidget {
  const PathText(this.path, {super.key, this.style});
  final String path;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(path,
      maxLines: 1, overflow: TextOverflow.ellipsis,
      style: style ?? TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant));
}

String sizeLabel(int bytes) => fmtBytes(bytes);
