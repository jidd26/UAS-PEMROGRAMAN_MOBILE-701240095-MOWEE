import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/jam_masak_provider.dart';
import '../providers/rencana_provider.dart';
import '../services/notification_service.dart';

class ReminderSync extends StatefulWidget {
  final Widget child;
  const ReminderSync({super.key, required this.child});

  @override
  State<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<ReminderSync> {
  String _last = '';
  bool _izin = false; // NEW

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<RencanaProvider>();
    final jp = context.watch<JamMasakProvider>();
    final r = rp.aktif;
    final sig =
        '${r?.id}|${r?.items.length}|${jp.data.signature}';

    if (!rp.loading && !jp.loading && sig != _last) {
      _last = sig;
      final data = jp.data;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // NEW: minta izin dulu, sekali saja
        () async {
          final svc = NotificationService.instance;
          if (data.pengingat && !_izin) {
            _izin = true;
            await svc.requestPermission();
          }
          await svc.sync(r, data);
        }();
      });
    }
    return widget.child;
  }
}