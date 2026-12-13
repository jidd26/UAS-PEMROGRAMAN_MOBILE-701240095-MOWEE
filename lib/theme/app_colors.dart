import 'package:material_ui/material_ui.dart';

class AppColors {
  static const terakota = Color(0xFFB85C38);
  static const terakotaMuda = Color(0xFFF6DDD0);
  static const pandan = Color(0xFF5E7C4A);
  static const pandanMuda = Color(0xFFDDE6D0);
  static const kunyit = Color(0xFFE3A93B);
  static const kremGading = Color(0xFFFBF3E4);
  static const kapas = Color(0xFFFFF9EF);
  static const pasir = Color(0xFFEADBC0);
  static const kopi = Color(0xFF3B2A20);
  static const sogan = Color(0xFF7A5B45);
  static const rotan = Color(0xFFC9B08F);
  static const cabai = Color(0xFFC0392B);
  static const indigo = Color(0xFF3F5B7A);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9E4A2A), Color(0xFFC8683C), kunyit],
  );
  static const splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF6E3219), terakota, kunyit],
    stops: [0, 0.55, 1],
  );
}