import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../utils/greeting.dart';
import '../widgets/gradient_widgets.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onCreatePlan;
  const HomeScreen({super.key, required this.onCreatePlan});

  // Data dummy, nanti diganti data dari Firebase.
  static const int _budget = 150000;
  static const int _used = 112500;

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().name;
    final t = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        Stack(
          children: [
            GradientHeader(
              height: 210,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 20, 24, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${greeting()},',
                                style: const TextStyle(
                                    color: AppColors.terakotaMuda,
                                    fontWeight: FontWeight.w700)),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.headlineLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        child: const Icon(Icons.notifications_none,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 164, 24, 0),
              child: _BudgetCard(budget: _budget, used: _used),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
          child: Text('Menu hari ini', style: t.titleLarge),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: _TodayMenuCard(
              name: 'Nasi Telur Dadar', cost: 8500, ingredients: 5, time: '07.00'),
        ),
        const SizedBox(height: 14),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: _TomorrowTile(
              title: 'Besok · Tumis Kangkung',
              subtitle: 'Rp 7.000 · pengingat 07.00'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
          child: FilledButton(
            onPressed: onCreatePlan,
            child: const Text('Buat rencana baru'),
          ),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final int budget;
  final int used;
  const _BudgetCard({required this.budget, required this.used});

  @override
  Widget build(BuildContext context) {
    final progress = (used / budget).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.rotan, width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A3B2A20), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Budget minggu ini',
              style: TextStyle(
                  color: AppColors.sogan,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(rupiah(budget),
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 10,
                backgroundColor: AppColors.pasir,
                color: AppColors.terakota,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Terpakai ${rupiah(used)}',
                  style: const TextStyle(
                      color: AppColors.terakota,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              Text('Sisa ${rupiah(budget - used)}',
                  style: const TextStyle(
                      color: AppColors.pandan,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayMenuCard extends StatelessWidget {
  final String name;
  final int cost;
  final int ingredients;
  final String time;
  const _TodayMenuCard({
    required this.name,
    required this.cost,
    required this.ingredients,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pandanMuda,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.pandan, width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: AppColors.pasir,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.ramen_dining_outlined,
                size: 36, color: AppColors.terakota),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text('${rupiah(cost)} · $ingredients bahan',
                    style: const TextStyle(
                        color: AppColors.sogan, fontSize: 12.5)),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.terakota,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.notifications_none,
                          size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text('Masak $time',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TomorrowTile extends StatelessWidget {
  final String title;
  final String subtitle;
  const _TomorrowTile({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.rotan, width: 1.5),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.pandanMuda,
            child: Icon(Icons.menu_book_outlined,
                color: AppColors.pandan, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.sogan, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.sogan),
        ],
      ),
    );
  }
}