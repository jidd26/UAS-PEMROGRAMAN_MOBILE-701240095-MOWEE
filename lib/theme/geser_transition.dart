// NEW: halaman baru masuk dari kanan sambil fade.
import 'package:material_ui/material_ui.dart';

class GeserTransition extends PageTransitionsBuilder {
  const GeserTransition();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 420);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final masuk = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final keluar = CurvedAnimation(
        parent: secondaryAnimation, curve: Curves.easeOutCubic);
    return SlideTransition(
      position: Tween(begin: Offset.zero, end: const Offset(-0.2, 0))
          .animate(keluar),
      child: SlideTransition(
        position:
            Tween(begin: const Offset(0.3, 0), end: Offset.zero).animate(masuk),
        child: FadeTransition(opacity: masuk, child: child),
      ),
    );
  }
}
