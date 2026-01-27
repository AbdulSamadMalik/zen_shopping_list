import 'dart:async';
import 'dart:convert';

import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/widgets.dart' show AsyncSnapshot;
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

class _CurrencyService {
  SharedPreferences? _prefs;

  // stream to listen to changes
  // final _currency = StreamController<Currency?>();

  // Stream<Currency?> get currencyStream => _currency.stream;

  final _subject = BehaviorSubject<Currency?>();

  Stream<Currency?> get currencyStream => _subject.stream;

  Future<SharedPreferences> getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();

    return _prefs!;
  }

  Future<Currency?> loadCurrency() async {
    final prefs = await getPrefs();
    final currencyJson = prefs.getString(AppConstants.storageKeyCurrency);
    if (currencyJson != null) {
      try {
        var loadedCurrency = Currency.from(json: jsonDecode(currencyJson));
        _subject.add(loadedCurrency);
        return loadedCurrency;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> saveCurrency(Currency currency) async {
    final prefs = await getPrefs();
    final currencyMap = currency.toJson();
    await prefs.setString(
      AppConstants.storageKeyCurrency,
      jsonEncode(currencyMap),
    );
    _subject.add(currency);
  }

  Future<void> dispose() async {
    _subject.close();
  }
}

final currencyService = _CurrencyService()..loadCurrency();

class CurrencyUIData {
  final Currency? currency;
  final String currencySymbol;
  final String currencySpace;

  CurrencyUIData({
    required this.currency,
    required this.currencySymbol,
    required this.currencySpace,
  });

  factory CurrencyUIData.fromCurrency(Currency? currency) {
    final currencySymbol = currency?.symbol ?? "";
    final currencySpace = currency?.spaceBetweenAmountAndSymbol == true
        ? " "
        : "";

    return CurrencyUIData(
      currency: currency,
      currencySymbol: currencySymbol,
      currencySpace: currencySpace,
    );
  }
}

CurrencyUIData getCurrencyUIData(AsyncSnapshot<Currency?> snapshot) {
  final currency = snapshot.data;

  return CurrencyUIData.fromCurrency(currency);
}
