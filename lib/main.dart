import 'package:flutter/material.dart';
import 'screens/tdee_calculator.dart';
import 'screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'lang/app_strings.dart';

// App Entry Point
// Initializes app settings (like language) before running the app

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved preferences (language)

  final prefs = await SharedPreferences.getInstance();
  final lang = prefs.getString("lang") ?? "en";

  // Apply selected app language

  AppStrings.setLanguage(lang);

  // Launch the application

  runApp(MyApp());
}
// Root widget of the app
// مسؤول عن theme + routes + starting screen
// Responsible for theme, routes, and initial screen

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // App theme configuration
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primarySwatch: Colors.green,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      // App routes (navigation paths)
      routes: {"/tdee": (context) => const TDEECalculatorScreen()},

      // Initial screen (Login)
      home: const LoginScreen(),
    );
  }
}
