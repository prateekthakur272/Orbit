import 'dart:async';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Offset, Size;
import 'package:orbit_flutter/core/prefs.dart';
import 'package:window_manager/legacy.dart' as wm;

bool _onScreen(double x, double y) {
  try {
    final probe = Offset(x + 40, y + 20);
    for (final d in PlatformDispatcher.instance.displays) {
      final dw = d.size.width / d.devicePixelRatio, dh = d.size.height / d.devicePixelRatio;
      if (probe.dx > -dw && probe.dx < 2 * dw && probe.dy >= -dh && probe.dy < 2 * dh) return true;
    }
  } catch (_) {}
  return false;
}

/// Custom desktop window: hidden native title bar, persisted bounds, flicker-free launch.
class WindowController extends ChangeNotifier with wm.WindowListener {
  WindowController(this.prefs);
  final PrefsModel prefs;
  bool maximized = false;
  Timer? _timer;
  List<double>? _floating;

  static bool get isMac => Platform.isMacOS;

  /// Call before `runApp`.
  Future<void> init() async {
    await wm.windowManager.ensureInitialized();
    // On macOS AppKit autosaves and restores the frame natively (see MainFlutterWindow.swift),
    // exactly like the SwiftUI app. Other platforms use the saved geometry below.
    final saved = isMac ? null : prefs.windowGeometry;
    final placed = saved != null && _onScreen(saved[2], saved[3]);
    _floating = saved;
    await wm.windowManager.waitUntilReadyToShow(
      wm.WindowOptions(
        size: isMac ? null : (saved != null ? Size(saved[0], saved[1]) : const Size(1280, 820)),
        minimumSize: const Size(720, 520),
        center: isMac ? false : !placed,
        title: 'Orbit',
        titleBarStyle: wm.TitleBarStyle.hidden,
        windowButtonVisibility: isMac,
      ),
      () async {
        if (saved != null && placed) await wm.windowManager.setPosition(Offset(saved[2], saved[3]));
        if (saved != null && saved[4] == 1) await wm.windowManager.maximize();
      },
    );
    await wm.windowManager.setPreventClose(true);
    wm.windowManager.addListener(this);
  }

  /// Reveal the window on the first rendered frame.
  Future<void> showWhenReady() async {
    await wm.windowManager.setOpacity(1);
    await wm.windowManager.show();
    await wm.windowManager.focus();
  }

  Future<void> _save() async {
    if (isMac) return;
    try {
      final max = await wm.windowManager.isMaximized();
      if (!max && !await wm.windowManager.isFullScreen() && !await wm.windowManager.isMinimized()) {
        final r = await wm.windowManager.getBounds();
        _floating = [r.width, r.height, r.left, r.top, 0];
      }
      final f = _floating;
      if (f != null) prefs.saveWindowGeometry(f[0], f[1], f[2], f[3], max);
    } catch (_) {}
  }

  void _saveSoon() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _save);
  }

  @override
  void onWindowResized() => _saveSoon();
  @override
  void onWindowMoved() => _saveSoon();
  @override
  void onWindowMaximize() {
    maximized = true;
    notifyListeners();
    _saveSoon();
  }

  @override
  void onWindowUnmaximize() {
    maximized = false;
    notifyListeners();
    _saveSoon();
  }

  @override
  void onWindowClose() => close();

  void close() {
    _timer?.cancel();
    unawaited(_save().whenComplete(wm.windowManager.destroy));
  }

  void minimize() => unawaited(wm.windowManager.minimize());
  Future<void> toggleMaximize() async =>
      await wm.windowManager.isMaximized() ? wm.windowManager.unmaximize() : wm.windowManager.maximize();
  void startDrag() => unawaited(wm.windowManager.startDragging());
  void popUpMenu() => unawaited(wm.windowManager.popUpWindowMenu());

  @override
  void dispose() {
    _timer?.cancel();
    wm.windowManager.removeListener(this);
    super.dispose();
  }
}
