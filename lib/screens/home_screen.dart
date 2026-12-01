import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:shopping_list_flutter/models/shopping_list.dart';
import 'package:shopping_list_flutter/screens/settings_screen.dart';
import 'package:shopping_list_flutter/utils/theme.dart';

import 'history_screen.dart';
import 'list_screen.dart';

class HomeScreen extends StatefulWidget {
  final ShoppingList? currentShoppingList;

  const HomeScreen({super.key, this.currentShoppingList});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void switchToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const ListScreen(),
          HistoryScreen(onSwitchToCurrentList: () => switchToTab(0)),
          // Center(child: Text('Settings Page')),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: isDark(context)
            ? theme.colorScheme.surfaceContainerHigh
            : null,
        indicatorColor: theme.colorScheme.primaryContainer,
        overlayColor: WidgetStatePropertyAll(
          theme.colorScheme.primaryContainer,
        ),
        // labelTextStyle: ,
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            // icon: SvgIcon(SvgIcons.home_outlined),
            // selectedIcon: SvgIcon(SvgIcons.home_filled),
            icon: Icon(PhosphorIcons.listNumbers(PhosphorIconsStyle.bold)),
            selectedIcon: Icon(
              PhosphorIcons.listNumbers(PhosphorIconsStyle.bold),
            ),
            // label: 'Today\'s List',
            // label: 'Current List',
            label: 'Items List',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIcons.calendar(PhosphorIconsStyle.bold)),
            selectedIcon: Icon(PhosphorIcons.calendar(PhosphorIconsStyle.bold)),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIcons.gearFine(PhosphorIconsStyle.bold)),
            selectedIcon: Icon(PhosphorIcons.gearFine(PhosphorIconsStyle.bold)),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
