import 'package:material_ui/material_ui.dart';
import '../widgets/floating_nav_bar.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'placeholder_page.dart';
import 'bahan_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _items = [
    NavItem(Icons.home_outlined, 'Beranda'),
    NavItem(Icons.shopping_basket_outlined, 'Bahan'),
    NavItem(Icons.menu_book_outlined, 'Menu'),
    NavItem(Icons.calendar_month_outlined, 'Rencana'),
    NavItem(Icons.person_outline, 'Akun'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onCreatePlan: () => setState(() => _index = 2)),
          const BahanScreen(),
          const PlaceholderPage(
              title: 'Menu', icon: Icons.menu_book_outlined),
          const PlaceholderPage(
              title: 'Rencana', icon: Icons.calendar_month_outlined),
          const AccountScreen(),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        items: _items,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}