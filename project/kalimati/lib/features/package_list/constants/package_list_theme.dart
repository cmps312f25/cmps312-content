import 'package:flutter/material.dart';

/// Theme constants for Package List screen
class PackageListTheme {
  // Colors
  static const Color background = Color(0xFFFAF8F4);
  static final Color primaryGreen = Colors.green.shade600;
  static final Color lightGreen = Colors.green.shade100;
  static final Color railBackground = Colors.green.shade50;
  static const Color textBlack = Colors.black87;

  // Gradients
  static const List<Color> appBarGradient = [
    Color(0xFF2E7D32),
    Color(0xFF43A047),
  ];

  // Breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double railBreakpoint = 800.0;

  // Private constructor
  PackageListTheme._();
}

