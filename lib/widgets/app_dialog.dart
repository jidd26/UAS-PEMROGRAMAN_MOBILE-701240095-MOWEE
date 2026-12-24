import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

Future<bool?> showConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  Color iconBg = AppColors.terakotaMuda,
  Color iconColor = AppColors.terakota,
  Color confirmColor = AppColors.terakota,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: const Color(0x8C3B2A20),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (ctx, _, _) => Center(
      child: Material(
        color: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.kapas,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.rotan, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: iconBg,
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.sogan, height: 1.4),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                          foregroundColor: AppColors.sogan,
                          side: const BorderSide(
                              color: AppColors.rotan, width: 1.5),
                        ),
                        // UBAH: teks tidak turun baris
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Batal', maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: confirmColor,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        // UBAH
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(confirmLabel, maxLines: 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    // UBAH: fade + membesar lembut
    transitionBuilder: (_, anim, _, child) {
      final fade = CurvedAnimation(parent: anim, curve: Curves.easeOut);
      final scale = CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(scale),
          child: child,
        ),
      );
    },
  );
}
