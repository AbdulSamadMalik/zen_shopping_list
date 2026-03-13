import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/shopping_list.dart';
import '../utils/constants.dart';

class StorageService {
  static StorageService? _instance;
  late SharedPreferences _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    if (_instance == null) {
      _instance = StorageService._();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  Future<List<ShoppingList>> loadLists() async {
    final String? listsJson = _prefs.getString(AppConstants.storageKeyLists);
    if (listsJson == null) return [];

    final List<dynamic> decoded = jsonDecode(listsJson) as List<dynamic>;
    return decoded
        .map((json) => ShoppingList.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLists(List<ShoppingList> lists) async {
    final String encoded = jsonEncode(
      lists.map((list) => list.toJson()).toList(),
    );
    await _prefs.setString(AppConstants.storageKeyLists, encoded);
  }

  Future<String?> getCurrentListId() async {
    return _prefs.getString(AppConstants.storageKeyCurrentListId);
  }

  Future<void> setCurrentListId(String listId) async {
    await _prefs.setString(AppConstants.storageKeyCurrentListId, listId);
  }

  String? getThemeMode() {
    return _prefs.getString('theme_mode');
  }

  Future<void> setThemeMode(String mode) async {
    await _prefs.setString('theme_mode', mode);
  }

  int? getSeedColor() {
    return _prefs.getInt('seed_color');
  }

  Future<void> setSeedColor(int colorValue) async {
    await _prefs.setInt('seed_color', colorValue);
  }
}
