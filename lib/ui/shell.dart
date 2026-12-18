import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/app_config.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/window.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/command_palette.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/github_icon.dart';
import 'package:orbit_flutter/ui/modals.dart';
import 'package:orbit_flutter/ui/pages/app_updates.dart';
import 'package:orbit_flutter/ui/pages/dev_cleanup.dart';
import 'package:orbit_flutter/ui/pages/duplicates.dart';
import 'package:orbit_flutter/ui/pages/history.dart';
import 'package:orbit_flutter/ui/pages/large_files.dart';
import 'package:orbit_flutter/ui/pages/performance.dart';
import 'package:orbit_flutter/ui/pages/protection.dart';
import 'package:orbit_flutter/ui/pages/similar_photos.dart';
import 'package:orbit_flutter/ui/pages/smart_care.dart';
import 'package:orbit_flutter/ui/pages/space_explorer.dart';
import 'package:orbit_flutter/ui/pages/trash_bins.dart';
import 'package:orbit_flutter/ui/pages/uninstaller.dart';
import 'package:orbit_flutter/ui/theme.dart';
import 'package:orbit_flutter/ui/widgets.dart';
import 'package:provider/provider.dart';

String get modKey => Platform.isMacOS ? '⌘' : 'Ctrl+';

String sectionTitle(Nav nav) => switch (nav.section) {
      Section.smartCare => 'Smart Care',
      Section.protection => 'Protection',
      Section.performance => 'Performance',
      Section.uninstaller => 'Uninstaller',
      Section.appUpdates => 'App Updates',
      Section.spaceExplorer => 'Space Explorer',
      Section.duplicates => 'Duplicate Finder',
      Section.similarPhotos => 'Similar Photos',
      Section.group => nav.group?.shortName ?? 'Developer Cleanup',
      Section.trashBins => 'Trash Bins',
      Section.largeFiles => 'Large & Old Files',
      Section.history => 'History',
    };

/// Window frame: custom title bar, header, sidebar, content and bottom status bar.
class RootView extends StatefulWidget {
  const RootView({super.key});
  @override
  State<RootView> createState() => _RootViewState();
}

class _RootViewState extends State<RootView> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WindowController>().showWhenReady();
      context.read<ShellUi>().checkOnLaunch();
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || !mounted) return false;
    final hw = HardwareKeyboard.instance;
    final mod = Platform.isMacOS ? hw.isMetaPressed : hw.isControlPressed;
    if (!mod) return false;
    final prefs = context.read<PrefsModel>();
    final nav = context.read<Nav>();
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.keyK) { context.read<ShellUi>().togglePalette(); return true; }
    if (!prefs.onboarded) return false;
    if (k == LogicalKeyboardKey.keyB) { prefs.setSidebarVisible(!prefs.sidebarVisible); return true; }
    if (k == LogicalKeyboardKey.keyT) { prefs.setAppearance(context.pal.dark ? 'light' : 'dark'); return true; }
    if (k == LogicalKeyboardKey.comma) { context.read<ShellUi>().openModal(ModalKind.settings); return true; }
    if (k == LogicalKeyboardKey.keyR) { nav.go(Section.smartCare); return true; }
    final digits = [Section.smartCare, Section.spaceExplorer, Section.largeFiles, Section.duplicates, Section.similarPhotos, Section.uninstaller, Section.trashBins, Section.protection, Section.performance];
    final i = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4, LogicalKeyboardKey.digit5, LogicalKeyboardKey.digit6, LogicalKeyboardKey.digit7, LogicalKeyboardKey.digit8, LogicalKeyboardKey.digit9].indexOf(k);
    if (i >= 0) { nav.go(digits[i]); return true; }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsModel>();
    final ui = context.watch<ShellUi>();
    final nav = context.watch<Nav>();
    return Stack(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TitleBar(title: prefs.onboarded ? sectionTitle(nav) : 'Welcome'),
        if (prefs.onboarded) ...[
          const AppTopBar(),
          const Expanded(child: Workspace()),
          const StatusBar(),
        ] else
          const Expanded(child: OnboardingView()),
      ]),
      if (ui.paletteOpen) const Positioned.fill(child: CommandPalette()),
      const Positioned.fill(child: ModalHost()),
      const ToastHost(),
    ]);
  }
}

