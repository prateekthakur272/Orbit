import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/app_config.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/ui/common.dart' show confirmDialog;
import 'package:orbit_flutter/ui/pages/smart_care.dart' show ScanStrategy;
import 'package:orbit_flutter/ui/github_icon.dart';
import 'package:orbit_flutter/ui/shell.dart' show modKey;
import 'package:orbit_flutter/ui/theme.dart';
import 'package:orbit_flutter/ui/widgets.dart';
import 'package:provider/provider.dart';

/// Scrim + the active modal. Esc or a click outside closes it.
class ModalHost extends StatelessWidget {
  const ModalHost({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<ShellUi>();
    final kind = ui.modal;
    if (kind == null) return const SizedBox.shrink();
    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
          kind == ModalKind.update ? ui.dismissUpdate() : ui.closeModal();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: kind == ModalKind.update ? ui.dismissUpdate : ui.closeModal,
        child: Container(
          color: Colors.black.withValues(alpha: 0.45),
          child: switch (kind) {
            ModalKind.settings => const SettingsDialog(),
            ModalKind.about => const AboutDialog(),
            ModalKind.developer => const DeveloperDialog(),
            ModalKind.update => const UpdateAvailableDialog(),
          },
        ),
      ),
    );
  }
}

class ModalScaffold extends StatelessWidget {
  const ModalScaffold({super.key, required this.title, required this.child, required this.onClose, this.actions = const [], this.width = 540, this.maxHeight});
  final String title;
  final Widget child;
  final VoidCallback onClose;
  final List<Widget> actions;
  final double width;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return LayoutBuilder(builder: (context, c) {
      final chrome = 48 + 48 + 32 + (actions.isNotEmpty ? 56 : 0) + 2;
      final maxBody = (c.maxHeight - chrome).clamp(80.0, maxHeight != null ? (maxHeight! - chrome + 48) : double.infinity);
      return Center(
        child: GestureDetector(
          onTap: () {},
          child: Container(
            width: width,
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: p.panel, borderRadius: BorderRadius.circular(10), border: Border.all(color: p.border),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.border))),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Expanded(child: T(title, size: 14, weight: FontWeight.w600)),
                  IconBtn(icon: Icons.close_rounded, onClick: onClose, size: 24, iconSize: 13),
                ]),
              ),
              ConstrainedBox(constraints: BoxConstraints(maxHeight: maxBody), child: Padding(padding: const EdgeInsets.all(16), child: child)),
              if (actions.isNotEmpty)
                Container(
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: 8), actions[i]]]),
                ),
            ]),
          ),
        ),
      );
    });
  }
}

/// A rounded "field" panel used for settings rows and cards.
class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: p.field, borderRadius: BorderRadius.circular(8), border: Border.all(color: p.border)),
      child: child,
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _Panel(
      child: Row(children: [
        Container(width: 32, height: 32, decoration: BoxDecoration(color: p.accent.withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(icon, size: 16, color: p.accent)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            T(title, size: 12.5, weight: FontWeight.w600),
            const SizedBox(height: 2),
            T(subtitle, size: 11, color: p.muted, maxLines: 3),
          ]),
        ),
        AppSwitch(value: value, onChanged: onChanged),
      ]),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.subtitle);
  final String title, subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          T(title, size: 12.5, weight: FontWeight.w700),
          const SizedBox(height: 4),
          T(subtitle, size: 11.5, color: context.pal.muted, maxLines: 3),
        ]),
      );
}

// MARK: Preferences

enum _Tab {
  general('General', Icons.tune_rounded),
  cleanup('Cleanup', Icons.auto_awesome_rounded),
  access('Access', Icons.lock_outline_rounded),
  storage('Storage & Data', Icons.folder_rounded);

