import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/app_config.dart';
import 'package:orbit_flutter/core/history.dart';
import 'package:orbit_flutter/core/models.dart';
import 'package:orbit_flutter/core/prefs.dart';
import 'package:orbit_flutter/core/window.dart';
import 'package:orbit_flutter/src/rust/frb_generated.dart';
import 'package:orbit_flutter/ui/app_menu.dart';
import 'package:orbit_flutter/ui/shell.dart';
import 'package:orbit_flutter/ui/theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await AppMetadata.load();
  final prefs = PrefsModel(await SharedPreferences.getInstance());
  final window = WindowController(prefs);
  await window.init();
  final history = HistoryModel()..load();
  runApp(OrbitApp(prefs: prefs, history: history, window: window));
}

/// Desktop scrolling: clamped, no mobile overscroll glow or rubber band.
class _DesktopScrollBehavior extends MaterialScrollBehavior {
  const _DesktopScrollBehavior();
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const ClampingScrollPhysics();
}

class OrbitApp extends StatefulWidget {
  const OrbitApp({super.key, required this.prefs, required this.history, required this.window});
  final PrefsModel prefs;
  final HistoryModel history;
  final WindowController window;

  @override
  State<OrbitApp> createState() => _OrbitAppState();
}

class _OrbitAppState extends State<OrbitApp> with WidgetsBindingObserver {
  final toast = ToastCenter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => setState(() {});

  bool _dark(PrefsModel p) => switch (p.appearance) {
        'dark' => true,
        'light' => false,
        _ => WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark,
      };

  @override
  Widget build(BuildContext context) {
    final prefs = widget.prefs;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider.value(value: widget.history),
        ChangeNotifierProvider.value(value: widget.window),
        ChangeNotifierProvider.value(value: toast),
        ChangeNotifierProvider(create: (_) => Nav()),
        ChangeNotifierProvider(create: (_) => ShellUi(prefs, toast)),
        ChangeNotifierProvider(create: (_) => AppModel()),
        ChangeNotifierProvider(create: (_) => DevModel(prefs, widget.history, toast)),
        ChangeNotifierProvider(create: (_) => AppsModel(prefs, widget.history, toast)),
        ChangeNotifierProvider(create: (_) => ExplorerModel()),
        ChangeNotifierProvider(create: (_) => DuplicatesModel()),
        ChangeNotifierProvider(create: (_) => PhotosModel()),
        ChangeNotifierProvider(create: (_) => ProtectionModel()),
      ],
      child: Consumer<PrefsModel>(
        builder: (_, p, __) {
          final dark = _dark(p);
          return PalScope(
            pal: OrbitTheme.palFor(dark),
            child: MaterialApp(
              title: 'Orbit',
              debugShowCheckedModeBanner: false,
              theme: OrbitTheme.make(false),
              darkTheme: OrbitTheme.make(true),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              scrollBehavior: const _DesktopScrollBehavior(),
              builder: (context, child) => _Zoom(scale: p.uiScale, child: child!),
              home: const Scaffold(body: AppMenuBar(child: RootView())),
            ),
          );
        },
      ),
    );
  }
}

/// Scales the whole interface (including dialogs and menus) by laying it out in a larger logical
/// space and shrinking it, so hit-testing and text stay correct.
class _Zoom extends StatelessWidget {
  const _Zoom({required this.scale, required this.child});
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (scale == 1) return child;
    final mq = MediaQuery.of(context);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth / scale, h = c.maxHeight / scale;
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft, minWidth: w, maxWidth: w, minHeight: h, maxHeight: h,
          child: Transform.scale(
            scale: scale, alignment: Alignment.topLeft,
            child: SizedBox(width: w, height: h, child: MediaQuery(data: mq.copyWith(size: Size(w, h)), child: child)),
          ),
        ),
      );
    });
  }
}
