import 'package:flutter/foundation.dart';

import '../models/shopping_item.dart';
import '../models/shopping_list.dart';
import '../utils/date_utils.dart' as date_utils;
import 'storage_service.dart';

class ListService extends ChangeNotifier {
  final StorageService _storage;
  List<ShoppingList> _lists = [];
  ShoppingList? _currentList;

  ListService(this._storage);

  ShoppingList? get currentList => _currentList;
  List<ShoppingList> get allLists => List.unmodifiable(_lists);

  Future<void> initialize() async {
    _lists = await _storage.loadLists();

    // final String? savedListId = await _storage.getCurrentListId();
    final String? savedListId = null;

    if (savedListId != null) {
      _currentList = _lists.firstWhere(
        (list) => list.id == savedListId,
        orElse: () => _createTodayList(),
      );
    } else {
      _currentList = _findOrCreateTodayList();
    }

    await _persist();
    notifyListeners();

    debugPrint('ListService initialized');
  }

  ShoppingList _findOrCreateTodayList() {
    final today = DateTime.now();
    final existingList = _lists.firstWhere(
      (list) => date_utils.DateUtils.isSameDay(list.createdAt, today),
      orElse: () => _createTodayList(),
    );
    return existingList;
  }

  ShoppingList _createTodayList() {
    final newList = ShoppingList(
      id: date_utils.DateUtils.generateListId(),
      name: date_utils.DateUtils.getTodayListName(),
      createdAt: DateTime.now(),
    );
    _lists.add(newList);
    return newList;
  }

  Future<void> addItem(ShoppingItem item) async {
    if (_currentList == null) return;

    final updatedItems = [..._currentList!.items, item];
    _currentList = _currentList!.copyWith(items: updatedItems);
    _updateListInCollection(_currentList!);
    await _persist();
    notifyListeners();
  }

  Future<void> updateItem(ShoppingItem item) async {
    if (_currentList == null) {
      debugPrint('current list is null');
      return;
    }

    final updatedItems = _currentList!.items.map((i) {
      return i.id == item.id ? item : i;
    }).toList();

    _currentList = _currentList!.copyWith(items: updatedItems);
    _updateListInCollection(_currentList!);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteItem(String itemId) async {
    if (_currentList == null) return;

    final updatedItems = _currentList!.items
        .where((i) => i.id != itemId)
        .toList();
    _currentList = _currentList!.copyWith(items: updatedItems);
    _updateListInCollection(_currentList!);
    await _persist();
    notifyListeners();
  }

  Future<void> toggleItemInCart(String itemId) async {
    if (_currentList == null) return;

    final updatedItems = _currentList!.items.map((item) {
      return item.id == itemId ? item.copyWith(isInCart: !item.isInCart) : item;
    }).toList();

    _currentList = _currentList!.copyWith(items: updatedItems);
    _updateListInCollection(_currentList!);
    await _persist();
    notifyListeners();
  }

  Future<void> renameCurrentList(String newName) async {
    if (_currentList == null) return;

    _currentList = _currentList!.copyWith(name: newName);
    _updateListInCollection(_currentList!);
    await _persist();
    notifyListeners();
  }

  Future<void> switchToList(String listId) async {
    final list = _lists.firstWhere((l) => l.id == listId);
    _currentList = list;
    await _storage.setCurrentListId(listId);
    notifyListeners();
  }

  void _updateListInCollection(ShoppingList updatedList) {
    final index = _lists.indexWhere((l) => l.id == updatedList.id);
    if (index != -1) {
      _lists[index] = updatedList;
    }
  }

  Future<void> _persist() async {
    await _storage.saveLists(_lists);
    if (_currentList != null) {
      await _storage.setCurrentListId(_currentList!.id);
    }
  }
}
