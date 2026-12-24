import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/gradient_widgets.dart';
import 'home_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2600), _next);
  }

  void _next() {
    if (!mounted) return;
    final loggedIn = context.read<AuthProvider>().isLoggedIn;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 1000),
    pageBuilder: (_, _, _) =>
    loggedIn ? const HomeShell() : const LoginScreen(),
transitionsBuilder: (_, anim, _, child) =>
    FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
        child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // UBAH: logo muncul dulu, teks menyusul
    final curved = CurvedAnimation(
        parent: _c, curve: const Interval(0, 0.7, curve: Curves.easeOutCubic));
    final fade = CurvedAnimation(
        parent: _c, curve: const Interval(0, 0.6, curve: Curves.easeOut));
    final teks = CurvedAnimation(
        parent: _c, curve: const Interval(0.35, 1, curve: Curves.easeOut));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: RingsPainter())),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween(begin: 0.88, end: 1.0).animate(curved),
                    child: FadeTransition(
                        opacity: fade, child: const Hero(
                            tag: 'logo', child: LogoBadge(size: 220))),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: teks,
                    child: Text('Mowee',
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(color: Colors.white, fontSize: 46)),
                  ),
                  const SizedBox(height: 6),
                  FadeTransition(
                    opacity: teks,
                    child: const Text(
                      'Menu seminggu, dompet tenang',
                      style: TextStyle(
                          color: Color(0xFFFFF1DC),
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              bottom: 56,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}