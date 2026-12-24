import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/rencana.dart';
import '../providers/jam_masak_provider.dart';
import '../providers/rencana_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/muncul.dart'; // NEW
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/gradient_widgets.dart';
import '../widgets/loading_view.dart';
import 'budget_screen.dart';

class RencanaScreen extends StatelessWidget {
  const RencanaScreen({super.key});

  void _baru(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BudgetScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RencanaProvider>();
    final jam = context.watch<JamMasakProvider>().data;
    final t = Theme.of(context).textTheme;

    if (p.loading) {
      return const SafeArea(child: LoadingView(message: 'Memuat rencana...'));
    }
    if (p.error != null) {
      return SafeArea(child: ErrorView(message: p.error!, onRetry: p.retry));
    }
    final aktif = p.aktif;
    if (aktif == null) {
      return SafeArea(
        child: EmptyState(
          icon: Icons.calendar_month_outlined,
          title: 'Belum ada rencana',
          subtitle: 'Buat rencana menu seminggu sesuai budget',
          actionLabel: 'Buat rencana',
          onAction: () => _baru(context),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        GradientHeader(
          height: 190,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rencana minggu ini',
                      style: t.headlineMedium?.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                      'Total ${rupiah(aktif.total)} dari ${rupiah(aktif.budget)}',
                      style: const TextStyle(
                          color: AppColors.terakotaMuda,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < aktif.items.length; i++)
          Muncul(urutan: i, child: _DayRow(
            tanggal: aktif.tanggalHari(i),
            item: aktif.items[i],
            hariIni: DateUtils.isSameDay(aktif.tanggalHari(i), DateTime.now()),
            waktu: labelWaktu(i, aktif.kali), // NEW
            jam: () {
              final h = jam.hari[aktif.tanggalHari(i).weekday - 1];
              if (!jam.pengingat || !h.aktif) return null;
              return i % aktif.kali == 1
                  ? fmtJam(jam.jam2, jam.menit2)
                  : fmtJam(h.jam, h.menit);
            }(),
          )),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
          child: OutlinedButton.icon(
            onPressed: () => _baru(context),
            icon: const Icon(Icons.refresh),
            label: const Text('Buat rencana baru'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: const StadiumBorder(),
              foregroundColor: AppColors.terakota,
              side: const BorderSide(color: AppColors.terakota, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  final DateTime tanggal;
  final RencanaItem item;
  final bool hariIni;
  final String? jam;
  final String waktu;

  const _DayRow({
    required this.tanggal,
    required this.item,
    required this.hariIni,
    this.jam,
    required this.waktu,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hariIni ? AppColors.pandanMuda : AppColors.kapas,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: hariIni ? AppColors.pandan : AppColors.rotan,
            width: hariIni ? 2.5 : 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: hariIni ? AppColors.pandan : AppColors.pasir,
            child: Text(singkatHari(tanggal),
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hariIni ? Colors.white : AppColors.kopi)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                Text(
                    '${waktu.isEmpty ? '' : '$waktu · '}${rupiah(item.biaya)} · ${item.jumlahBahan} bahan',
                    style: const TextStyle(
                        color: AppColors.sogan, fontSize: 12.5)),
              ],
            ),
          ),
          if (jam != null) ...[
            const Icon(Icons.notifications_none,
                size: 16, color: AppColors.terakota),
            const SizedBox(width: 4),
            Text(jam!,
                style: const TextStyle(
                    color: AppColors.terakota,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}