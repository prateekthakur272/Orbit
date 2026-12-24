import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/app_config.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/ui/theme.dart';
import 'package:provider/provider.dart';

/// Native macOS menu bar (Orbit, View, Go, Window, Help). Other platforms
/// use in-window shortcuts instead, so this is a pass-through there.
class AppMenuBar extends StatelessWidget {
  const AppMenuBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Platform.isMacOS) return child;
    final prefs = context.watch<PrefsModel>();
    final ui = context.read<ShellUi>();
    final nav = context.read<Nav>();
    final ready = prefs.onboarded;

    SingleActivator cmd(LogicalKeyboardKey k) => SingleActivator(k, meta: true);
    VoidCallback? when(VoidCallback f) => ready ? f : null;

    PlatformMenuItem go(String label, Section s, [LogicalKeyboardKey? key]) => PlatformMenuItem(
          label: label,
          shortcut: key == null ? null : cmd(key),
          onSelected: when(() => nav.go(s)),
        );

    const digits = [
      LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4, LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6, LogicalKeyboardKey.digit7, LogicalKeyboardKey.digit8, LogicalKeyboardKey.digit9,
    ];

    return PlatformMenuBar(
      menus: [
        PlatformMenu(label: AppConfig.NAME, menus: [
          PlatformMenuItemGroup(members: [
            PlatformMenuItem(label: 'About ${AppConfig.NAME}', onSelected: () => ui.openModal(ModalKind.about)),
            PlatformMenuItem(label: 'Check for Updates…', onSelected: ui.checkNow),
          ]),
          PlatformMenuItemGroup(members: [
            PlatformMenuItem(label: 'Preferences…', shortcut: cmd(LogicalKeyboardKey.comma), onSelected: when(() => ui.openModal(ModalKind.settings))),
          ]),
          if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.servicesSubmenu))
            const PlatformMenuItemGroup(members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.servicesSubmenu)]),
          const PlatformMenuItemGroup(members: [
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.hide),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.hideOtherApplications),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.showAllApplications),
          ]),
          const PlatformMenuItemGroup(members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.quit)]),
        ]),
        PlatformMenu(label: 'View', menus: [
          PlatformMenuItemGroup(members: [
            PlatformMenuItem(label: 'Command Palette…', shortcut: cmd(LogicalKeyboardKey.keyK), onSelected: when(ui.togglePalette)),
            PlatformMenuItem(
              label: prefs.sidebarVisible ? 'Hide Sidebar' : 'Show Sidebar',
              shortcut: cmd(LogicalKeyboardKey.keyB),
              onSelected: when(() => prefs.setSidebarVisible(!prefs.sidebarVisible)),
            ),
            PlatformMenuItem(
              label: 'Toggle Light/Dark Theme',
              shortcut: cmd(LogicalKeyboardKey.keyT),
              onSelected: when(() {
                final dark = context.pal.dark;
                prefs.setAppearance(dark ? 'light' : 'dark');
              }),
            ),
          ]),
          if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.toggleFullScreen))
            const PlatformMenuItemGroup(members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.toggleFullScreen)]),
        ]),
        PlatformMenu(label: 'Go', menus: [
          PlatformMenuItemGroup(members: [
            go('Smart Care', Section.smartCare, digits[0]),
            go('Space Explorer', Section.spaceExplorer, digits[1]),
            go('Large & Old Files', Section.largeFiles, digits[2]),
            go('Duplicate Finder', Section.duplicates, digits[3]),
            go('Similar Photos', Section.similarPhotos, digits[4]),
            go('Uninstaller', Section.uninstaller, digits[5]),
            go('Trash Bins', Section.trashBins, digits[6]),
            go('Protection', Section.protection, digits[7]),
            go('Performance', Section.performance, digits[8]),
          ]),
          PlatformMenuItemGroup(members: [
            go('Developer Cleanup', Section.group),
            go('App Updates', Section.appUpdates),
            go('History', Section.history),
          ]),
        ]),
        const PlatformMenu(label: 'Window', menus: [
          PlatformMenuItemGroup(members: [
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.minimizeWindow),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.zoomWindow),
          ]),
          PlatformMenuItemGroup(members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.arrangeWindowsInFront)]),
        ]),
        PlatformMenu(label: 'Help', menus: [
          PlatformMenuItemGroup(members: [
            PlatformMenuItem(label: '${AppConfig.NAME} on GitHub', onSelected: () => sys.openUrl(url: AppConfig.REPOSITORY)),
            PlatformMenuItem(label: 'Release Notes', onSelected: () => sys.openUrl(url: AppConfig.RELEASES_URL)),
            PlatformMenuItem(label: 'Report an Issue…', onSelected: () => sys.openUrl(url: AppConfig.ISSUES_URL)),
          ]),
          PlatformMenuItemGroup(members: [
            PlatformMenuItem(
              label: 'Full Disk Access Settings…',
              onSelected: () => sys.openUrl(url: 'x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles'),
            ),
          ]),
        ]),
      ],
      child: child,
    );
  }
}
