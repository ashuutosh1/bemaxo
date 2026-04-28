import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme       => Theme.of(this);
  ColorScheme get colors    => Theme.of(this).colorScheme;
  TextTheme get textTheme   => Theme.of(this).textTheme;
  Size get screenSize       => MediaQuery.of(this).size;
  double get screenWidth    => MediaQuery.of(this).size.width;
  double get screenHeight   => MediaQuery.of(this).size.height;
  bool get isDark           => Theme.of(this).brightness == Brightness.dark;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : colors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}