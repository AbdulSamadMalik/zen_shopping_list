import 'package:flutter/material.dart';

import 'storage_service.dart';

class ThemeService extends ChangeNotifier {
  final StorageService _storage;
  late ThemeMode _themeMode;
  late Color _seedColor;

  ThemeService(this._storage) {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;
  Color get seedColor => _seedColor;

  void _loadTheme() {
    final mode = _storage.getThemeMode();
    _themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == mode,
      orElse: () => ThemeMode.system,
    );

    final colorValue = _storage.getSeedColor();
    _seedColor = colorValue != null ? Color(colorValue) : Colors.deepPurple;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.setThemeMode(mode.name);
  }

  Future<void> setSeedColor(Color color) async {
    if (_seedColor == color) return;
    _seedColor = color;
    notifyListeners();
    await _storage.setSeedColor(color.toARGB32());
  }
}
