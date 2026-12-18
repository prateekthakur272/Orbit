import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/src/rust/api/dev.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/scan_orb.dart';
import 'package:orbit_flutter/ui/theme.dart';
import 'package:orbit_flutter/ui/widgets.dart';
import 'package:provider/provider.dart';

enum ScanStrategy {
  quick('Quick Scan', 'System junk, app caches and mail downloads. Fastest.', Icons.bolt, Colors.yellow),
  developer('Developer Scan', 'Xcode, Gradle, npm, Docker, AI tools and project build folders.', Icons.hardware, Colors.purple),
  everything('Full Scan', 'Everything above plus app leftovers.', Icons.manage_search, kAccent),
  deep('Deep Scan', 'Full scan plus ~/.cache, stale installers and Python/.NET build junk. Slowest.', Icons.track_changes, Colors.indigo);

  const ScanStrategy(this.title, this.detail, this.icon, this.tint);
  final String title, detail;
  final IconData icon;
  final Color tint;

  Set<DevGroup> get groups => switch (this) {
        quick => {DevGroup.systemJunk, DevGroup.userCache, DevGroup.mailFiles},
        developer => DevGroupInfo.developerGroups.where((g) => g != DevGroup.deep).toSet(),
        everything || deep => DevGroup.values.toSet(),
      };
  bool get isDeep => this == deep;
}

class SmartCareView extends StatefulWidget {
  const SmartCareView({super.key});
  @override
  State<SmartCareView> createState() => _SmartCareViewState();
}

class _SmartCareViewState extends State<SmartCareView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AppModel>().checkFullDiskAccess());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Re-check when the user comes back from System Settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<AppModel>().checkFullDiskAccess();
  }

  @override
  Widget build(BuildContext context) {
    final dev = context.watch<DevModel>();
    final app = context.watch<AppModel>();
    final prefs = context.watch<PrefsModel>();
    final p = context.pal;
    final strategy = ScanStrategy.values.firstWhere((s) => s.name == prefs.strategy, orElse: () => ScanStrategy.everything);

    if (dev.scanning) {
      return LayoutBuilder(builder: (context, c) {
        final size = math.max(340.0, math.min(c.maxWidth - 48, math.min((c.maxHeight - 260) / 0.62, 760.0)));
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              T('Scanning your Mac', size: 22, weight: FontWeight.w700, color: p.text),
              const SizedBox(height: 4),
              T('${strategy.title} · read-only, nothing is changed', size: 13, color: p.muted),
              const SizedBox(height: 14),
              ScanOrb(count: dev.itemsFound, detail: dev.current, startedAt: dev.startedAt, size: size),
              const SizedBox(height: 14),
              Btn(label: 'Stop Scan', outlined: true, onClick: dev.cancel),
            ]),
          ),
        );
      });
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!app.hasFullDiskAccess) ...[_FdaBanner(app: app), const SizedBox(height: 16)],
            _Hero(strategy: strategy),
            if (dev.result != null) ...[const SizedBox(height: 24), _Results(result: dev.result!)],
            const SizedBox(height: 24),
            const _QuickTools(),
          ]),
        ),
      ),
    );
  }
}

// MARK: Hero (storage + strategy + scan)

