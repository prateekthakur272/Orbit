import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/core/window.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/ui/shell.dart';
import 'package:orbit_flutter/ui/widgets.dart';
import 'package:orbit_flutter/src/rust/api/types.dart';
import 'package:orbit_flutter/src/rust/frb_generated.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const out = String.fromEnvironment('SHOTS', defaultValue: '/tmp');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final key = GlobalKey();

  Future<void> shot(WidgetTester t, String name) async {
    await t.pump(const Duration(milliseconds: 600));
    final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: double.parse(const String.fromEnvironment('PR', defaultValue: '1.5')));
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    await File('$out/$name.png').writeAsBytes(data!.buffer.asUint8List());
  }

  testWidgets('capture shell', (t) async {
    await RustLib.init();
    SharedPreferences.setMockInitialValues({'autoCheckUpdates': false, 'appearance': 'dark', 'hasCompletedOnboarding': true});
    final prefs = PrefsModel(await SharedPreferences.getInstance());
    final window = WindowController(prefs);
    await window.init();
    await t.binding.setSurfaceSize(Size(double.parse(const String.fromEnvironment('W', defaultValue: '1280')), double.parse(const String.fromEnvironment('H', defaultValue: '820'))));
    await t.pumpWidget(RepaintBoundary(key: key, child: OrbitApp(prefs: prefs, history: HistoryModel(), window: window)));
    await shot(t, '01_onboarding');

    prefs.finishOnboarding();
    await t.pump();
    await shot(t, '02_smart_care');

    final ctx = t.element(find.byType(RootView));
    final dev = ctx.read<DevModel>();
    dev.scan({DevGroup.xcode, DevGroup.brew, DevGroup.node, DevGroup.buildTools, DevGroup.agents, DevGroup.projects, DevGroup.systemJunk});
    await t.pump(const Duration(seconds: 1));
    await shot(t, '02b_scanning');
    for (var i = 0; i < 120 && dev.scanning; i++) { await t.pump(const Duration(milliseconds: 500)); }
    await shot(t, '02c_smart_care_results');
    ctx.read<Nav>().go(Section.group, group: DevGroup.projects);
    await t.pump(const Duration(milliseconds: 500));
    await shot(t, '02e_dev_group');
    await t.tap(find.text('Any age'));
    await t.pump(const Duration(milliseconds: 400));
    await shot(t, '02f_menu_open');
    await t.tapAt(const Offset(10, 400));
    await t.pump(const Duration(milliseconds: 300));
    ctx.read<Nav>().go(Section.group, group: DevGroup.deep);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.byType(AppSwitch).first);
    await t.pump(const Duration(milliseconds: 400));
    await shot(t, '02i_switch');
    ctx.read<Nav>().go(Section.group, group: DevGroup.buildTools);
    await t.pump(const Duration(milliseconds: 500));
    await shot(t, '02g_group_header');
    await t.tap(find.text('Select All').first);
    await t.pump(const Duration(milliseconds: 500));
    await shot(t, '02h_select_all_warning');
    await t.tap(find.text('Cancel'));
    await t.pump(const Duration(milliseconds: 300));
    ctx.read<Nav>().go(Section.uninstaller);
    for (var i = 0; i < 8; i++) {
      await t.runAsync(() => Future.delayed(const Duration(seconds: 1)));
      await t.pump(const Duration(milliseconds: 300));
    }
    await shot(t, '02d_uninstaller');
    ctx.read<Nav>().go(Section.largeFiles);
    await shot(t, '03_large_files');
    ctx.read<Nav>().go(Section.performance);
    await shot(t, '04_performance');
    ctx.read<Nav>().go(Section.group);
    await shot(t, '05_dev_overview');
    ctx.read<ShellUi>().setPalette(true);
    await shot(t, '06_palette');
    ctx.read<ShellUi>().setPalette(false);
    prefs.setAppearance('light');
    ctx.read<Nav>().go(Section.smartCare);
    await shot(t, '07_light');
    prefs.setAppearance('dark');
    final ui2 = ctx.read<ShellUi>();
    ui2.openModal(ModalKind.settings);
    await shot(t, '08_settings');
    await t.tap(find.text('Cleanup').last);
    await shot(t, '09_settings_cleanup');
    ui2.openModal(ModalKind.developer);
    await shot(t, '10_developer');
    ui2.openModal(ModalKind.about);
    await shot(t, '11_about');
    ui2.updateVersion = '9.9.9';
    ui2.openModal(ModalKind.update);
    await shot(t, '12_update');
  });
}