  const _Tab(this.label, this.icon);
  final String label;
  final IconData icon;
}

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});
  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  _Tab tab = _Tab.general;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ui = context.read<ShellUi>();
    return ModalScaffold(
      title: 'Preferences',
      width: 660,
      onClose: ui.closeModal,
      actions: [Btn(label: 'Done', primary: true, height: 32, onClick: ui.closeModal)],
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 460),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: p.field, borderRadius: BorderRadius.circular(8), border: Border.all(color: p.border)),
            child: Row(children: [
              for (final t in _Tab.values)
                Expanded(
                  child: ClickableNoRipple(
                    onClick: () => setState(() => tab = t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: tab == t ? p.panel : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: tab == t ? p.border : Colors.transparent),
                        boxShadow: tab == t ? [BoxShadow(color: Colors.black.withValues(alpha: p.dark ? 0.3 : 0.05), blurRadius: 4, offset: const Offset(0, 1))] : null,
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(t.icon, size: 13, color: tab == t ? p.accent : p.muted),
                        const SizedBox(width: 6),
                        Flexible(child: T(t.label, size: 11.5, weight: tab == t ? FontWeight.w600 : FontWeight.w500, color: tab == t ? p.text : p.muted, maxLines: 1)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: switch (tab) {
                _Tab.general => const _GeneralTab(),
                _Tab.cleanup => const _CleanupTab(),
                _Tab.access => const _AccessTab(),
                _Tab.storage => const _StorageTab(),
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class _GeneralTab extends StatelessWidget {
  const _GeneralTab();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsModel>();
    final ui = context.read<ShellUi>();
    final p = context.pal;
    Widget card(String title, String sub, IconData icon, String mode) {
      final selected = prefs.appearance == mode;
      return Expanded(
        child: HoverBuilder(
          cursor: SystemMouseCursors.click,
          onTap: () => prefs.setAppearance(mode),
          builder: (_, h) => AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? p.accent.withValues(alpha: 0.12) : (h ? p.hover : p.field),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: selected ? p.accent : (h ? p.accent.withValues(alpha: 0.4) : p.border), width: selected ? 1.5 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Icon(icon, size: 18, color: selected ? p.accent : p.muted), const Spacer(), if (selected) Icon(Icons.check_circle_rounded, size: 15, color: p.accent)]),
              const SizedBox(height: 10),
              T(title, size: 12.5, weight: FontWeight.w700, color: selected ? p.accent : p.text),
              const SizedBox(height: 2),
              T(sub, size: 10.5, color: p.muted),
            ]),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const _Heading('Appearance & Theme', 'Choose your preferred desktop interface theme mode.'),
      Row(children: [
        card('System', 'Match OS look', Icons.brightness_auto_rounded, 'system'),
        const SizedBox(width: 10),
        card('Dark', 'Charcoal palette', Icons.dark_mode_rounded, 'dark'),
        const SizedBox(width: 10),
        card('Light', 'Daylight palette', Icons.light_mode_rounded, 'light'),
      ]),
      const SizedBox(height: 18),
      const _Heading('Interface Size', 'Choose how large the interface appears.'),
      Row(children: [
        for (final o in const [('Compact', 0.8), ('Default', 0.9), ('Large', 1.0)]) ...[
          Expanded(
            child: HoverBuilder(
              cursor: SystemMouseCursors.click,
              onTap: () => prefs.setUiScale(o.$2),
              builder: (_, h) {
                final sel = (prefs.uiScale - o.$2).abs() < 0.001;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: sel ? p.accent.withValues(alpha: 0.12) : (h ? p.hover : p.field), borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? p.accent : p.border, width: sel ? 1.5 : 1),
                  ),
                  child: Row(children: [
                    Expanded(child: T('${o.$1} · ${(o.$2 * 100).round()}%', size: 12.5, weight: FontWeight.w600, color: sel ? p.accent : p.text)),
                    if (sel) Icon(Icons.check_circle_rounded, size: 15, color: p.accent),
                  ]),
                );
              },
            ),
          ),
          if (o.$2 != 1.0) const SizedBox(width: 10),
        ],
      ]),
      const SizedBox(height: 18),
      _SwitchTile(
        icon: Icons.view_sidebar_rounded, title: 'Show Sidebar', value: prefs.sidebarVisible, onChanged: prefs.setSidebarVisible,
        subtitle: 'Keep the page list visible on the left. Toggle any time with ${modKey}B.',
      ),
      const SizedBox(height: 12),
      _SwitchTile(
        icon: Icons.system_update_alt_rounded, title: 'Check for updates automatically', value: prefs.autoCheckUpdates, onChanged: prefs.setAutoCheckUpdates,
        subtitle: 'Once at launch, Orbit asks GitHub whether a newer release exists. It sends nothing about you or your files. Turn off to stay fully offline.',
      ),
      const SizedBox(height: 12),
      _Panel(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T('Version ${AppMetadata.version} (${AppMetadata.buildNumber})', size: 12.5, weight: FontWeight.w600),
              const SizedBox(height: 2),
              T(ui.availableUpdate != null ? 'Version ${ui.availableUpdate} is available' : 'Check GitHub for the latest release', size: 11, color: ui.availableUpdate != null ? p.accent : p.muted),
            ]),
          ),
          Btn(label: ui.checkingUpdates ? 'Checking…' : 'Check for Updates…', height: 28, fontSize: 11.5, onClick: ui.checkingUpdates ? null : ui.checkNow),
          const SizedBox(width: 6),
          Btn(label: 'About', height: 28, fontSize: 11.5, onClick: () => ui.openModal(ModalKind.about)),
        ]),
      ),
    ]);
  }
}

