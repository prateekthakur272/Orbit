import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/pages/smart_care.dart';
import 'package:orbit_flutter/ui/shell.dart';
import 'package:orbit_flutter/ui/theme.dart';
import 'package:orbit_flutter/ui/widgets.dart';
import 'package:provider/provider.dart';

class _Cmd {
  const _Cmd(this.label, this.hint, this.icon, this.run, {this.shortcut});
  final String label, hint;
  final IconData icon;
  final VoidCallback run;
  final String? shortcut;
}

/// Subsequence fuzzy score; higher is better, null means no match.
int? _score(String query, String text) {
  if (query.isEmpty) return 0;
  final q = query.toLowerCase(), t = text.toLowerCase();
  final idx = t.indexOf(q);
  if (idx >= 0) return 1000 - idx;
  var ti = 0, score = 0;
  for (final ch in q.split('')) {
    final f = t.indexOf(ch, ti);
    if (f < 0) return null;
    score += 10 - (f - ti).clamp(0, 9);
    ti = f + 1;
  }
  return score;
}

/// Universal command palette (⌘K): jump to any page or run an action.
class CommandPalette extends StatefulWidget {
  const CommandPalette({super.key});
  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final ctrl = TextEditingController();
  final focus = FocusNode();
  int sel = 0;

  @override
  void dispose() {
    ctrl.dispose();
    focus.dispose();
    super.dispose();
  }