class _Hero extends StatelessWidget {
  const _Hero({required this.strategy});
  final ScanStrategy strategy;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final app = context.watch<AppModel>();
    final dev = context.read<DevModel>();
    final prefs = context.read<PrefsModel>();
    final v = app.volume;
    final hasVol = v != null && v.total > 0;
    final used = hasVol ? v.total - v.available : 0;
    final usedFrac = hasVol ? used / v.total : 0.0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.accent.withValues(alpha: p.dark ? 0.10 : 0.06), p.panel, p.panel]),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox(
            width: 132, height: 132,
            child: hasVol
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 1100), curve: Curves.easeOutCubic,
                    builder: (_, sweep, __) => CustomPaint(
                      painter: _RingPainter(frac: usedFrac, sweep: sweep, used: usedFrac > 0.9 ? p.warn : p.accent, track: p.selected),
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          T('${(usedFrac * 100).round()}%', size: 26, weight: FontWeight.w800),
                          T('USED', size: 10, weight: FontWeight.w600, color: p.muted),
                        ]),
                      ),
                    ),
                  )
                : Center(child: Icon(Icons.storage_rounded, size: 40, color: p.muted)),
          ),
          const SizedBox(width: 26),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                T('MAC STORAGE', size: 11, weight: FontWeight.w700, color: p.muted),
                const SizedBox(width: 6),
                IconBtn(icon: Icons.refresh_rounded, size: 22, iconSize: 14, tooltip: 'Refresh storage', onClick: app.refreshVolume),
              ]),
              T(hasVol ? '${fmtBytes(v.available)} available' : 'Storage unavailable', size: 28, weight: FontWeight.w800, maxLines: 1),
              const SizedBox(height: 2),
              T(hasVol ? 'of ${fmtBytes(v.total)} · ${fmtBytes(used)} used' : 'Capacity information could not be read.', size: 13, color: p.muted),
              if (hasVol) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    height: 10,
                    child: Row(children: [
                      Expanded(flex: (usedFrac * 1000).round().clamp(1, 999), child: Container(color: usedFrac > 0.9 ? p.warn : p.accent)),
                      Expanded(flex: ((1 - usedFrac) * 1000).round().clamp(1, 999), child: Container(color: p.selected)),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  _dot(p, usedFrac > 0.9 ? p.warn : p.accent, 'Used  ${fmtBytes(used)}'),
                  const SizedBox(width: 18),
                  _dot(p, p.selected, 'Free  ${fmtBytes(v.available)}'),
                ]),
              ],
            ]),
          ),
        ]),
        const SizedBox(height: 20),
        Divider(color: p.border, height: 1),
        const SizedBox(height: 16),
        Row(children: [
          T('SCAN DEPTH', size: 11, weight: FontWeight.w700, color: p.muted),
          const Spacer(),
          T(strategy.detail, size: 12, color: p.muted, maxLines: 1),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final o in ScanStrategy.values) _Chip(option: o, selected: o == strategy, onTap: () => prefs.setStrategy(o.name)),
            ]),
          ),
          const SizedBox(width: 16),
          Btn(
            label: dev.result == null ? 'Scan Mac' : 'Scan Again', icon: Icons.auto_awesome_rounded, primary: true, height: 40, fontSize: 13.5,
            onClick: () {
              dev.deepScan = strategy.isDeep;
              dev.scan(strategy.groups);
            },
          ),
        ]),
        const SizedBox(height: 10),
        T(dev.result == null ? 'Scanning is read-only. You review everything before it moves to the Trash.' : 'Last scan ${fmtAgo(fromSecs(dev.result!.finishedAt))} · scanning is read-only and nothing moves without your review.',
            size: 11.5, color: p.muted, maxLines: 2),
      ]),
    );
  }

  Widget _dot(Pal p, Color c, String label) =>
      Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, size: 8, color: c), const SizedBox(width: 6), T(label, size: 12, color: p.muted)]);
}

class _Chip extends StatelessWidget {
  const _Chip({required this.option, required this.selected, required this.onTap});
  final ScanStrategy option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Tooltip(
      message: option.detail,
      child: HoverBuilder(
        cursor: SystemMouseCursors.click,
        onTap: onTap,
        builder: (_, h) => AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? p.accent.withValues(alpha: 0.14) : (h ? p.hover : p.field), borderRadius: BorderRadius.circular(99),
            border: Border.all(color: selected ? p.accent : p.border, width: selected ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(option.icon, size: 14, color: selected ? p.accent : option.tint),
            const SizedBox(width: 7),
            T(option.title.replaceAll(' Scan', ''), size: 12.5, weight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? p.accent : p.text),
          ]),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.frac, required this.sweep, required this.used, required this.track});
  final double frac, sweep;
  final Color used, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 9);
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, stroke..color = track);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * frac * sweep, false, stroke..color = used);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.sweep != sweep || old.frac != frac || old.used != used;
}

// MARK: Results