class _CleanupTab extends StatelessWidget {
  const _CleanupTab();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsModel>();
    final p = context.pal;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const _Heading('Default Scan Strategy', 'Used by Smart Scan, the sidebar button and the command palette.'),
      for (final s in ScanStrategy.values) ...[
        HoverBuilder(
          cursor: SystemMouseCursors.click,
          onTap: () => prefs.setStrategy(s.name),
          builder: (_, h) {
            final sel = prefs.strategy == s.name;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: sel ? p.accent.withValues(alpha: 0.12) : (h ? p.hover : p.field), borderRadius: BorderRadius.circular(8),
                border: Border.all(color: sel ? p.accent : p.border, width: sel ? 1.5 : 1),
              ),
              child: Row(children: [
                Icon(s.icon, size: 16, color: sel ? p.accent : p.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    T(s.title, size: 12.5, weight: FontWeight.w600, color: sel ? p.accent : p.text),
                    T(s.detail, size: 11, color: p.muted, maxLines: 2),
                  ]),
                ),
                if (sel) Icon(Icons.check_circle_rounded, size: 15, color: p.accent),
              ]),
            );
          },
        ),
        const SizedBox(height: 8),
      ],
      const SizedBox(height: 10),
      const _Heading('Excluded Folders', 'Excluded folders are hidden from scan results, and Orbit re-checks this list immediately before moving anything to the Trash.'),
      if (prefs.excluded.isEmpty)
        _Panel(child: T('No exclusions. Add a project or folder you want Orbit to always leave alone.', size: 11.5, color: p.muted, maxLines: 2))
      else
        for (final path in prefs.excluded) ...[
          _Panel(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            child: Row(children: [
              Icon(Icons.folder_rounded, size: 14, color: p.accent),
              const SizedBox(width: 8),
              Expanded(child: MonoText(path, size: 11.5)),
              IconBtn(icon: Icons.remove_circle_outline_rounded, tooltip: 'Remove', size: 24, iconSize: 14, onClick: () => prefs.removeExclusion(path)),
            ]),
          ),
          const SizedBox(height: 6),
        ],
      const SizedBox(height: 4),
      Align(
        alignment: Alignment.centerLeft,
        child: Btn(
          label: 'Add Folder…', icon: Icons.add_rounded, height: 28, fontSize: 11.5,
          onClick: () async {
            final path = await pickFolder('Choose a folder Orbit should always leave alone.');
            if (path != null) prefs.addExclusion(path);
          },
        ),
      ),
    ]);
  }
}

