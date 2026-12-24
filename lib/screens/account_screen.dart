import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/app_dialog.dart';
import '../widgets/gradient_widgets.dart';
import 'login_screen.dart';
import '../screens/pengaturan_screen.dart';
import 'profil_screen.dart'; // NEW
import 'riwayat_screen.dart'; // NEW

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      icon: Icons.logout,
      title: 'Keluar dari akun?',
      message: 'Kamu perlu masuk lagi untuk melihat rencana menumu.',
      confirmLabel: 'Keluar',
    );
    if (ok != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final t = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        Stack(
          children: [
            GradientHeader(
              height: 250,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(auth.name,
                          style:
                              t.headlineLarge?.copyWith(color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(auth.email,
                          style: const TextStyle(
                              color: AppColors.terakotaMuda,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 216, 24, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.kapas,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.rotan, width: 1.5),
                ),
                child: Column(
                  children: [
                    _MenuRow(
                      icon: Icons.person_outline,
                      color: AppColors.terakota,
                      bg: AppColors.terakotaMuda,
                      title: 'Profil',
                      subtitle: 'Ubah nama, email, kata sandi',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ProfilScreen()),
                      ),
                    ),
                    _MenuRow(
                      icon: Icons.history,
                      color: AppColors.pandan,
                      bg: AppColors.pandanMuda,
                      title: 'Riwayat',
                      subtitle: 'Rencana yang pernah disimpan',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RiwayatScreen()),
                      ),
                    ),
                    _MenuRow(
                      icon: Icons.tune,
                      color: AppColors.indigo,
                      bg: const Color(0xFFDCE5EF),
                      title: 'Pengaturan',
                      subtitle: 'Pengingat dan notifikasi',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const PengaturanScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
          child: Material(
            color: const Color(0xFFF6D5D0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.cabai, width: 1.5),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _logout(context),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.cabai),
                    SizedBox(width: 14),
                    Text('Keluar',
                        style: TextStyle(
                            color: AppColors.cabai,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text('Mowee v1.0.0',
              style: TextStyle(
                  color: AppColors.sogan,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
                radius: 20,
                backgroundColor: bg,
                child: Icon(icon, color: color, size: 20)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  Text(subtitle,
                      style: const TextStyle(
                          color: AppColors.sogan, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.sogan),
          ],
        ),
      ),
    );
  }
}