import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/currency_service.dart';
import '../services/theme_service.dart';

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

  static const List<Color> _themeColors = [
    Colors.deepPurple,
    Colors.blue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.orange,
    Colors.deepOrange,
    Colors.red,
    Colors.pink,
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('App Theme Mode'),
            subtitle: const Text('Select your preferred theme mode'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Consumer<ThemeService>(
              builder: (context, themeService, child) {
                return SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.settings_system_daydream),
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {themeService.themeMode},
                  onSelectionChanged: (Set<ThemeMode> newSelection) {
                    vibrateForSettingChange();
                    themeService.setThemeMode(newSelection.first);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.color_lens),
            title: const Text('App Color'),
            subtitle: const Text('Choose a primary color'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Consumer<ThemeService>(
              builder: (context, themeService, child) {
                return SizedBox(
                  height: 60,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _themeColors.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final color = _themeColors[index];
                      final isSelected =
                          themeService.seedColor.toARGB32() == color.toARGB32();
                      return GestureDetector(
                        onTap: () {
                          themeService.setSeedColor(color);
                          vibrateForSettingChange();
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            // border: Border.all(
                            // color: isSelected
                            //     ? theme.brightness == Brightness.dark
                            //           ? theme.colorScheme.onSurface
                            //           : theme.colorScheme.primary
                            //     : Colors.transparent,
                            // width: isSelected ? 3 : 0,
                            // ),
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check,
                                  size: 28,
                                  color: color.computeLuminance() > 0.5
                                      ? Colors.black
                                      : Colors.white,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 20),
            // leading: const Icon(Icons.currency_rupee_sharp),
            leading: selectedCurrency != null
                ? buildFlagWidget(selectedCurrency!, 30)
                : const Icon(Icons.currency_rupee),
            title: Text(
              selectedCurrency == null ? 'Select Currency' : 'Currency',
            ),
            subtitle: Text(
              selectedCurrency == null
                  ? 'Select your preferred currency'
                  : '${selectedCurrency?.name ?? ''} (${selectedCurrency?.code ?? ''})',
            ),
            // trailing: const Icon(Icons.arrow_forward_ios_outlined),
            trailing: Icon(
              Icons.arrow_forward_ios_outlined,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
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
        ],
      ),
    );
  }
}

void vibrateForSettingChange() {
  HapticFeedback.selectionClick();
}