class _AccessTab extends StatelessWidget {
  const _AccessTab();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();
    final dev = context.watch<DevModel>();
    final p = context.pal;
    final ok = app.hasFullDiskAccess;
    Widget row(IconData icon, Color c, String title, String sub, {Widget? trailing}) => _Panel(
          child: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: c.withValues(alpha: 0.14), shape: BoxShape.circle), child: Icon(icon, size: 16, color: c)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T(title, size: 12.5, weight: FontWeight.w600), const SizedBox(height: 2), T(sub, size: 11, color: p.muted, maxLines: 3)])),
            if (trailing != null) trailing,
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const _Heading('Permissions', 'Orbit reads folders under your account. Full Disk Access lets it see protected folders (Mail, Safari, Photos) and your Trash.'),
      row(
        ok ? Icons.verified_user_rounded : Icons.warning_amber_rounded, ok ? p.ok : p.warn, 'Full Disk Access',
        ok ? 'Allowed. Protected folders and the Trash can be read.' : 'Not allowed. Protected folders are skipped and "Put Back" is unavailable. After enabling it in System Settings, reopen Orbit.',
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (!ok) Btn(label: 'Open Settings', primary: true, height: 28, fontSize: 11.5, onClick: app.openFullDiskAccessSettings),
          const SizedBox(width: 6),
          Btn(label: 'Re-check', height: 28, fontSize: 11.5, onClick: app.checkFullDiskAccess),
        ]),
      ),
      const SizedBox(height: 8),
      row(Icons.home_rounded, p.accent, 'Home folder', dev.home),
      const SizedBox(height: 8),
      row(Icons.delete_outline_rounded, dev.trashReadable ? p.ok : p.warn, 'Trash', dev.trashReadable ? '${dev.trashItemCount} item(s), ${fmtBytes(dev.trashBytes)}' : "Can't be read without Full Disk Access"),
      const SizedBox(height: 14),
      const _Heading('Privacy', 'Scans are read-only and everything stays on this Mac. The only network request Orbit ever makes is the optional update check.'),
    ]);
  }
}

class _StorageTab extends StatelessWidget {
  const _StorageTab();

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryModel>();
    final prefs = context.read<PrefsModel>();
    final toast = context.read<ToastCenter>();
    final p = context.pal;
    Widget card(String title, String sub, String path, IconData icon) => _Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(icon, size: 14, color: p.accent),
              const SizedBox(width: 8),
              T(title, size: 12.5, weight: FontWeight.w600),
              const Spacer(),
              IconBtn(icon: Icons.content_copy_rounded, tooltip: 'Copy path', size: 24, iconSize: 12, onClick: () { Clipboard.setData(ClipboardData(text: path)); toast.show('Copied path to clipboard'); }),
              IconBtn(icon: Icons.folder_open_rounded, tooltip: 'Show in Finder', size: 24, iconSize: 13, onClick: () => sys.revealInFinder(path: path)),
            ]),
            const SizedBox(height: 4),
            T(sub, size: 11, color: p.muted, maxLines: 2),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(6), border: Border.all(color: p.border)),
              child: MonoText(path, size: 11),
            ),
          ]),
        );
    final home = sys.realHome();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const _Heading('Local Data', 'Orbit keeps its history and preferences on this Mac only.'),
      card('Cleanup History', '${history.entries.length} operation(s) recorded as JSON', history.filePath ?? '$home/Library/Application Support/Orbit/history.json', Icons.history_rounded),
      const SizedBox(height: 8),
      card('Trash', 'Where Orbit moves reviewed items. Emptying it is always a separate, confirmed step.', '$home/.Trash', Icons.delete_outline_rounded),
      const SizedBox(height: 14),
      const _Heading('Reset', 'These only affect Orbit. No files are touched.'),
      Row(children: [
        Btn(
          label: 'Clear History…', icon: Icons.history_toggle_off_rounded, outlined: true, danger: true, height: 30, fontSize: 11.5,
          onClick: history.entries.isEmpty
              ? null
              : () async {
                  if (await confirmDialog(context, title: 'Clear the cleanup history?', message: "This only removes Orbit's log. It does not touch any files or the Trash.", action: 'Clear History')) history.clear();
                },
        ),
        const SizedBox(width: 8),
        Btn(
          label: 'Reset Preferences…', icon: Icons.restart_alt_rounded, outlined: true, danger: true, height: 30, fontSize: 11.5,
          onClick: () async {
            if (await confirmDialog(context, title: 'Reset all preferences?', message: 'Theme, scan strategy, excluded folders and layout return to their defaults and the welcome screen appears again. Your history is kept.', action: 'Reset')) {
              final ui = context.read<ShellUi>();
              await prefs.resetAll();
              ui.closeModal();
            }
          },
        ),
      ]),
    ]);
  }
}

// MARK: About, Developer, Update

