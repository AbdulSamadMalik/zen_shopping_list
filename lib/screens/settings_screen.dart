import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/material.dart';

import '../services/currency_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double value = 0;
  RangeValues range = const RangeValues(0, 100);
  int selectedIndex = 0;

  Currency? selectedCurrency;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    await loadCurrency();
  }

  Future<void> loadCurrency() async {
    final currency = await currencyService.loadCurrency();
    if (currency != null) {
      setState(() {
        selectedCurrency = currency;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Column(
        children: [
          ListTile(
            // leading: const Icon(Icons.currency_rupee_sharp),
            leading: selectedCurrency != null
                ? buildFlagWidget(selectedCurrency!, 25)
                : const Icon(Icons.currency_rupee),
            title: const Text('Default Currency'),
            subtitle: Text(selectedCurrency?.name ?? 'Select Currency'),
            // trailing: const Icon(Icons.arrow_forward_ios_outlined),
            trailing: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedCurrency?.symbol ?? '',
                    style: TextStyle(fontSize: 24),
                  ),
                  SizedBox(width: 28),
                  Icon(Icons.arrow_forward_ios_outlined),
                ],
              ),
            ),
            onTap: () => {
              showCurrencyListPage(
                context: context,
                showFlag: true,
                showCurrencyName: true,
                showCurrencyCode: true,
                onSelect: (Currency currency) async {
                  setState(() {
                    selectedCurrency = currency;
                  });

                  await currencyService.saveCurrency(currency);

                  debugPrint('Select currency: ${currency.flag}');
                },
              ),
            },
          ),

          // CurrencyListView,
        ],
      ),
    );
  }
}
