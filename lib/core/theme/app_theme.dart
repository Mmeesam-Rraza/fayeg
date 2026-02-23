import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_constants.dart';

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(AppConstants.primaryColorHex),
      brightness: Brightness.light,
    );
    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      appBarTheme: base.appBarTheme.copyWith(
        centerTitle: true,
        backgroundColor: base.colorScheme.surface,
        surfaceTintColor: base.colorScheme.surface,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: base.colorScheme.surface,
        surfaceTintColor: base.colorScheme.surface,
        elevation: 1,
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(AppConstants.primaryColorHex),
      brightness: Brightness.dark,
    );
    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      appBarTheme: base.appBarTheme.copyWith(
        centerTitle: true,
        backgroundColor: base.colorScheme.surface,
        surfaceTintColor: base.colorScheme.surface,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: base.colorScheme.surface,
        surfaceTintColor: base.colorScheme.surface,
        elevation: 1,
      ),
    );
  }
}
