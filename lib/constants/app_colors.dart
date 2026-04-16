import 'package:flutter/material.dart';

/// AppColors holds all the main color constants used across the app.
/// This helps keep the UI consistent and makes it easy to change the theme later.
class AppColors {
  /// Primary brand color (main green used in buttons, app bar, etc.)
  static const Color primaryGreen = Color(0xFF4CAF50);

  /// Light green used for backgrounds, cards, and highlights
  static const Color lightGreen = Color(0xFFC8E6C9);

  /// Dark green used for emphasis text and strong accents
  static const Color darkGreen = Color(0xFF1B5E20);

  /// Pure white color for backgrounds and text contrast
  static const Color white = Colors.white;

  /// Standard grey color for disabled text and secondary UI elements
  static const Color grey = Colors.grey;

  /// Red color used for delete actions and errors
  static const Color red = Colors.red;

  /// Light black shade used mainly for shadows (not full black UI)
  static const Color black = Colors.black12; //for shadow
  /// Orange color used for warnings or highlights
  static const Color orange = Colors.orange;

  /// Purple color used for special accents or categories
  static const Color purple = Colors.purple;
}