class AboutDialog extends StatelessWidget {
  const AboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ui = context.watch<ShellUi>();
    return ModalScaffold(
      title: 'About ${AppConfig.NAME}',
      width: 440,
      onClose: ui.closeModal,
      actions: [
        Btn(label: ui.checkingUpdates ? 'Checking…' : 'Check for Updates…', onClick: ui.checkingUpdates ? null : () { ui.closeModal(); ui.checkNow(); }),
        Btn(label: 'Close', primary: true, onClick: ui.closeModal),
      ],
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Image.asset('assets/icons/header_logo.png', width: 64, height: 64, filterQuality: FilterQuality.high),
        const SizedBox(height: 12),
        const T(AppConfig.NAME, size: 18, weight: FontWeight.w700),
        const SizedBox(height: 4),
        T('Version ${AppMetadata.version} (${AppMetadata.buildNumber})', size: 12, color: p.muted),
        const SizedBox(height: 12),
        const T(AppConfig.DESCRIPTION, size: 12.5, overflow: TextOverflow.visible, align: TextAlign.center),
        const SizedBox(height: 16),
        T(AppConfig.COPYRIGHT, size: 11, color: p.muted, maxLines: 2, align: TextAlign.center),
        const SizedBox(height: 6),
        HoverBuilder(
          cursor: SystemMouseCursors.click,
          onTap: () => ui.openModal(ModalKind.developer),
          builder: (_, h) => T('Developer & project links', size: 11.5, weight: FontWeight.w600, color: h ? p.accent.withValues(alpha: 0.8) : p.accent),
        ),
      ]),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({required this.label, required this.color, this.dot = false});
  final String label;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.3))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot) ...[Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 4)],
          T(label, size: 10, weight: FontWeight.w600, color: color),
        ]),
      );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onClick});
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return HoverBuilder(
      cursor: SystemMouseCursors.click,
      onTap: onClick,
      builder: (_, h) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: h ? p.hover : p.field, borderRadius: BorderRadius.circular(8), border: Border.all(color: h ? color.withValues(alpha: 0.6) : p.border),
          boxShadow: h ? [BoxShadow(color: color.withValues(alpha: p.dark ? 0.2 : 0.08), blurRadius: 6, offset: const Offset(0, 2))] : null,
        ),
        child: Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withValues(alpha: h ? 0.2 : 0.12), borderRadius: BorderRadius.circular(6)), child: Icon(icon, size: 16, color: color)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Flexible(child: T(title, size: 12.5, weight: FontWeight.w600, maxLines: 1)), const SizedBox(width: 4), Icon(Icons.arrow_outward_rounded, size: 11, color: h ? color : p.muted)]),
              const SizedBox(height: 2),
              T(subtitle, size: 10.5, color: p.muted, maxLines: 1),
            ]),
          ),
        ]),
      ),
    );
  }
}

