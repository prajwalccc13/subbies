import 'package:flutter/material.dart';
import 'package:subbies/data/settings_repository.dart';


class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;

  ThemeMode _themeMode = ThemeMode.system;
  bool _disposed = false;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    try {
      _themeMode = await _repository.loadThemeMode();
    } catch (error) {
      debugPrint('Could not load settings: $error');
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    if (!_disposed) notifyListeners();
    try {
      await _repository.saveThemeMode(mode);
    } catch (error) {
      debugPrint('Could not save theme: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}


