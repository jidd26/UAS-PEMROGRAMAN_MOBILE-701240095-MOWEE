import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static OutlineInputBorder _border(Color c, [double w = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.terakota).copyWith(
      primary: AppColors.terakota,
      onPrimary: Colors.white,
      secondary: AppColors.pandan,
      tertiary: AppColors.kunyit,
      surface: AppColors.kapas,
      onSurface: AppColors.kopi,
      error: AppColors.cabai,
      outline: AppColors.rotan,
    );
    final base = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: AppColors.kopi,
      displayColor: AppColors.kopi,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.kremGading,
      textTheme: base.copyWith(
        headlineLarge: GoogleFonts.fraunces(
            fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.kopi),
        headlineMedium: GoogleFonts.fraunces(
            fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.kopi),
        titleLarge: GoogleFonts.fraunces(
            fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.kopi),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.kapas,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: AppColors.sogan),
        prefixIconColor: AppColors.sogan,
        border: _border(AppColors.rotan),
        enabledBorder: _border(AppColors.rotan),
        focusedBorder: _border(AppColors.terakota, 2),
        errorBorder: _border(AppColors.cabai),
        focusedErrorBorder: _border(AppColors.cabai, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle:
              GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.terakota,
          textStyle:
              GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.kopi,
        contentTextStyle: GoogleFonts.nunito(color: AppColors.kapas),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}