// MARK: Title bar

class TitleBar extends StatelessWidget {
  const TitleBar({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final win = context.watch<WindowController>();
    final isMac = WindowController.isMac;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => win.startDrag(),
      onSecondaryTap: win.popUpMenu,
      onDoubleTap: () => win.toggleMaximize(),
      child: Container(
        // DevSpace's title bar is 28 real pixels; the interface is zoomed to 90%, so 31 units draws as 28.
        height: 31,
        decoration: BoxDecoration(color: p.panel, border: Border(bottom: BorderSide(color: p.border))),
        child: Stack(children: [
          Positioned.fill(
            child: Row(children: [
              SizedBox(width: isMac ? 84 : 8),
              const Spacer(),
              if (!isMac) _WindowControls(maximized: win.maximized, win: win),
            ]),
          ),
          Positioned.fill(child: IgnorePointer(child: Center(child: T(title, size: 11.5, color: p.muted, weight: FontWeight.w500)))),
        ]),
      ),
    );
  }
}

class _WindowControls extends StatelessWidget {
  const _WindowControls({required this.maximized, required this.win});
  final bool maximized;
  final WindowController win;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        _Caption(Icons.remove_rounded, false, win.minimize),
        _Caption(maximized ? Icons.filter_none_rounded : Icons.crop_square_rounded, false, () => win.toggleMaximize()),
        _Caption(Icons.close_rounded, true, win.close),
      ]);
}

class _Caption extends StatelessWidget {
  const _Caption(this.icon, this.danger, this.onClick);
  final IconData icon;
  final bool danger;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return HoverBuilder(
      onTap: onClick,
      builder: (_, h) => Container(
        width: 46, height: 31,
        color: danger ? (h ? p.err : Colors.transparent) : (h ? p.hover : Colors.transparent),
        child: Center(child: Icon(icon, size: 13, color: h ? (danger ? Colors.white : p.text) : p.muted)),
      ),
    );
  }
}

// MARK: Header

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final prefs = context.read<PrefsModel>();
    final ui = context.read<ShellUi>();
    final nav = context.watch<Nav>();
    return Container(
      height: 48,
      decoration: BoxDecoration(color: p.panel, border: Border(bottom: BorderSide(color: p.border))),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(children: [
        const T('Orbit', size: 15, weight: FontWeight.w700),
        const SizedBox(width: 10),
        Container(width: 1, height: 16, color: p.border),
        const SizedBox(width: 10),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 260), child: T(sectionTitle(nav), size: 13, color: p.muted, weight: FontWeight.w500, maxLines: 1)),
        const Spacer(),
        HoverBuilder(
          cursor: SystemMouseCursors.click,
          onTap: () => ui.setPalette(true),
          builder: (_, h) => Container(
            width: 250, height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: p.field, borderRadius: BorderRadius.circular(6), border: Border.all(color: h ? p.accent.withValues(alpha: 0.55) : p.border)),
            child: Row(children: [
              Icon(Icons.search_rounded, size: 14, color: p.muted),
              const SizedBox(width: 8),
              Expanded(child: T('Search pages and actions…', size: 12.5, color: p.muted)),
              MonoText('${modKey}K', size: 11, color: p.muted),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        IconBtn(
          icon: p.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          tooltip: 'Toggle theme (${modKey}T)', size: 34, iconSize: 15,
          onClick: () => prefs.setAppearance(p.dark ? 'light' : 'dark'),
        ),
        const SizedBox(width: 8),
        Btn(label: '${modKey}K', onClick: () => ui.setPalette(true)),
      ]),
    );
  }
}

// MARK: Workspace (sidebar + content)

