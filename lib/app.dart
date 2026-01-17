import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopping_list_flutter/theme.dart';

import 'screens/home_screen.dart';
import 'services/list_service.dart';

class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    // final textTheme = GoogleFonts.manropeTextTheme();
    // final fontFamily = GoogleFonts.manrope().fontFamily;
    final defaultFontFamily = GoogleFonts.inter().fontFamily;
    // final defaultFontFamily = GoogleFonts.sacramento().fontFamily;
    // Typography.englishLike2021;

    final fabTheme = FloatingActionButtonThemeData(
      extendedTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: defaultFontFamily,
      ),
      iconSize: 40,
    );

    final navTheme = NavigationBarThemeData(
      // indicatorColor: Colors.green,
      // height: 90,
      labelTextStyle: WidgetStateProperty.all<TextStyle>(
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: defaultFontFamily,
          height: 1.7,
        ),
      ),
    );

    InputDecorationTheme inputTheme(Brightness brightness) {
      bool isDark = brightness == Brightness.dark;

      return InputDecorationTheme(
        // border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        // filled: true,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            width: 1.5,
            color: isDark ? primaryColor.shade300 : primaryColor.shade900,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            width: 1,
            color: isDark ? Colors.grey.shade600 : Colors.grey,
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Zen Shopping List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        floatingActionButtonTheme: fabTheme,
        fontFamily: defaultFontFamily,
        navigationBarTheme: navTheme,
        inputDecorationTheme: inputTheme(Brightness.light),
        // scaffoldBackgroundColor: primaryColor.shade300.withValues(alpha: 0.1),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        floatingActionButtonTheme: fabTheme,
        fontFamily: defaultFontFamily,
        navigationBarTheme: navTheme,
        inputDecorationTheme: inputTheme(Brightness.dark),
      ),
      themeMode: ThemeMode.system,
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