class DeveloperDialog extends StatelessWidget {
  const DeveloperDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ui = context.read<ShellUi>();
    final toast = context.read<ToastCenter>();
    void open(String url) => sys.openUrl(url: url);
    return ModalScaffold(
      title: 'Developer',
      width: 620,
      maxHeight: 640,
      onClose: ui.closeModal,
      actions: [Btn(label: 'Close', primary: true, height: 32, onClick: ui.closeModal)],
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 520),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Panel(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Stack(clipBehavior: Clip.none, children: [
                  Container(
                    width: 58, height: 58, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, color: p.panel, border: Border.all(color: p.border, width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: p.dark ? 0.35 : 0.08), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: T('PT', size: 20, weight: FontWeight.w800, color: p.accent),
                  ),
                  Positioned(right: 0, bottom: 0, child: Container(width: 14, height: 14, decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle, border: Border.all(color: p.panel, width: 2)))),
                ]),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const T(AppConfig.VENDOR, size: 18, weight: FontWeight.w700),
                      const SizedBox(width: 8),
                      HoverBuilder(
                        cursor: SystemMouseCursors.click,
                        onTap: () => open(AppConfig.DEVELOPER_URL),
                        builder: (_, h) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.accent.withValues(alpha: h ? 0.2 : 0.12), borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: h ? p.accent : p.accent.withValues(alpha: 0.3)),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [GitHubIcon(size: 11, color: p.accent), const SizedBox(width: 4), T('@prateekthakur272', size: 10.5, color: p.accent, weight: FontWeight.w600)]),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 3),
                    T('Developer of ${AppConfig.NAME}', size: 12, color: p.muted),
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      _PillBadge(label: 'Public Repo', color: p.ok, dot: true),
                      _PillBadge(label: 'v${AppMetadata.version}', color: p.accent),
                      const _PillBadge(label: 'Flutter + Rust', color: Color(0xFF54C5F8)),
                      _PillBadge(label: 'Open Source', color: p.muted),
                    ]),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _ActionTile(icon: Icons.code_rounded, color: p.accent, title: 'Source Code', subtitle: 'Browse repository & code', onClick: () => open(AppConfig.REPOSITORY))),
              const SizedBox(width: 8),
              Expanded(child: _ActionTile(icon: Icons.star_rounded, color: const Color(0xFFE3B341), title: 'Star on GitHub', subtitle: 'Bookmark & show support', onClick: () => open(AppConfig.REPOSITORY))),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _ActionTile(icon: Icons.download_rounded, color: p.ok, title: 'Releases & Notes', subtitle: 'Latest builds & changelog', onClick: () => open(AppConfig.RELEASES_URL))),
              const SizedBox(width: 8),
              Expanded(child: _ActionTile(icon: Icons.bug_report_rounded, color: p.warn, title: 'Report an Issue', subtitle: 'Bugs, ideas & suggestions', onClick: () => open(AppConfig.ISSUES_URL))),
            ]),
            const SizedBox(height: 14),
            _LinkCard(label: 'EXPLORE MORE APPS', icon: Icons.apps_rounded, url: AppConfig.MORE_APPS_URL, onCopy: () => toast.show('Copied link to clipboard')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(6), border: Border.all(color: p.border)),
              child: Row(children: [
                const Icon(Icons.favorite_rounded, size: 14, color: Color(0xFFF778BA)),
                const SizedBox(width: 8),
                Expanded(child: T('${AppConfig.NAME} is built in the open. Bug reports, ideas and pull requests are welcome on GitHub.', color: p.muted, size: 11.5, maxLines: 3)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.label, required this.icon, required this.url, required this.onCopy});
  final String label, url;
  final IconData icon;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return HoverBuilder(
      builder: (_, h) => Container(
        decoration: BoxDecoration(color: p.field, borderRadius: BorderRadius.circular(8), border: Border.all(color: h ? p.accent.withValues(alpha: 0.4) : p.border)),
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(icon, size: 12, color: p.muted), const SizedBox(width: 5), T(label, color: p.muted, size: 10.5, weight: FontWeight.w600)]),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.only(left: 10, top: 4, bottom: 4, right: 4),
            decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(6), border: Border.all(color: p.border)),
            child: Row(children: [
              Expanded(child: MonoText(url, size: 11.5)),
              const SizedBox(width: 8),
              Btn(label: 'Copy', icon: Icons.content_copy_rounded, height: 28, fontSize: 11, onClick: () { Clipboard.setData(ClipboardData(text: url)); onCopy(); }),
              const SizedBox(width: 6),
              Btn(label: 'Open', height: 28, fontSize: 11, primary: true, icon: Icons.open_in_new_rounded, onClick: () => sys.openUrl(url: url)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class UpdateAvailableDialog extends StatelessWidget {
  const UpdateAvailableDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ui = context.watch<ShellUi>();
    final version = ui.updateVersion ?? '';
    return ModalScaffold(
      title: 'Update Available',
      width: 440,
      onClose: ui.dismissUpdate,
      actions: [
        Btn(label: 'Later', onClick: ui.dismissUpdate),
        Btn(label: 'Download $version', primary: true, onClick: () => ui.downloadUpdate((u) => sys.openUrl(url: u))),
      ],
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: p.accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.download_rounded, size: 24, color: p.accent)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            T('Version $version is now available', size: 14, weight: FontWeight.w600, maxLines: 2),
            const SizedBox(height: 6),
            T('You are running ${AppMetadata.version}. Visit the GitHub releases page to download the latest build.', color: p.muted, size: 12, overflow: TextOverflow.visible),
          ]),
        ),
      ]),
    );
  }
}