class Workspace extends StatelessWidget {
  const Workspace({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final prefs = context.watch<PrefsModel>();
    final nav = context.watch<Nav>();
    final page = switch (nav.section) {
      Section.smartCare => const SmartCareView(),
      Section.protection => const ProtectionView(),
      Section.performance => const PerformanceView(),
      Section.uninstaller => const UninstallerView(),
      Section.appUpdates => const AppUpdatesView(),
      Section.spaceExplorer => const SpaceExplorerView(),
      Section.duplicates => const DuplicatesView(),
      Section.similarPhotos => const SimilarPhotosView(),
      Section.group => DeveloperCleanupView(key: ValueKey(nav.group), group: nav.group),
      Section.trashBins => const TrashBinsView(),
      Section.largeFiles => const LargeFilesPage(),
      Section.history => const HistoryView(),
    };
    return LayoutBuilder(builder: (context, c) {
      // On a narrow window (e.g. half the screen) the sidebar gives way to the content; the toggle still works above this width.
      final showSidebar = prefs.sidebarVisible && c.maxWidth >= 860;
      return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (showSidebar) ...[
        SizedBox(width: prefs.sidebarWidth.clamp(200.0, 380.0), child: const Sidebar()),
        _PaneDivider(color: p.border, onDrag: (d) => prefs.setSidebarWidth(prefs.sidebarWidth + d)),
      ],
      Expanded(
        child: ColoredBox(
          color: p.bg,
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: KeyedSubtree(key: ValueKey('${nav.section}${nav.group}'), child: page)),
        ),
      ),
    ]);
    });
  }
}

class _PaneDivider extends StatelessWidget {
  const _PaneDivider({required this.color, required this.onDrag});
  final Color color;
  final ValueChanged<double> onDrag;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          supportedDevices: kDragDevices,
          onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
          child: SizedBox(width: 5, child: Center(child: Container(width: 1, color: color))),
        ),
      );
}

// MARK: Sidebar

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final nav = context.watch<Nav>();
    final dev = context.watch<DevModel>();
    final apps = context.watch<AppsModel>();
    final prefs = context.read<PrefsModel>();

    String? badge(DevGroup g) => dev.result == null || !dev.hasScanned(g) ? null : fmtBytes(dev.bytesIn(g));
    final cleanup = DevGroup.values.where((g) => !g.isDeveloper && dev.itemsIn(g).isNotEmpty).toList();
    final developer = DevGroupInfo.developerGroups.where((g) => dev.itemsIn(g).isNotEmpty).toList();

    Widget item(String label, IconData icon, Section s, {DevGroup? group, String? badge, Color? dot}) => SidebarItem(
          label: label, icon: icon, badge: badge, tint: dot,
          active: nav.section == s && (s != Section.group || nav.group == group),
          onClick: () => nav.go(s, group: group),
        );

    return Container(
      color: p.sidebar,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), children: [
            item('Smart Care', Icons.auto_awesome_rounded, Section.smartCare, dot: p.accent),
            if (dev.result != null && cleanup.isNotEmpty) ...[
              const SizedBox(height: 10),
              const SectionTitle('Cleanup'),
              for (final g in cleanup) item(g.shortName, g.icon, Section.group, group: g, badge: badge(g), dot: g.tint),
            ],
            if (dev.result != null && developer.isNotEmpty) ...[
              const SizedBox(height: 10),
              const SectionTitle('Developer Cleanup'),
              for (final g in developer) item(g.shortName, g.icon, Section.group, group: g, badge: badge(g), dot: g.tint),
            ],
            const SizedBox(height: 10),
            const SectionTitle('Tools'),
            item('Space Explorer', Icons.pie_chart_rounded, Section.spaceExplorer, dot: const Color(0xFF14A8B8)),
            item('Large & Old Files', Icons.insert_drive_file_rounded, Section.largeFiles, dot: const Color(0xFFF2B600)),
            item('Duplicate Finder', Icons.file_copy_rounded, Section.duplicates, dot: const Color(0xFF5E5CE6)),
            item('Similar Photos', Icons.photo_library_rounded, Section.similarPhotos, dot: const Color(0xFFFF375F)),
            item('Uninstaller', Icons.apps_rounded, Section.uninstaller, badge: apps.loaded ? '${apps.apps.length}' : null, dot: const Color(0xFF0A84FF)),
            item('App Updates', Icons.sync_rounded, Section.appUpdates, dot: const Color(0xFF1FB5C9)),
            item('Trash Bins', Icons.delete_rounded, Section.trashBins, badge: dev.trashLoaded && dev.trashReadable ? fmtBytes(dev.trashBytes) : null, dot: const Color(0xFFFF3B30)),
            item('Protection', Icons.shield_rounded, Section.protection, dot: const Color(0xFF30B94D)),
            item('Performance', Icons.speed_rounded, Section.performance, dot: const Color(0xFF32ADE6)),
            const SizedBox(height: 18),
            item('History', Icons.history_rounded, Section.history, dot: const Color(0xFF00C7BE)),
          ]),
        ),
        Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Btn(
            label: dev.scanning ? 'Scanning…' : 'Smart Scan',
            icon: dev.scanning ? Icons.hourglass_top_rounded : Icons.auto_awesome_rounded,
            primary: true,
            onClick: dev.scanning
                ? null
                : () {
                    final strategy = ScanStrategy.values.firstWhere((s) => s.name == prefs.strategy, orElse: () => ScanStrategy.everything);
                    dev.deepScan = strategy.isDeep;
                    nav.go(Section.smartCare);
                    dev.scan(strategy.groups);
                  },
          ),
        ),
      ]),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 12, right: 4, bottom: 4, top: 6),
        child: T(title, size: 12.5, weight: FontWeight.w600, color: context.pal.muted),
      );
}

