import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/context_menu.dart';
import 'package:orbit_flutter/ui/theme.dart';
import 'package:orbit_flutter/ui/widgets.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/dialogs.dart';
import 'package:provider/provider.dart';

class DeveloperCleanupView extends StatefulWidget {
  /// `null` shows every developer category.
  const DeveloperCleanupView({super.key, this.group});
  final DevGroup? group;

  @override
  State<DeveloperCleanupView> createState() => _DeveloperCleanupViewState();
}

class _DeveloperCleanupViewState extends State<DeveloperCleanupView> {
  final collapsed = <DevGroup>{};

  DevGroup? get group => widget.group;
  bool matches(DevItem i) => group == null ? i.group.isDeveloper : i.group == group;
  Set<DevGroup> get scanGroups => group == null ? DevGroupInfo.developerGroups.toSet() : {group!};

  @override
  Widget build(BuildContext context) {
    final dev = context.watch<DevModel>();
    final t = Theme.of(context);
    final top = <Widget>[
      Padding(padding: const EdgeInsets.all(20), child: _header(context, dev)),
      const Divider(height: 1),
      if (dev.result != null) ...[_summary(context, dev), _toolbar(context, dev), _trashBar(context, dev), const Divider(height: 1)],
    ];
    final footer = dev.result != null ? <Widget>[const Divider(height: 1), _footer(context, dev, t)] : <Widget>[];
    return LayoutBuilder(builder: (context, c) {
      // Short windows (e.g. half the screen): scroll the whole page instead of squeezing the list to nothing.
      if (c.maxHeight < 640) {
        return Column(children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [...top, SizedBox(height: 360, child: _content(context, dev))]),
            ),
          ),
          ...footer,
        ]);
      }
      return Column(children: [...top, Expanded(child: _content(context, dev)), ...footer]);
    });
  }

  Widget _header(BuildContext context, DevModel dev) {
    final result = dev.result;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(
        title: group?.shortName ?? 'Developer Cleanup Overview',
        subtitle: group?.subtitle ?? 'Caches and build artifacts from dev tools and coding agents',
        icon: group?.icon ?? Icons.hardware,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (group == null || group == DevGroup.deep) ...[
            Tooltip(
              message: 'Also scans ~/.cache, stale installers in Downloads, and Python/.NET build junk. Slower.',
              child: Row(children: [
                T('Deep cleanup', size: 12.5, weight: FontWeight.w500, color: context.pal.text),
                const SizedBox(width: 8),
                AppSwitch(value: dev.deepScan, onChanged: dev.scanning ? null : (v) { dev.deepScan = v; dev.changed(); }),
              ]),
            ),
            const SizedBox(width: 8),
          ],
          if (dev.scanning)
            OutlinedButton(onPressed: dev.cancel, child: const Text('Cancel Scan'))
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kAccent),
              onPressed: () => dev.scan(scanGroups),
              icon: const Icon(Icons.refresh),
              label: Text(result == null ? 'Scan' : 'Scan Again'),
            ),
        ]),
      ),
      if (dev.scanning) ...[
        const SizedBox(height: 10),
        StreamBuilder<int>(
          stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
          builder: (_, _) => ScanActivityBanner(
            title: 'Scanning · ${DateTime.now().difference(dev.startedAt).inSeconds}s · found', detail: dev.current, count: dev.itemsFound),
        ),
      ],
      if (result != null && !dev.scanning) ...[
        const SizedBox(height: 10),
        result.status.when(
          completed: () => Note('Scanned ${fmtAgo(fromSecs(result.finishedAt))}. Sizes are on-disk estimates and nothing has been changed.'
              '${result.skippedCount > 0 ? ' ${result.skippedCount} item(s) couldn\'t be read.' : ''}', icon: Icons.check_circle_outline),
          cancelled: () => const Note('Scan cancelled. Results are partial.', icon: Icons.warning_amber_rounded, color: Colors.orange),
          failed: (m) => Note(m, icon: Icons.error_outline, color: Colors.red),
        ),
      ],
    ]);
  }

  Widget _summary(BuildContext context, DevModel dev) {
    final nav = context.read<Nav>();
    final scoped = dev.items.where(matches).toList();
    int sum(Iterable<DevItem> l) => l.fold(0, (a, i) => a + i.bytes);
    final safe = sum(scoped.where((i) => i.risk == DevRisk.regenerable && i.selectable));
    final review = sum(scoped.where((i) => i.risk == DevRisk.caution && i.selectable));
    final reportOnly = sum(scoped.where((i) => !i.selectable));
    final rows = DevGroupInfo.developerGroups.map((g) => (g, dev.bytesIn(g))).where((r) => r.$2 > 0).toList();
    final largest = rows.isEmpty ? 1 : rows.map((r) => r.$2).reduce((a, b) => a > b ? a : b);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(children: [
        Row(children: [
          Expanded(child: StatTile(title: 'Found', value: fmtBytes(sum(scoped)), caption: reportOnly > 0 ? '${scoped.length} items · ${fmtBytes(reportOnly)} report-only' : '${scoped.length} items', icon: Icons.folder_open, tint: kAccent)),
          const SizedBox(width: 12),
          Expanded(child: StatTile(title: 'Safe to regenerate', value: fmtBytes(safe), caption: 'Rebuilt by the tool', icon: Icons.autorenew, tint: Colors.green)),
          const SizedBox(width: 12),
          Expanded(child: StatTile(title: 'Review carefully', value: fmtBytes(review), caption: 'May hold data you can\'t recreate', icon: Icons.warning_amber_rounded, tint: Colors.orange)),
        ]),
        if (group == null && !dev.scanning && rows.isNotEmpty) ...[
          const SizedBox(height: 12),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('By category', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('Click a row to open it', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.outline)),
              ]),
              const SizedBox(height: 6),
              for (final r in rows)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => nav.go(Section.group, group: r.$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    child: Row(children: [
                      SizedBox(width: 190, child: Row(children: [Icon(r.$1.icon, size: 16, color: r.$1.tint), const SizedBox(width: 8), Expanded(child: Text(r.$1.shortName, overflow: TextOverflow.ellipsis))])),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(value: r.$2 / largest, minHeight: 10, color: r.$1.tint, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest),
                        ),
                      ),
                      SizedBox(width: 80, child: Text(fmtBytes(r.$2), textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w500))),
                      const Icon(Icons.chevron_right, size: 16),
                    ]),
                  ),
                ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _toolbar(BuildContext context, DevModel dev) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SearchField(text: dev.searchText, hint: 'Search tool, name or path', width: 280, onChanged: (v) { dev.searchText = v; dev.changed(); }),
        PickerButton<int>(
          icon: Icons.schedule_rounded, value: dev.minimumAgeDays,
          options: const [(0, 'Any age'), (30, 'Untouched 30+ days'), (90, 'Untouched 90+ days'), (180, 'Untouched 180+ days')],
          onChanged: (v) { dev.minimumAgeDays = v; dev.changed(); },
        ),
        PickerButton<DevSort>(
          icon: Icons.swap_vert_rounded, prefix: 'Sort:', value: dev.sort,
          options: const [(DevSort.size, 'Size'), (DevSort.name, 'Name'), (DevSort.age, 'Oldest first')],
          onChanged: (v) { dev.sort = v; dev.changed(); },
        ),
        Tooltip(
          message: 'Selects visible items marked Regenerable. You still review before anything moves.',
          child: TextButton.icon(onPressed: dev.selectVisibleRegenerable, icon: const Icon(Icons.check_circle_outline), label: const Text('Select All Regenerable')),
        ),
      ]),
    );
  }

  Widget _trashBar(BuildContext context, DevModel dev) {
    final c = dev.trashReadable ? Theme.of(context).colorScheme.onSurfaceVariant : Colors.orange;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        Icon(Icons.delete_outline, size: 18, color: c),
        const SizedBox(width: 10),
        if (dev.trashReadable)
          Text('Trash: ${dev.trashItemCount} item(s), ${fmtBytes(dev.trashBytes)}')
        else ...[
          const Text('Orbit can\'t read your Trash.'),
          TextButton(onPressed: () => sys.openUrl(url: 'x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles'), child: const Text('Allow in Settings…')),
        ],
        const Spacer(),
        if (dev.emptyTrashSummary != null) Text(dev.emptyTrashSummary!, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(width: 8),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          onPressed: dev.trashItemCount == 0 || dev.isCleaning
              ? null
              : () async {
                  if (await confirmDialog(context, title: 'Permanently empty the Trash?',
                      message: 'This permanently deletes everything in your Trash, including items not moved by Orbit. It can\'t be undone.',
                      action: 'Empty Trash Permanently')) {
                    dev.emptyTrashNow();
                  }
                },
          child: const Text('Empty Trash…'),
        ),
      ]),
    );
  }

  Widget _content(BuildContext context, DevModel dev) {
    final result = dev.result;
    final failed = result?.status.when(completed: () => false, cancelled: () => false, failed: (_) => true) ?? false;
    if (failed) {
      return const EmptyState(icon: Icons.lock_outline, title: "Couldn't scan", message: 'Grant access to your home folder and try again.');
    }
    if (result == null || (group != null && dev.itemsIn(group!).isEmpty && !dev.hasScanned(group!))) {
      if (dev.scanning) return const SizedBox();
      return EmptyState(
        icon: group?.icon ?? Icons.hardware,
        title: group == null ? 'Find developer clutter' : 'Scan ${group!.shortName}',
        message: group == null
            ? 'Orbit checks Gradle, Maven, npm, Xcode, Cursor, Claude, Android Studio, Docker and project build folders. You review everything before it moves to the Trash.'
            : '${group!.subtitle}. You review everything before it moves to the Trash.',
        actions: [FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: () => dev.scan(scanGroups), child: const Text('Scan'))],
      );
    }
    final visible = dev.visibleItems.where(matches).toList();
    if (visible.isEmpty) {
      return EmptyState(
        icon: Icons.verified_outlined,
        title: dev.items.isEmpty || group != null
            ? (result.status.when(completed: () => false, cancelled: () => true, failed: (_) => true) ? 'Nothing found yet' : 'Nothing in this category')
            : 'No matching items',
        message: group == DevGroup.deep && !dev.deepScan ? 'Turn on Deep cleanup and scan again to populate this category.' : null,
      );
    }
    final cats = group == null ? DevGroupInfo.developerGroups : [group!];
    return ListView(children: [
      for (final g in cats) ...(() {
        final rows = visible.where((i) => i.group == g).toList();
        if (rows.isEmpty) return <Widget>[];
        final open = !collapsed.contains(g);
        final selectable = rows.where((i) => i.selectable).toList();
        final cautionItems = selectable.where((i) => i.risk == DevRisk.caution).toList();
        final allSelected = selectable.isNotEmpty && selectable.every((i) => dev.selection.contains(i.path));
        return [
          InkWell(
            onTap: () => setState(() => open ? collapsed.add(g) : collapsed.remove(g)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(children: [
                Icon(open ? Icons.expand_more : Icons.chevron_right, size: 18),
                const SizedBox(width: 6),
                Icon(g.icon, size: 18, color: g.tint),
                const SizedBox(width: 8),
                Text(g.label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: g.tint)),
                const SizedBox(width: 8),
                Pill('${rows.length}'),
                const Spacer(),
                if (selectable.isNotEmpty)
                  Tooltip(
                    message: allSelected ? 'Deselect every item in this category' : (cautionItems.isEmpty ? 'Select every item in this category' : 'Select every item, including ones marked “Review carefully” (asks first)'),
                    child: TextButton(
                      onPressed: () async {
                        if (allSelected) {
                          dev.selection.removeAll(selectable.map((i) => i.path));
                          dev.changed();
                          return;
                        }
                        if (cautionItems.isNotEmpty) {
                          final ok = await confirmDialog(
                            context,
                            title: 'Select everything in ${g.shortName}?',
                            message: '${cautionItems.length} of ${selectable.length} items (${fmtBytes(cautionItems.fold<int>(0, (a, i) => a + i.bytes))}) are marked “Review carefully”. '
                                "They may hold data you can't recreate, such as saved projects, models, backups or history. "
                                'Nothing is moved yet: you still review the list before anything goes to the Trash.',
                            action: 'Select All',
                          );
                          if (!ok) return;
                        }
                        dev.selection.addAll(selectable.map((i) => i.path));
                        dev.changed();
                      },
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (cautionItems.isNotEmpty && !allSelected) ...[Icon(Icons.warning_amber_rounded, size: 13, color: context.pal.warn), const SizedBox(width: 4)],
                        Text(allSelected ? 'Deselect All' : 'Select All', style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
                if (rows.any((i) => i.risk == DevRisk.regenerable && i.selectable))
                  TextButton(
                    onPressed: () {
                      dev.selection.addAll(rows.where((i) => i.risk == DevRisk.regenerable && i.selectable).map((i) => i.path));
                      dev.changed();
                    },
                    child: const Text('Select Safe', style: TextStyle(fontSize: 12)),
                  ),
                Text(fmtBytes(rows.fold(0, (a, i) => a + i.bytes)), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
          ),
          if (open) for (final i in rows) DevRow(item: i),
        ];
      })(),
    ]);
  }

  Widget _footer(BuildContext context, DevModel dev, ThemeData t) {
    if (dev.selection.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Nothing is selected by default. Moving to the Trash frees space once you empty the Trash.', style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
        ),
      );
    }
    final hidden = dev.selection.length - dev.visibleItems.where((i) => dev.selection.contains(i.path)).length;
    return Container(
      color: kAccent.withValues(alpha: 0.10),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${dev.selection.length} selected · ${fmtBytes(dev.selectedBytes)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          if (hidden > 0) Text('$hidden selected item(s) are hidden by filters', style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
        ]),
        const Spacer(),
        TextButton(onPressed: () { dev.selection.clear(); dev.changed(); }, child: const Text('Deselect All')),
        const SizedBox(width: 8),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: kAccent), onPressed: () => showDevReview(context), child: const Text('Review…')),
      ]),
    );
  }
}

