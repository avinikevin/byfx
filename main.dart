import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Preferences.charger();
  runApp(const ByfxApp());
}

ThemeData _theme(Brightness luminosite) => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1F3A5F),
        brightness: luminosite,
      ),
    );

class ByfxApp extends StatelessWidget {
  const ByfxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: Preferences.theme,
      builder: (_, mode, __) => MaterialApp(
        title: 'BYFX',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: mode,
        home: const SplashScreen(),
      ),
    );
  }
}
