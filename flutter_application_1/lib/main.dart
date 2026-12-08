import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/pages/main_menu.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';

import 'firebase_options.dart';

// async so Firebase finishes starting before the app builds
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //Builds the main app widget
    //Fonts: Geronide Regular, Campground, Jimmy Script, Sanchez
    //Colors: #1d1abc, #ee5033, #ffb809, #f8a9a4, #eae9e2, #000000, #627d4e, #63a6f2
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      brightness: MediaQuery.platformBrightnessOf(context),
      seedColor: Color(0xFF1d1abc),
      primary: Color(0xFF63a6f2),
      onPrimary: Color(0xFF1d1abc),
      secondary: Color(0xFFffb809),
      onSecondary: Color(0xFFee5033),
      tertiary: Color(0xFFeae9a2),
      onTertiary: Color(0xFF627d4e),
      error: Color(0xFFf8a984),
      onError: Color(0xFFee5033),
    );
    final TextTheme textTheme = Theme.of(context).textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontFamily: 'Sanchez',
        fontSize: 38,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: const TextStyle(
        fontFamily: 'Geronide',
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
      headlineSmall: const TextStyle(
        fontFamily: 'CampgroundFreeDemo',
        fontSize: 24,
      ),
      bodyLarge: const TextStyle(fontFamily: 'Geronide', fontSize: 18),
      bodyMedium: const TextStyle(fontFamily: 'Sanchez', fontSize: 16),
      bodySmall: const TextStyle(fontFamily: 'Sanchez', fontSize: 15),
      labelLarge: const TextStyle(fontFamily: 'Sanchez', fontSize: 18),
      labelMedium: const TextStyle(fontFamily: 'Sanchez', fontSize: 16),
      labelSmall: const TextStyle(fontFamily: 'Sanchez', fontSize: 15),
    );
    return AuthScope(   // changed this to handle the login stuff.
      service: AuthService(),
      child: MaterialApp(
        title: 'Conway Art Walk!',
        theme: ThemeData(
          colorScheme: colorScheme,
          textTheme: textTheme, 
          useMaterial3: true,
        ),
        home: const MainMenu(),
      ),
    );
  }
}
