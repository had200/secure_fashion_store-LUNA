import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'services/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.instance.loadPreferences();
  runApp(const FashionStoreApp());
}

class FashionStoreApp extends StatelessWidget {
  const FashionStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppPreferences.instance;

    return ListenableBuilder(
      listenable: config,
      builder: (context, _) {
        final seed = config.seedColor;

        return MaterialApp(
          title: 'Fashion Store',
          debugShowCheckedModeBanner: false,
          themeMode: config.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFFAF7F4),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.dark,
            ),
          ),
          // Afficher la connexion avant l'accès à l'application.
          home: const LoginScreen(),
        );
      },
    );
  }
}
