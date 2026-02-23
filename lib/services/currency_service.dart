import 'dart:async';
import 'dart:convert';

import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/widgets.dart' show AsyncSnapshot, debugPrint;
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

final defaultCurrency = Currency.from(
  json: {
    "code": "USD",
    "name": "United States Dollar",
    "symbol": "\$",
    "number": 840,
    "flag": "USD",
    "decimal_digits": 2,
    "name_plural": "US dollars",
    "symbol_on_left": true,
    "decimal_separator": ".",
    "thousands_separator": ",",
    "space_between_amount_and_symbol": false,
  },
);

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
        debugPrint('Error loading currency: $e');
        return null;
      }
    }

    // no currency found, save default currency
    await saveCurrency(defaultCurrency);
    return defaultCurrency;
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
