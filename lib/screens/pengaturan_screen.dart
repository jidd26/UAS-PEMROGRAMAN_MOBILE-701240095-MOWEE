import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/jam_masak_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/app_switch.dart';
import 'jam_masak_screen.dart';

class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  void _snack(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _togglePengingat(BuildContext context, bool v) async {
    final provider = context.read<JamMasakProvider>();
    final svc = NotificationService.instance;
    if (v && svc.supported) {
      final ok = await svc.requestPermission();
      if (!ok) {
        if (context.mounted) {
          _snack(context, 'Izin notifikasi ditolak. Aktifkan lewat pengaturan HP.');
        }
        return;
      }
    }
    if (!v || svc.supported == false) {
      // di web hanya menyimpan pengaturan
    }
    await provider.setPengingat(v);
  }

  Widget _sec(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 8),
        child: Text(t,
            style: const TextStyle(
                color: AppColors.terakota,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
      );

  Widget _card(List<Widget> children) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.kapas,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.rotan, width: 1.5),
        ),
        child: Column(children: children),
      );

  Widget _row(String title, String? sub, Widget trailing, {VoidCallback? onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    if (sub != null)
                      Text(sub,
                          style: const TextStyle(
                              color: AppColors.sogan, fontSize: 12)),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JamMasakProvider>();
    final d = p.data;
    final ringkas = d.sama ? fmtJam(d.hari[0].jam, d.hari[0].menit) : 'Per hari';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: AppColors.kremGading,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          _sec('PENGINGAT MASAK'),
          _card([
            _row('Pengingat harian', 'Notifikasi di HP',
                AppSwitch(
                    value: d.pengingat,
                    onChanged: (v) => _togglePengingat(context, v))),
            _row(
              'Jam masak',
              d.sama ? 'Sama setiap hari' : 'Diatur per hari',
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text(ringkas,
                    style: const TextStyle(
                        color: AppColors.terakota,
                        fontWeight: FontWeight.w700)),
                const Icon(Icons.chevron_right, color: AppColors.sogan),
              ]),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const JamMasakScreen()),
              ),
            ),
            // NEW: dipakai kalau masak 2x sehari
            _row(
              'Jam masak kedua',
              'Untuk rencana 2x masak sehari',
              Text(fmtJam(d.jam2, d.menit2),
                  style: const TextStyle(
                      color: AppColors.terakota, fontWeight: FontWeight.w700)),
              onTap: () async {
                final provider = context.read<JamMasakProvider>();
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: d.jam2, minute: d.menit2),
                );
                if (t != null) await provider.setJam2(t.hour, t.minute);
              },
            ),
            _row(
              'Coba notifikasi',
              'Kirim contoh pengingat sekarang',
              const Icon(Icons.notifications_active_outlined,
                  color: AppColors.terakota),
              onTap: () async {
                final svc = NotificationService.instance;
                if (!svc.supported) {
                  _snack(context, 'Notifikasi hanya tersedia di HP Android');
                  return;
                }
                // UBAH: beri tahu kalau izin ditolak
                if (!await svc.requestPermission()) {
                  if (context.mounted) {
                    _snack(context,
                        'Izin notifikasi ditolak. Aktifkan lewat pengaturan HP.');
                  }
                  return;
                }
                await svc.tampilkanContoh();
              },
            ),
          ]),
          _sec('EMAIL'),
          _card([
            _row('Kirim pengingat ke email', 'Segera hadir',
                const AppSwitch(value: false, onChanged: null)),
          ]),
          _sec('UMUM'),
          _card([
            _row('Tentang Mowee', null,
                const Text('v1.0.0',
                    style: TextStyle(
                        color: AppColors.terakota,
                        fontWeight: FontWeight.w700))),
          ]),
        ],
      ),
    );
  }
}