import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/haptic_service.dart';
import 'services/list_service.dart';
import 'services/storage_service.dart';
import 'services/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.getInstance();
  final listService = ListService(storage);
  final themeService = ThemeService(storage);
  await Future.wait([listService.initialize(), HapticService.initialize()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: listService),
        ChangeNotifierProvider.value(value: themeService),
      ],
      child: const ShoppingListApp(),
    ),
  );
}
