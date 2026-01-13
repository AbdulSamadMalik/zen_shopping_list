import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/list_service.dart';

class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    final fabTheme = FloatingActionButtonThemeData(
      extendedTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      iconSize: 40,
    );

    return MaterialApp(
      title: 'Shopping List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        floatingActionButtonTheme: fabTheme,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        floatingActionButtonTheme: fabTheme,
      ),
      themeMode: ThemeMode.system,
      home: Consumer<ListService>(
        builder: (context, listService, _) {
          if (listService.currentList == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const HomeScreen();
        },
      ),
    );
  }
}
