import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  double _textScale = 1.0;
  bool _highContrast = false;

  ThemeMode get mode => _mode;
  double get textScale => _textScale;
  bool get highContrast => _highContrast;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _mode = switch (prefs.getString('theme_mode')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _textScale = prefs.getDouble('text_scale') ?? 1.0;
    _highContrast = prefs.getBool('high_contrast') ?? false;
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    await _write((prefs) => prefs.setString('theme_mode', mode.name));
  }

  Future<void> setTextScale(double scale) async {
    _textScale = scale;
    await _write((prefs) => prefs.setDouble('text_scale', scale));
  }

  Future<void> setHighContrast(bool value) async {
    _highContrast = value;
    await _write((prefs) => prefs.setBool('high_contrast', value));
  }

  Future<void> _write(Future<void> Function(SharedPreferences) save) async {
    final prefs = await SharedPreferences.getInstance();
    await save(prefs);
    notifyListeners();
  }
}
