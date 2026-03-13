import 'package:flutter/material.dart';

import 'storage_service.dart';

class ThemeService extends ChangeNotifier {
  final StorageService _storage;
  late ThemeMode _themeMode;

  ThemeService(this._storage) {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  void _loadTheme() {
    final mode = _storage.getThemeMode();
    _themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == mode,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.setThemeMode(mode.name);
  }
}
