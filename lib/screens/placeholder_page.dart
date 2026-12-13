import 'package:material_ui/material_ui.dart';
import '../widgets/empty_state.dart';

class PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;
  const PlaceholderPage({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: EmptyState(
        icon: icon,
        title: 'Halaman $title',
        subtitle: 'Segera hadir',
      ),
    );
  }
}