  List<_Cmd> _commands(BuildContext context) {
    final nav = context.read<Nav>();
    final dev = context.read<DevModel>();
    final prefs = context.read<PrefsModel>();
    final app = context.read<AppModel>();
    final ui = context.read<ShellUi>();
    final dark = context.pal.dark;
    _Cmd go(String label, IconData icon, Section s, {String? shortcut, DevGroup? group, String hint = 'Go to'}) =>
        _Cmd(label, hint, icon, () => nav.go(s, group: group), shortcut: shortcut);
    final strategy = ScanStrategy.values.firstWhere((s) => s.name == prefs.strategy, orElse: () => ScanStrategy.everything);
    return [
      go('Smart Care', Icons.auto_awesome_rounded, Section.smartCare, shortcut: '${modKey}1'),
      go('Space Explorer', Icons.pie_chart_rounded, Section.spaceExplorer, shortcut: '${modKey}2'),
      go('Large & Old Files', Icons.insert_drive_file_rounded, Section.largeFiles, shortcut: '${modKey}3'),
      go('Duplicate Finder', Icons.file_copy_rounded, Section.duplicates, shortcut: '${modKey}4'),
      go('Similar Photos', Icons.photo_library_rounded, Section.similarPhotos, shortcut: '${modKey}5'),
      go('Uninstaller', Icons.apps_rounded, Section.uninstaller, shortcut: '${modKey}6'),
      go('Trash Bins', Icons.delete_rounded, Section.trashBins, shortcut: '${modKey}7'),
      go('Protection', Icons.shield_rounded, Section.protection, shortcut: '${modKey}8'),
      go('Performance', Icons.speed_rounded, Section.performance, shortcut: '${modKey}9'),
      go('App Updates', Icons.sync_rounded, Section.appUpdates),
      go('History', Icons.history_rounded, Section.history),
      _Cmd('Preferences', 'Open', Icons.settings_rounded, () => ui.openModal(ModalKind.settings), shortcut: '$modKey,'),
      _Cmd('About Orbit', 'Open', Icons.info_rounded, () => ui.openModal(ModalKind.about)),
      _Cmd('Developer & Project Links', 'Open', Icons.code_rounded, () => ui.openModal(ModalKind.developer)),
      _Cmd('Check for Updates…', 'Action', Icons.system_update_alt_rounded, ui.checkNow),
      go('Developer Cleanup Overview', Icons.hardware_rounded, Section.group),
      for (final g in DevGroup.values)
        if (dev.itemsIn(g).isNotEmpty) go(g.shortName, g.icon, Section.group, group: g, hint: 'Open category'),
      _Cmd('Run ${strategy.title}', 'Action', Icons.auto_awesome_rounded, () {
        dev.deepScan = strategy.isDeep;
        nav.go(Section.smartCare);
        dev.scan(strategy.groups);
      }),
      _Cmd('Scan Entire Mac for Large Files', 'Action', Icons.travel_explore_rounded, () {
        nav.go(Section.largeFiles);
        app.scanEntireMac();
      }),
      _Cmd(dark ? 'Switch to Light Theme' : 'Switch to Dark Theme', 'Action', dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          () => prefs.setAppearance(dark ? 'light' : 'dark'), shortcut: '${modKey}T'),
      _Cmd(prefs.sidebarVisible ? 'Hide Sidebar' : 'Show Sidebar', 'Action', Icons.view_sidebar_rounded,
          () => prefs.setSidebarVisible(!prefs.sidebarVisible), shortcut: '${modKey}B'),
      _Cmd('Open Full Disk Access Settings', 'Action', Icons.admin_panel_settings_outlined, app.openFullDiskAccessSettings),
      _Cmd('Refresh Mac Storage', 'Action', Icons.refresh_rounded, () { app.refreshVolume(); app.checkFullDiskAccess(); }),
      _Cmd('Refresh Trash', 'Action', Icons.delete_sweep_rounded, dev.refreshTrash),
      _Cmd('Close', 'Action', Icons.close_rounded, () => ui.setPalette(false)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ui = context.read<ShellUi>();
    final all = _commands(context);
    final scored = <(_Cmd, int)>[];
    for (final c in all) {
      final s = _score(ctrl.text, c.label);
      if (s != null) scored.add((c, s));
    }
    if (ctrl.text.isNotEmpty) scored.sort((a, b) => b.$2.compareTo(a.$2));
    final results = scored.map((e) => e.$1).toList();
    if (sel >= results.length) sel = results.isEmpty ? 0 : results.length - 1;

    void run(_Cmd c) {
      ui.setPalette(false);
      c.run();
    }

    return Focus(
      onKeyEvent: (_, e) {
        if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
        if (e.logicalKey == LogicalKeyboardKey.escape) { ui.setPalette(false); return KeyEventResult.handled; }
        if (e.logicalKey == LogicalKeyboardKey.arrowDown) { setState(() => sel = results.isEmpty ? 0 : (sel + 1) % results.length); return KeyEventResult.handled; }
        if (e.logicalKey == LogicalKeyboardKey.arrowUp) { setState(() => sel = results.isEmpty ? 0 : (sel - 1 + results.length) % results.length); return KeyEventResult.handled; }
        if (e.logicalKey == LogicalKeyboardKey.enter && results.isNotEmpty) { run(results[sel]); return KeyEventResult.handled; }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ui.setPalette(false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.45),
          alignment: const Alignment(0, -0.5),
          child: GestureDetector(
            onTap: () {},
            child: Material(
              color: p.panel,
              elevation: 12,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 580,
                constraints: const BoxConstraints(maxHeight: 460),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: p.border)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Row(children: [
                      Icon(Icons.bolt_rounded, size: 16, color: p.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          focusNode: focus..requestFocus(),
                          autofocus: true,
                          style: TextStyle(color: p.text, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Type a page or action…', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14)),
                          onChanged: (_) => setState(() => sel = 0),
                        ),
                      ),
                      const MonoText('esc', size: 11),
                    ]),
                  ),
                  Divider(height: 1, color: p.border),
                  Flexible(
                    child: results.isEmpty
                        ? Padding(padding: const EdgeInsets.all(24), child: T('No matching commands', color: p.muted))
                        : ListView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.all(6),
                            itemCount: results.length,
                            itemBuilder: (_, i) {
                              final c = results[i];
                              final active = i == sel;
                              return HoverBuilder(
                                cursor: SystemMouseCursors.click,
                                onTap: () => run(c),
                                builder: (_, h) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(color: active ? p.accent.withValues(alpha: 0.14) : (h ? p.hover : Colors.transparent), borderRadius: BorderRadius.circular(6)),
                                  child: Row(children: [
                                    Icon(c.icon, size: 15, color: active ? p.accent : p.muted),
                                    const SizedBox(width: 12),
                                    Expanded(child: T(c.label, size: 13, weight: active ? FontWeight.w600 : FontWeight.w500, color: active ? p.accent : p.text)),
                                    T(c.hint, size: 11, color: p.muted),
                                    if (c.shortcut != null) ...[const SizedBox(width: 10), MonoText(c.shortcut!, size: 11, color: p.muted)],
                                  ]),
                                ),
                              );
                            },
                          ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
