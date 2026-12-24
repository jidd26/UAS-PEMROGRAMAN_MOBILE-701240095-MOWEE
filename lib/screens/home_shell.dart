import 'package:material_ui/material_ui.dart';
import '../widgets/fade_indexed_stack.dart'; // NEW
import '../widgets/floating_nav_bar.dart';
import '../widgets/reminder_sync.dart';
import 'account_screen.dart';
import 'bahan_screen.dart';
import 'budget_screen.dart';
import 'home_screen.dart';
import 'menu_screen.dart';
import 'rencana_screen.dart';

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

  void _bukaBudget() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BudgetScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReminderSync(
      child: Scaffold(
        extendBody: true,
        body: FadeIndexedStack( // UBAH
          index: _index,
          children: [
            HomeScreen(onCreatePlan: _bukaBudget),
            const BahanScreen(),
            const MenuScreen(),
            const RencanaScreen(),
            const AccountScreen(),
          ],
        ),
        bottomNavigationBar: FloatingNavBar(
          items: _items,
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}