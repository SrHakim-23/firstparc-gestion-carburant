import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        primaryColor: const Color(0xFF1E40AF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E40AF),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      );
}