class DevRow extends StatelessWidget {
  const DevRow({super.key, required this.item});
  final DevItem item;

  @override
  Widget build(BuildContext context) {
    final dev = context.watch<DevModel>();
    final t = Theme.of(context);
    final days = item.modified > 0 ? DateTime.now().difference(fromSecs(item.modified)).inDays : 0;
    final stale = days >= 90 ? days : null;
    List<ContextMenuItem> menu() => [
          ContextMenuItem(label: 'Show in Finder', icon: Icons.folder_open_rounded, action: () => sys.revealInFinder(path: item.path)),
          ContextMenuItem(label: 'Copy path', icon: Icons.content_copy_rounded, action: () => Clipboard.setData(ClipboardData(text: item.path))),
          const ContextMenuItem.divider(),
          ContextMenuItem(label: 'Always leave this alone', icon: Icons.block_rounded, action: () => dev.exclude(item)),
        ];
    return GestureDetector(
      onSecondaryTapDown: (d) => ContextMenu.show(context, d.globalPosition, menu()),
      child: Opacity(
        opacity: item.selectable ? 1 : 0.75,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Checkbox(value: dev.selection.contains(item.path), onChanged: item.selectable ? (v) => dev.setSelected(item, v ?? false) : null),
            IconTile(item.group.icon, item.group.tint, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 8, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  Text(item.tool, style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
                  RiskBadge(item.risk),
                  if (!item.selectable) Text('Report only', style: TextStyle(fontSize: 11, color: t.colorScheme.onSurfaceVariant)),
                  if (stale != null) Text('Untouched ${stale >= 365 ? '${stale ~/ 365}y' : '${stale}d'}', style: TextStyle(fontSize: 11, color: t.colorScheme.onSurfaceVariant)),
                ]),
                const SizedBox(height: 2),
                Text(item.reason, style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
                PathText(item.path, style: TextStyle(fontSize: 11, color: t.colorScheme.outline)),
              ]),
            ),
            const SizedBox(width: 12),
            Text(fmtBytes(item.bytes), style: const TextStyle(fontWeight: FontWeight.w600)),
            Builder(builder: (btn) => IconBtn(icon: Icons.more_horiz_rounded, size: 26, iconSize: 16, tooltip: 'More', onClick: () => ContextMenu.showBelow(btn, menu()))),
          ]),
        ),
      ),
    );
  }
}
