import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/list_service.dart';
import 'services/theme_service.dart';

class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    final defaultFontFamily = GoogleFonts.inter().fontFamily;

    final fabTheme = FloatingActionButtonThemeData(
      extendedTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: defaultFontFamily,
      ),
      iconSize: 40,
    );

    final navTheme = NavigationBarThemeData(
      labelTextStyle: WidgetStateProperty.all<TextStyle>(
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: defaultFontFamily,
          height: 1.7,
        ),
      ),
    );

    InputDecorationTheme inputTheme(ColorScheme colorScheme) {
      return InputDecorationTheme(
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(width: 1.5, color: colorScheme.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            width: 1,
            color: colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    final themeService = context.watch<ThemeService>();
    final seedColor = themeService.seedColor;

    final lightColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );

    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'Zen Shopping List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        visualDensity: VisualDensity.standard,
        colorScheme: lightColorScheme,
        useMaterial3: true,
        floatingActionButtonTheme: fabTheme,
        fontFamily: defaultFontFamily,
        navigationBarTheme: navTheme,
        inputDecorationTheme: inputTheme(lightColorScheme),
        scaffoldBackgroundColor: lightColorScheme.surface,
      ),
      darkTheme: ThemeData(
        visualDensity: VisualDensity.standard,
        colorScheme: darkColorScheme,
        useMaterial3: true,
        floatingActionButtonTheme: fabTheme,
        fontFamily: defaultFontFamily,
        navigationBarTheme: navTheme,
        inputDecorationTheme: inputTheme(darkColorScheme),
        scaffoldBackgroundColor: darkColorScheme.surface,
      ),
      themeMode: context.watch<ThemeService>().themeMode,
      home: Consumer<ListService>(
        builder: (context, listService, _) {
          if (listService.currentList == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return HomeScreen(currentShoppingList: listService.currentList);
        },
      ),
    );
  }
}
