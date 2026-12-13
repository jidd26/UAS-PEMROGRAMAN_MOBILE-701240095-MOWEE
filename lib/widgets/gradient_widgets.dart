import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class RingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color.fromRGBO(255, 255, 255, 0.15);
    canvas.drawCircle(Offset(size.width - 50, 30), 70, p);
    canvas.drawCircle(Offset(size.width - 50, 30), 105, p);
    canvas.drawCircle(Offset(40, size.height - 20), 60, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GradientHeader extends StatelessWidget {
  final double height;
  final Widget child;
  final Gradient gradient;

  const GradientHeader({
    super.key,
    required this.height,
    required this.child,
    this.gradient = AppColors.headerGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: RingsPainter())),
          child,
        ],
      ),
    );
  }
}