class _Results extends StatelessWidget {
  const _Results({required this.result});
  final DevScanResult result;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final dev = context.watch<DevModel>();
    final nav = context.read<Nav>();
    final partial = result.status.when(completed: () => false, cancelled: () => true, failed: (_) => true);
    int sum(Iterable<DevItem> l) => l.fold(0, (a, i) => a + i.bytes);
    final all = dev.items;
    final total = sum(all.where((i) => i.selectable));
    final safe = sum(all.where((i) => i.risk == DevRisk.regenerable && i.selectable));
    final review = sum(all.where((i) => i.risk == DevRisk.caution && i.selectable));
    final groups = DevGroup.values.where((g) => dev.itemsIn(g).isNotEmpty).toList()..sort((a, b) => dev.bytesIn(b).compareTo(dev.bytesIn(a)));
    final largest = groups.isEmpty ? 1 : dev.bytesIn(groups.first);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        T('Reclaimable space', size: 17, weight: FontWeight.w700),
        const SizedBox(width: 10),
        if (partial) Pill('Partial scan') else Pill('${all.length} items'),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatTile(title: 'Total found', value: fmtBytes(total), caption: 'Across ${groups.length} categories', icon: Icons.inventory_2_rounded, tint: p.accent)),
        const SizedBox(width: 12),
        Expanded(child: StatTile(title: 'Safe to regenerate', value: fmtBytes(safe), caption: 'Rebuilt by the tool or app', icon: Icons.autorenew_rounded, tint: p.ok)),
        const SizedBox(width: 12),
        Expanded(child: StatTile(title: 'Review carefully', value: fmtBytes(review), caption: "May hold data you can't recreate", icon: Icons.warning_amber_rounded, tint: p.warn)),
      ]),
      const SizedBox(height: 16),
      if (partial) ...[const Note('Scan stopped early. Results are partial.', icon: Icons.warning_amber_rounded, color: Colors.orange), const SizedBox(height: 12)],
      if (groups.isEmpty)
        CardBox(child: Row(children: [Icon(Icons.verified_outlined, color: p.ok), const SizedBox(width: 10), const T('Nothing to clean up. Your Mac looks tidy.', size: 13.5)]))
      else
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 820 ? 3 : 2;
          final w = (c.maxWidth - 12 * (cols - 1)) / cols;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            for (final g in groups)
              SizedBox(
                width: w,
                child: HoverBuilder(
                  cursor: SystemMouseCursors.click,
                  onTap: () => nav.go(Section.group, group: g),
                  builder: (_, h) {
                    final bytes = dev.bytesIn(g);
                    final safeG = sum(dev.itemsIn(g).where((i) => i.risk == DevRisk.regenerable && i.selectable));
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: h ? p.hover : p.panel, borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: h ? g.tint.withValues(alpha: 0.6) : p.border),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          IconTile(g.icon, g.tint, size: 32),
                          const SizedBox(width: 10),
                          Expanded(child: T(g.shortName, size: 13.5, weight: FontWeight.w600, maxLines: 1)),
                          Icon(Icons.chevron_right_rounded, size: 18, color: h ? g.tint : p.muted),
                        ]),
                        const SizedBox(height: 12),
                        T(fmtBytes(bytes), size: 22, weight: FontWeight.w800),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(value: bytes / largest, minHeight: 6, color: g.tint, backgroundColor: p.selected),
                        ),
                        const SizedBox(height: 8),
                        T('${dev.itemsIn(g).length} items · ${fmtBytes(safeG)} safe', size: 11.5, color: p.muted, maxLines: 1),
                      ]),
                    );
                  },
                ),
              ),
          ]);
        }),
    ]);
  }
}

// MARK: Quick tools

class _QuickTools extends StatelessWidget {
  const _QuickTools();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final nav = context.read<Nav>();
    final dev = context.watch<DevModel>();
    final tools = [
      (Icons.pie_chart_rounded, const Color(0xFF14A8B8), 'Space Explorer', 'See what fills a folder', Section.spaceExplorer),
      (Icons.insert_drive_file_rounded, const Color(0xFFF2B600), 'Large & Old Files', 'Find big, forgotten files', Section.largeFiles),
      (Icons.file_copy_rounded, const Color(0xFF5E5CE6), 'Duplicate Finder', 'Identical copies by content', Section.duplicates),
      (Icons.photo_library_rounded, const Color(0xFFFF375F), 'Similar Photos', 'Near-identical images', Section.similarPhotos),
      (Icons.apps_rounded, const Color(0xFF0A84FF), 'Uninstaller', 'Remove apps and leftovers', Section.uninstaller),
      (Icons.delete_rounded, const Color(0xFFFF3B30), 'Trash Bins', dev.trashLoaded && dev.trashReadable ? '${fmtBytes(dev.trashBytes)} waiting' : 'Review and empty', Section.trashBins),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const T('More ways to free space', size: 17, weight: FontWeight.w700),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth >= 820 ? 3 : 2;
        final w = (c.maxWidth - 12 * (cols - 1)) / cols;
        return Wrap(spacing: 12, runSpacing: 12, children: [
          for (final t in tools)
            SizedBox(
              width: w,
              child: HoverBuilder(
                cursor: SystemMouseCursors.click,
                onTap: () => nav.go(t.$5),
                builder: (_, h) => AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: h ? p.hover : p.panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: h ? t.$2.withValues(alpha: 0.6) : p.border)),
                  child: Row(children: [
                    IconTile(t.$1, t.$2, size: 34),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        T(t.$3, size: 13.5, weight: FontWeight.w600, maxLines: 1),
                        T(t.$4, size: 11.5, color: p.muted, maxLines: 1),
                      ]),
                    ),
                    Icon(Icons.arrow_forward_rounded, size: 15, color: h ? t.$2 : p.muted),
                  ]),
                ),
              ),
            ),
        ]);
      }),
    ]);
  }
}

class _FdaBanner extends StatelessWidget {
  const _FdaBanner({required this.app});
  final AppModel app;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: p.warn.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: p.warn.withValues(alpha: 0.35))),
      child: Row(children: [
        Icon(Icons.lock_outline_rounded, color: p.warn, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const T('Allow Full Disk Access for complete results', size: 13, weight: FontWeight.w700),
            T('Protected folders (Mail, Safari, Photos) and the Trash are skipped without it. After enabling it in System Settings, reopen Orbit.', size: 12, color: p.muted, maxLines: 2),
          ]),
        ),
        const SizedBox(width: 12),
        Btn(label: 'Open Settings', primary: true, height: 30, fontSize: 12, onClick: app.openFullDiskAccessSettings),
      ]),
    );
  }
}
