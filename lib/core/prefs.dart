import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences kept on this Mac only.
class PrefsModel extends ChangeNotifier {
  PrefsModel(this._p)
      : onboarded = _p.getBool('hasCompletedOnboarding') ?? false,
        appearance = _p.getString('appearance') ?? 'system',
        strategy = _p.getString('scanStrategy') ?? 'everything',
        _excluded = _p.getStringList('excludedPaths') ?? [],
        autoCheckUpdates = _p.getBool('autoCheckUpdates') ?? true,
        uiScale = _preset(_p.getDouble('uiScale')),
        sidebarVisible = _p.getBool('sidebarVisible') ?? true,
        sidebarWidth = _p.getDouble('sidebarWidth') ?? 250;

  /// The only interface sizes offered in Preferences.
  static const presets = [0.8, 0.9, 1.0];
  static double _preset(double? v) => v != null && presets.contains(v) ? v : 0.9;

  final SharedPreferences _p;
  bool onboarded;
  String appearance;
  String strategy;
  bool sidebarVisible;
  bool autoCheckUpdates;
  /// Whole-interface zoom: one of the preset sizes offered in Preferences (0.8, 0.9, 1.0).
  double uiScale;
  double sidebarWidth;
  List<String> _excluded;

  List<String> get excluded => List.unmodifiable(_excluded);

  void finishOnboarding() {
    onboarded = true;
    _p.setBool('hasCompletedOnboarding', true);
    notifyListeners();
  }

  void setAppearance(String v) {
    appearance = v;
    _p.setString('appearance', v);
    notifyListeners();
  }

  void setStrategy(String v) {
    strategy = v;
    _p.setString('scanStrategy', v);
    notifyListeners();
  }

  void setUiScale(double v) {
    // Only the presets offered in Preferences are accepted.
    uiScale = _preset(v);
    _p.setDouble('uiScale', uiScale);
    notifyListeners();
  }

  void setAutoCheckUpdates(bool v) {
    autoCheckUpdates = v;
    _p.setBool('autoCheckUpdates', v);
    notifyListeners();
  }

  /// The last update version the user chose "Later" for.
  String? get dismissedUpdate => _p.getString('dismissedUpdateVersion');
  set dismissedUpdate(String? v) => v == null ? _p.remove('dismissedUpdateVersion') : _p.setString('dismissedUpdateVersion', v);

  /// Clears every saved preference (onboarding is shown again).
  Future<void> resetAll() async {
    await _p.clear();
    onboarded = false;
    appearance = 'system';
    strategy = 'everything';
    _excluded = [];
    sidebarVisible = true;
    sidebarWidth = 250;
    autoCheckUpdates = true;
    uiScale = 0.9;
    notifyListeners();
  }

  void setSidebarVisible(bool v) {
    sidebarVisible = v;
    _p.setBool('sidebarVisible', v);
    notifyListeners();
  }

  void setSidebarWidth(double v) {
    sidebarWidth = v.clamp(200.0, 380.0);
    _p.setDouble('sidebarWidth', sidebarWidth);
    notifyListeners();
  }

  /// Saved window geometry: width, height, x, y, maximized.
  List<double>? get windowGeometry {
    final w = _p.getStringList('windowGeometry');
    return w == null || w.length != 5 ? null : w.map(double.parse).toList();
  }

  void saveWindowGeometry(double w, double h, double x, double y, bool maximized) =>
      _p.setStringList('windowGeometry', ['$w', '$h', '$x', '$y', maximized ? '1' : '0']);

  void addExclusion(String path) {
    if (_excluded.contains(path)) return;
    _excluded = [..._excluded, path];
    _p.setStringList('excludedPaths', _excluded);
    notifyListeners();
  }

  void removeExclusion(String path) {
    _excluded = _excluded.where((e) => e != path).toList();
    _p.setStringList('excludedPaths', _excluded);
    notifyListeners();
  }

  bool isExcluded(String path) => _excluded.any((p) => path == p || path.startsWith('$p/'));
}
