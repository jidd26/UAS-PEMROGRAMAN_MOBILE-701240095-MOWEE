import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'geser_transition.dart'; // NEW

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
    final base = GoogleFonts.quicksandTextTheme() /* UBAH: font lebih soft */.apply(
      bodyColor: AppColors.kopi,
      displayColor: AppColors.kopi,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.kremGading,
      textTheme: base.copyWith(
        headlineLarge: GoogleFonts.quicksand(
            fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.kopi),
        headlineMedium: GoogleFonts.quicksand(
            fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.kopi),
        titleLarge: GoogleFonts.quicksand(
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
      // NEW: transisi halus antar halaman
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: GeserTransition() /* UBAH */,
        },
      ),
      // NEW: tombol garis, padding diperkecil biar teks muat
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 16), // NEW
          shape: const StadiumBorder(),
          textStyle:
              GoogleFonts.quicksand(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.terakota,
          textStyle:
              GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.kopi,
        contentTextStyle: GoogleFonts.quicksand(color: AppColors.kapas),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}