/// One sidebar row: a tinted icon tile and a label. The selected row is filled with the accent colour.
class SidebarItem extends StatelessWidget {
  const SidebarItem({super.key, required this.label, required this.icon, required this.active, required this.onClick, this.badge, this.tint});
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onClick;
  final String? badge;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return HoverBuilder(
      cursor: SystemMouseCursors.click,
      onTap: onClick,
      builder: (_, hovered) {
        final c = tint ?? p.accent;
        final bg = active ? p.accent : (hovered ? p.hover : Colors.transparent);
        final fg = active ? Colors.white : p.text;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          margin: const EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
          child: Row(children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: active ? Colors.white.withValues(alpha: 0.2) : c.withValues(alpha: p.dark ? 0.2 : 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: Icon(icon, size: 16, color: active ? Colors.white : c)),
            ),
            const SizedBox(width: 10),
            Expanded(child: T(label, size: 14, weight: active ? FontWeight.w600 : FontWeight.w500, color: fg, maxLines: 1)),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: active ? Colors.white.withValues(alpha: 0.22) : p.muted.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(99)),
                child: T(badge!, size: 10.5, weight: FontWeight.w600, color: active ? Colors.white : p.muted),
              ),
          ]),
        );
      },
    );
  }
}

// MARK: Status bar

