import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/jam_masak.dart';
import '../services/jam_masak_service.dart';

class JamMasakProvider extends ChangeNotifier {
  final JamMasakService _service = JamMasakService();
  StreamSubscription<JamMasak>? _sub;
  String? _uid;

  JamMasak data = JamMasak.defaultValue();
  bool loading = true;

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    data = JamMasak.defaultValue();
    loading = uid != null;
    if (uid == null) return;
    _sub = _service.watch(uid).listen(
      (j) {
        data = j;
        loading = false;
        notifyListeners();
      },
      onError: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  Future<String?> _simpan(JamMasak baru) async {
    final uid = _uid;
    if (uid == null) return 'Kamu belum masuk';
    final lama = data;
    data = baru; // tampil langsung, dibatalkan kalau gagal
    notifyListeners();
    try {
      await _service.save(uid, baru);
      return null;
    } catch (_) {
      data = lama;
      notifyListeners();
      return 'Gagal menyimpan, periksa koneksi internet';
    }
  }

  Future<String?> setPengingat(bool v) => _simpan(data.copyWith(pengingat: v));
  Future<String?> setJam2(int jam, int menit) =>
      _simpan(data.copyWith(jam2: jam, menit2: menit)); // NEW
  Future<String?> setSama(bool v) => _simpan(data.setSama(v));
  Future<String?> setJam(int i, int jam, int menit) =>
      _simpan(data.setJam(i, jam, menit));
  Future<String?> setAktif(int i, bool v) => _simpan(data.setAktif(i, v));

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}