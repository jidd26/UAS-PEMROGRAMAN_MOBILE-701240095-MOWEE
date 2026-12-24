// NEW: item turun tipis sambil fade, bergantian sesuai urutan.
import 'package:material_ui/material_ui.dart';

class Muncul extends StatefulWidget {
  final Widget child;
  final int urutan;
  final double jarak;
  final bool pudar;
  const Muncul(
      {super.key,
      required this.child,
      this.urutan = 0,
      this.jarak = 18,
      this.pudar = true});

  @override
  State<Muncul> createState() => _MunculState();
}

class _MunculState extends State<Muncul> with SingleTickerProviderStateMixin {
  late final int _jeda = widget.urutan.clamp(0, 6) * 70;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 380 + _jeda),
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Interval(_jeda / (380 + _jeda), 1, curve: Curves.easeOutCubic),
  );
  bool _aktif = false;

  // Diputar ulang setiap kali tabnya dibuka.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final aktif = TickerMode.valuesOf(context).enabled;
    if (aktif && !_aktif) _c.forward(from: 0);
    _aktif = aktif;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (_, child) => Opacity(
          opacity: widget.pudar ? _a.value : 1,
          child: Transform.translate(
            offset: Offset(0, -widget.jarak * (1 - _a.value)),
            child: child,
          ),
        ),
      );
}