class StatusBar extends StatelessWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final prefs = context.watch<PrefsModel>();
    final nav = context.watch<Nav>();
    final app = context.watch<AppModel>();
    final dev = context.watch<DevModel>();
    final dups = context.watch<DuplicatesModel>();
    final photos = context.watch<PhotosModel>();
    final explorer = context.watch<ExplorerModel>();
    final history = context.watch<HistoryModel>();
    final ui = context.watch<ShellUi>();

    final activity = dev.scanning
        ? 'Scanning your Mac'
        : app.scanning
            ? 'Scanning ${app.filesExamined} files'
            : dups.scanning
                ? '${dups.stage}…'
                : photos.scanning
                    ? 'Comparing photos ${photos.done}/${photos.total}'
                    : explorer.loading
                        ? 'Measuring folders'
                        : dev.isCleaning
                            ? 'Moving to Trash'
                            : null;

    final selection = switch (nav.section) {
      Section.largeFiles => (app.selection.length, app.selectedBytes),
      Section.duplicates => (dups.runner.selection.length, dups.selectedBytes),
      Section.similarPhotos => (photos.runner.selection.length, photos.selectedBytes),
      Section.group => (dev.selection.length, dev.selectedBytes),
      _ => (0, 0),
    };

    Widget click(VoidCallback f, Widget child, {String? tooltip}) {
      Widget w = ClickableNoRipple(onClick: f, child: MouseRegion(cursor: SystemMouseCursors.click, child: child));
      return tooltip == null ? w : Tooltip(message: tooltip, child: w);
    }

    return Container(
      height: 24,
      decoration: BoxDecoration(color: p.panel, border: Border(top: BorderSide(color: p.border))),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 980;
        final normal = c.maxWidth >= 780;
        return Row(children: [
          IconBtn(
            icon: Icons.view_sidebar_rounded, size: 20, iconSize: 13, color: prefs.sidebarVisible ? p.accent : p.muted,
            tooltip: '${prefs.sidebarVisible ? 'Hide' : 'Show'} Sidebar (${modKey}B)',
            onClick: () => prefs.setSidebarVisible(!prefs.sidebarVisible),
          ),
          const SizedBox(width: 4),
          IconBtn(icon: Icons.settings_rounded, size: 20, iconSize: 13, tooltip: 'Preferences (${modKey},)', onClick: () => ui.openModal(ModalKind.settings)),
          const SizedBox(width: 4),
          IconBtn(icon: Icons.info_rounded, size: 20, iconSize: 13, tooltip: 'About Orbit', onClick: () => ui.openModal(ModalKind.about)),
          const SizedBox(width: 4),
          IconBtn(iconBuilder: (c) => GitHubIcon(size: 13, color: c), size: 20, iconSize: 13, tooltip: 'Developer & project', onClick: () => ui.openModal(ModalKind.developer)),
          const SizedBox(width: 4),
          IconBtn(icon: Icons.bug_report_rounded, size: 20, iconSize: 13, tooltip: 'Report an issue', onClick: () => sys.openUrl(url: AppConfig.ISSUES_URL)),
          if (ui.availableUpdate != null) ...[
            const SizedBox(width: 4),
            IconBtn(icon: Icons.download_rounded, size: 20, iconSize: 13, color: p.accent, tooltip: 'Update available: ${ui.availableUpdate} — click to view', onClick: () { ui.updateVersion = ui.availableUpdate; ui.openModal(ModalKind.update); }),
          ],
          const SizedBox(width: 14),
          Container(width: 6, height: 6, decoration: BoxDecoration(color: activity != null ? p.accent : p.ok, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          ConstrainedBox(constraints: BoxConstraints(maxWidth: wide ? 260 : 160), child: T(activity ?? 'Ready', size: 11, weight: FontWeight.w500, color: activity != null ? p.accent : p.text, maxLines: 1)),
          if (app.volume != null && app.volume!.total > 0) ...[
            const SizedBox(width: 12),
            click(() => nav.go(Section.smartCare), T('${fmtBytes(app.volume!.available)} free of ${fmtBytes(app.volume!.total)}', size: 11, color: p.muted), tooltip: 'Mac storage'),
          ],
          const Spacer(),
          if (selection.$1 > 0) ...[
            T('${selection.$1} selected · ${fmtBytes(selection.$2)}', size: 11, weight: FontWeight.w600, color: p.accent),
            const SizedBox(width: 14),
          ],
          if (normal && history.entries.isNotEmpty) ...[
            click(() => nav.go(Section.history), Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.check_circle_outline_rounded, size: 11, color: p.muted),
              const SizedBox(width: 4),
              T('${fmtBytes(history.totalMovedBytes)} cleaned', size: 11, color: p.muted),
            ]), tooltip: 'Moved to the Trash so far'),
            const SizedBox(width: 14),
          ],
          if (dev.trashLoaded && dev.trashReadable) ...[
            click(() => nav.go(Section.trashBins), Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.delete_outline_rounded, size: 11, color: p.muted),
              const SizedBox(width: 4),
              T(dev.trashItemCount == 0 ? 'Trash empty' : '${fmtBytes(dev.trashBytes)} in Trash', size: 11, color: p.muted),
            ]), tooltip: 'Trash Bins'),
            const SizedBox(width: 14),
          ],
          click(
            app.hasFullDiskAccess ? () => nav.go(Section.protection) : app.openFullDiskAccessSettings,
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(app.hasFullDiskAccess ? Icons.verified_user_outlined : Icons.warning_amber_rounded, size: 11, color: app.hasFullDiskAccess ? p.ok : p.warn),
              const SizedBox(width: 4),
              T(app.hasFullDiskAccess ? (wide ? 'Full Disk Access' : 'Access OK') : 'Limited access', size: 11, color: app.hasFullDiskAccess ? p.muted : p.warn, weight: app.hasFullDiskAccess ? null : FontWeight.w600),
            ]),
            tooltip: app.hasFullDiskAccess ? 'Full Disk Access is allowed' : 'Protected folders are skipped. Click to allow Full Disk Access.',
          ),
          const SizedBox(width: 14),
          click(() => ui.setPalette(true), Row(mainAxisSize: MainAxisSize.min, children: [
            MonoText('${modKey}K', size: 11, color: p.accent, weight: FontWeight.w600),
            const SizedBox(width: 4),
            T('commands', size: 11, color: p.muted),
          ]), tooltip: 'Open Command Palette (${modKey}K)'),
        ]);
      }),
    );
  }
}

