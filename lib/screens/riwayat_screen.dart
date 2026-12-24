// NEW: semua rencana yang pernah disimpan
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/rencana.dart';
import '../providers/rencana_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  String _tgl(DateTime d) => '${namaHari(d)}, ${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final semua = context.watch<RencanaProvider>().semua;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Riwayat'),
          backgroundColor: AppColors.kremGading,
          scrolledUnderElevation: 0),
      body: semua.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'Belum ada riwayat',
              subtitle: 'Rencana yang disimpan muncul di sini')
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                for (final r in semua)
                  Card(
                    color: AppColors.kapas,
                    child: ExpansionTile(
                      shape: const Border(),
                      title: Text('Mulai ${_tgl(r.mulai)}'),
                      subtitle: Text(
                          '${rupiah(r.total)} dari ${rupiah(r.budget)} · ${r.kali}x sehari'),
                      children: [
                        for (var i = 0; i < r.items.length; i++)
                          ListTile(
                            dense: true,
                            title: Text(r.items[i].nama),
                            subtitle: Text(
                                '${_tgl(r.tanggalHari(i))} ${labelWaktu(i, r.kali)}'),
                            trailing: Text(rupiah(r.items[i].biaya)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
