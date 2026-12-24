import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/menu.dart'; // NEW
import '../providers/jam_masak_provider.dart';
import '../providers/menu_provider.dart'; // NEW
import '../models/rencana.dart';
import '../providers/rencana_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../utils/greeting.dart';
import '../widgets/gradient_widgets.dart';
import '../widgets/muncul.dart'; // NEW
import 'pengaturan_screen.dart'; // NEW

class HomeScreen extends StatelessWidget {
  final VoidCallback onCreatePlan;
  const HomeScreen({super.key, required this.onCreatePlan});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().name;
    final aktif = context.watch<RencanaProvider>().aktif;
    final jam = context.watch<JamMasakProvider>().data;
    // UBAH: bisa 1 atau 2 menu per hari
    final now = DateTime.now();
    final hariIni = aktif?.itemsPada(now) ?? <RencanaItem>[];
    final besok =
        aktif?.itemsPada(DateTime(now.year, now.month, now.day + 1)) ??
            <RencanaItem>[];
    final kali = aktif?.kali ?? 1;
    final t = Theme.of(context).textTheme;
    // NEW: rincian bahan diambil dari menu
    final menus = context.watch<MenuProvider>().items;
    String rincian(String? id) => rincianBahan(menus, id);

    final hHari = jam.hari[DateTime.now().weekday - 1];
    final jamHariIni =
        (jam.pengingat && hHari.aktif) ? fmtJam(hHari.jam, hHari.menit) : null;

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        Stack(
          children: [
            // UBAH: warna oren turun dari atas
            Muncul(jarak: 120, pudar: false, child: GradientHeader(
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
                            Text(name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.headlineLarge
                                    ?.copyWith(color: Colors.white)),
                          ],
                        ),
                      ),
                      // UBAH: lonceng membuka pengaturan pengingat
                      IconButton(
                        tooltip: 'Pengingat masak',
                        style: IconButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.22)),
                        icon: const Icon(Icons.notifications_none,
                            color: Colors.white),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const PengaturanScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 164, 24, 0),
              child: _BudgetCard(
                  budget: aktif?.budget ?? 0, used: aktif?.total ?? 0),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
          child: Text('Menu hari ini', style: t.titleLarge),
        ),
        if (hariIni.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: _EmptyToday()),
        for (var i = 0; i < hariIni.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: _TodayMenuCard(
              name: hariIni[i].nama,
              cost: hariIni[i].biaya,
              ingredients: hariIni[i].jumlahBahan,
              jam: i == 1 && jam.pengingat && hHari.aktif
                  ? fmtJam(jam.jam2, jam.menit2)
                  : jamHariIni,
              bahan: rincian(hariIni[i].menuId),
            ),
          ),
        for (var i = 0; i < besok.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 6),
            child: _TomorrowTile(
              title: 'Besok ${labelWaktu(i, kali)} · ${besok[i].nama}',
              subtitle:
                  '${rupiah(besok[i].biaya)}\n${rincian(besok[i].menuId)}',
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
          child: FilledButton(
            onPressed: onCreatePlan,
            child: Text(
                aktif == null ? 'Buat rencana baru' : 'Susun rencana baru'),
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
    final progress = budget == 0 ? 0.0 : (used / budget).clamp(0.0, 1.0);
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
  final String? jam;
  final String bahan; // NEW

  const _TodayMenuCard({
    required this.name,
    required this.cost,
    required this.ingredients,
    this.jam,
    required this.bahan,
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${rupiah(cost)} · $ingredients bahan',
                    style: const TextStyle(
                        color: AppColors.sogan, fontSize: 12.5)),
                // NEW: rincian bahan
                if (bahan.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Bahan: $bahan',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700)),
                ],
                if (jam != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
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
                        Text('Masak $jam',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.rotan, width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.restaurant_menu, color: AppColors.sogan),
          SizedBox(width: 14),
          Expanded(
            child: Text('Belum ada menu untuk hari ini. Susun rencana dulu.',
                style: TextStyle(color: AppColors.sogan)),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.sogan, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// NEW: contoh hasil "Bayam 1 ikat, Bawang 2 buah"
String rincianBahan(List<Menu> menus, String? id) {
  for (final m in menus) {
    if (m.id == id) {
      return m.bahan
          .map((b) => '${b.nama} ${b.jumlah} ${b.satuan}')
          .join(', ');
    }
  }
  return '';
}
