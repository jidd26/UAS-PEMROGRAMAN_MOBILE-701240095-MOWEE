import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/jam_masak.dart';
import '../providers/jam_masak_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/app_switch.dart';
import '../widgets/gradient_widgets.dart';

class JamMasakScreen extends StatelessWidget {
  const JamMasakScreen({super.key});

  Future<void> _pilih(BuildContext context, int i, JamHari h) async {
    final provider = context.read<JamMasakProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: h.jam, minute: h.menit),
      helpText: 'Atur jam masak',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return;
    final err = await provider.setJam(i, t.hour, t.minute);
    if (err != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JamMasakProvider>();
    final data = p.data;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          GradientHeader(
            height: 160,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jam masak',
                              style: t.headlineMedium
                                  ?.copyWith(color: Colors.white)),
                          const Text('Atur sesuai kebiasaan masakmu',
                              style: TextStyle(
                                  color: AppColors.terakotaMuda,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
            decoration: BoxDecoration(
              color: AppColors.kapas,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.rotan, width: 1.5),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jam sama tiap hari',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      Text('Matikan untuk atur per hari',
                          style: TextStyle(
                              color: AppColors.sogan, fontSize: 12.5)),
                    ],
                  ),
                ),
                AppSwitch(value: data.sama, onChanged: p.setSama),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < 7; i++)
            _HariRow(
              nama: daftarHari[i],
              h: data.hari[i],
              onPick: () => _pilih(context, i, data.hari[i]),
              onToggle: (v) => p.setAktif(i, v),
            ),
        ],
      ),
    );
  }
}

class _HariRow extends StatelessWidget {
  final String nama;
  final JamHari h;
  final VoidCallback onPick;
  final ValueChanged<bool> onToggle;

  const _HariRow({
    required this.nama,
    required this.h,
    required this.onPick,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.rotan, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(nama,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: h.aktif ? onPick : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: h.aktif ? AppColors.pandanMuda : AppColors.pasir,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time,
                      size: 16,
                      color: h.aktif ? AppColors.pandan : AppColors.sogan),
                  const SizedBox(width: 6),
                  Text(h.aktif ? fmtJam(h.jam, h.menit) : 'Libur',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color:
                              h.aktif ? AppColors.pandan : AppColors.sogan)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          AppSwitch(value: h.aktif, onChanged: onToggle),
        ],
      ),
    );
  }
}