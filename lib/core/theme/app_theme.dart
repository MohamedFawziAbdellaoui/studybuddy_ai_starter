import 'package:flutter/material.dart';

/// Application Material 3 theme configuration.
abstract final class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
    );
  }
}
