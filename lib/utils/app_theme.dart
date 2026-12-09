import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Work Sans y Archivo Black se incluyen en el APK: no dependen de Internet.
ThemeData modaPlusTheme() {
  const ink = AppColors.textDark;
  const line = Color(0xFFDCE4E1);
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'WorkSans',
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF286446),
      onPrimary: Colors.white,
      secondary: AppColors.acid,
      onSecondary: ink,
      surface: Colors.white,
      onSurface: ink,
      error: Color(0xFFB42318),
      outline: Color(0xFFB9C6CC),
    ),
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: Colors.white,
    textTheme: base.textTheme.copyWith(
      displayLarge: const TextStyle(
        fontFamily: 'ArchivoBlack',
        fontSize: 44,
        height: 1.02,
        letterSpacing: -1.8,
        color: ink,
      ),
      headlineLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 32,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.1,
        color: ink,
      ),
      headlineMedium: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 28,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -.8,
        color: ink,
      ),
      headlineSmall: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -.5,
        color: ink,
      ),
      titleLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 16,
        height: 1.5,
        color: ink,
      ),
      bodyMedium: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 15,
        height: 1.5,
        color: ink,
      ),
      bodySmall: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 13,
        height: 1.45,
        color: Color(0xFF526174),
      ),
      labelLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: border(line),
      enabledBorder: border(const Color(0xFFB9C6CC)),
      focusedBorder: border(const Color(0xFF286446), 2),
      errorBorder: border(const Color(0xFFB42318)),
      errorMaxLines: 3,
      hintStyle: const TextStyle(color: Color(0xFF78867E), fontSize: 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: 'WorkSans',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        foregroundColor: ink,
        side: const BorderSide(color: Color(0xFFB9C6CC)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: const Color(0xFF286446),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFDEF5E7),
      side: const BorderSide(color: line),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
    ),
    dividerColor: line,
    dividerTheme: const DividerThemeData(color: line, thickness: 1),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFDFF4E8),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'WorkSans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      showDragHandle: true,
    ),
  );
}

/// Tema más cálido y amigable para la vista de cliente (usuario).
ThemeData clientTheme() {
  const ink = AppColors.clientTextDark;
  const muted = AppColors.clientTextMuted;
  const line = AppColors.clientCardBorder;
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'WorkSans',
    colorScheme: const ColorScheme.light(
      primary: AppColors.clientPrimary,
      onPrimary: Colors.white,
      secondary: AppColors.clientWarning,
      onSecondary: ink,
      surface: Colors.white,
      onSurface: ink,
      error: AppColors.clientError,
      outline: line,
    ),
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.clientBg,
    canvasColor: Colors.white,
    textTheme: base.textTheme.copyWith(
      displayLarge: const TextStyle(
        fontFamily: 'ArchivoBlack',
        fontSize: 40,
        height: 1.05,
        letterSpacing: -1.5,
        color: ink,
      ),
      headlineLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 30,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      headlineMedium: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 26,
        height: 1.15,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      headlineSmall: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      titleLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 15,
        height: 1.5,
        color: ink,
      ),
      bodyMedium: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 14,
        height: 1.5,
        color: ink,
      ),
      bodySmall: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 12,
        height: 1.45,
        color: muted,
      ),
      labelLarge: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: AppColors.clientCard,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(line),
      enabledBorder: border(const Color(0xFFE7D5B5)),
      focusedBorder: border(AppColors.clientPrimary, 2),
      errorBorder: border(AppColors.clientError),
      errorMaxLines: 3,
      hintStyle: const TextStyle(color: Color(0xFF9C662E), fontSize: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.clientPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'WorkSans',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        foregroundColor: AppColors.clientPrimary,
        side: const BorderSide(color: AppColors.clientPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: AppColors.clientPrimaryDark,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.clientPrimary.withValues(alpha: 0.12),
      side: const BorderSide(color: line),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
    ),
    dividerColor: line,
    dividerTheme: const DividerThemeData(color: line, thickness: 1),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.clientPrimary,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'WorkSans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      showDragHandle: true,
    ),
  );
}
