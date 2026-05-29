import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/storage_repository.dart';
import 'presentation/screens/splash_screen.dart';
import 'providers/game_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/stats_provider.dart';

class MindGridApp extends StatelessWidget {
  const MindGridApp({super.key, required this.storage});

  final StorageRepository storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageRepository>.value(value: storage),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(create: (_) => StatsProvider(storage)),
        ChangeNotifierProvider(create: (_) => GameProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (_, settings, __) {
          return MaterialApp(
            title: 'MindGrid',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
