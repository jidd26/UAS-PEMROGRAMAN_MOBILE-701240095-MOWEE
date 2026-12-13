import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class LogoBadge extends StatelessWidget {
  final double size;
  const LogoBadge({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
          shape: BoxShape.circle, color: AppColors.kapas),
      child: ClipOval(
        child: Image.asset('assets/icon/icon.png', fit: BoxFit.cover),
      ),
    );
  }
}

class AuthCard extends StatelessWidget {
  final Widget child;
  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.rotan, width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A3B2A20), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}