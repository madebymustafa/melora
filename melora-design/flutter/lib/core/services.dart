import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'player_controller.dart';
import 'repository.dart';

/// Process-wide shared services. Screens read them directly:
///
/// ```dart
/// final book = AppServices.repo.book('book-dune');
/// AppServices.player.play(book);
/// ```
class AppServices {
  static final repo = MockRepository();
  static final player = PlayerController();
  static final settings = AppSettings();

  static Future<void> init() async {
    await settings.load();
    await repo.load();
    await PlayerController.configure();
  }
}

/// Persistent user settings (shared_preferences), observable by the UI.
class AppSettings extends ChangeNotifier {
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// "system", "dark" or "light".
  String get appearance => _prefs?.getString('appearance') ?? 'system';
  set appearance(String v) {
    _prefs?.setString('appearance', v);
    notifyListeners();
  }

  ThemeMode get themeMode => switch (appearance) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
    _ => ThemeMode.system,
  };

  bool get hasSeenWalkthrough => getBool('hasSeenWalkthrough');
  set hasSeenWalkthrough(bool v) => setBool('hasSeenWalkthrough', v);
  bool get isSignedIn => getBool('isSignedIn');
  set isSignedIn(bool v) => setBool('isSignedIn', v);
  bool get hasPersonalized => getBool('hasPersonalized');
  set hasPersonalized(bool v) => setBool('hasPersonalized', v);

  /// Text size preference, 0…1 (0.25 = default). Applied as a text scaler.
  double get textSize => getDouble('preferences.textSize', 0.25);
  set textSize(double v) => setDouble('preferences.textSize', v);
  double get textScale => 0.85 + textSize * 0.6;

  // Generic typed access for feature settings (keys match the other platform versions of the kit).
  bool getBool(String key, [bool fallback = false]) => _prefs?.getBool(key) ?? fallback;
  void setBool(String key, bool v) {
    _prefs?.setBool(key, v);
    notifyListeners();
  }

  double getDouble(String key, [double fallback = 0]) => _prefs?.getDouble(key) ?? fallback;
  void setDouble(String key, double v) {
    _prefs?.setDouble(key, v);
    notifyListeners();
  }

  int getInt(String key, [int fallback = 0]) => _prefs?.getInt(key) ?? fallback;
  void setInt(String key, int v) {
    _prefs?.setInt(key, v);
    notifyListeners();
  }

  String getString(String key, [String fallback = '']) => _prefs?.getString(key) ?? fallback;
  void setString(String key, String v) {
    _prefs?.setString(key, v);
    notifyListeners();
  }
}
