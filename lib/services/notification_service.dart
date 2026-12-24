import 'dart:ui' show Color; // NEW
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/jam_masak.dart';
import '../models/rencana.dart';
import '../utils/format.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'jam_masak',
      'Pengingat masak',
      channelDescription: 'Pengingat menu sesuai jam masak',
      importance: Importance.high,
      priority: Priority.high,
      // NEW: warna Mowee dan kategori pengingat
      color: Color(0xFFB85C38),
      category: AndroidNotificationCategory.reminder,
    ),
  );

  /// Notifikasi lokal hanya dipakai di Android (tidak jalan di web).
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (!supported || _ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  Future<bool> requestPermission() async {
    if (!supported) return false;
    await init();
    final ok = await _android?.requestNotificationsPermission() ?? false;
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    if (ok && !exact) await _android?.requestExactAlarmsPermission();
    return ok;
  }

  /// Menjadwal ulang semua pengingat. Mengembalikan jumlah yang dijadwalkan.
  Future<int> sync(Rencana? rencana, JamMasak jam) async {
    if (!supported) return 0;
    await init();
    await _plugin.cancelAll();
    if (rencana == null || !jam.pengingat) return 0;

    final exact = await _android?.canScheduleExactNotifications() ?? false;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final now = tz.TZDateTime.now(tz.local);
    var jumlah = 0;

    for (var i = 0; i < rencana.items.length; i++) {
      final tgl = rencana.tanggalHari(i);
      final h = jam.hari[tgl.weekday - 1];
      if (!h.aktif) continue;
      // UBAH: masakan kedua memakai jam kedua
      final kedua = i % rencana.kali == 1;
      final waktu = tz.TZDateTime(tz.local, tgl.year, tgl.month, tgl.day,
          kedua ? jam.jam2 : h.jam, kedua ? jam.menit2 : h.menit);
      if (!waktu.isAfter(now)) continue;

      final item = rencana.items[i];
      await _plugin.zonedSchedule(
        id: 100 + i,
        title: 'Yuk, waktunya masak 🍳', // UBAH
        body: '${item.nama} · ${rupiah(item.biaya)}',
        scheduledDate: waktu,
        notificationDetails: _details,
        androidScheduleMode: mode,
      );
      jumlah++;
    }
    return jumlah;
  }

  Future<void> tampilkanContoh() async {
    if (!supported) return;
    await init();
    await _plugin.show(
      id: 1,
      title: 'Waktunya masak!',
      body: 'Ini contoh pengingat dari Mowee',
      notificationDetails: _details,
    );
  }
}