// MARK: Onboarding & toast

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppModel>();
    final prefs = context.read<PrefsModel>();
    final p = context.pal;
    Widget line(IconData i, String s) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(i, size: 18, color: p.accent), const SizedBox(width: 12), Expanded(child: T(s, size: 13.5, maxLines: 3))]),
        );
    return ColoredBox(
      color: p.bg,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: CardBox(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Image.asset('assets/icons/header_logo.png', width: 64, height: 64),
              const SizedBox(height: 14),
              const T('Welcome to Orbit', size: 24, weight: FontWeight.w700),
              const SizedBox(height: 18),
              line(Icons.folder_outlined, "Orbit shows what's using space on your Mac and lists the largest files."),
              line(Icons.lock_outline, 'Scans are read-only. Orbit never changes anything while scanning.'),
              line(Icons.delete_outline, 'Cleanup always shows a review first, and moves files to the Trash.'),
              line(Icons.cloud_off, 'Everything stays on your Mac. Nothing is uploaded.'),
              const SizedBox(height: 22),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Btn(label: 'Allow Full Disk Access…', outlined: true, onClick: app.openFullDiskAccessSettings),
                const SizedBox(width: 10),
                Btn(label: 'Get Started', primary: true, onClick: prefs.finishOnboarding),
              ]),
              const SizedBox(height: 14),
              T('Full Disk Access is optional but gives more complete results. You can also allow it later.', size: 12, color: p.muted, maxLines: 3, align: TextAlign.center),
            ]),
          ),
        ),
      ),
    );
  }
}

class ToastHost extends StatelessWidget {
  const ToastHost({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final toast = context.watch<ToastCenter>();
    return Positioned(
      left: 0, right: 0, bottom: 40,
      child: IgnorePointer(
        ignoring: toast.message == null,
        child: AnimatedSlide(
          offset: toast.message == null ? const Offset(0, 0.6) : Offset.zero,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: toast.message == null ? 0 : 1,
            duration: const Duration(milliseconds: 180),
            child: Center(
              child: GestureDetector(
                onTap: toast.dismiss,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 560),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.dark ? const Color(0xFF3A3F47) : const Color(0xFF1F2328),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: T(toast.message ?? '', size: 12, weight: FontWeight.w500, color: Colors.white, maxLines: 3),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
