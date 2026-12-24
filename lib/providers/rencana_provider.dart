import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/rencana.dart';
import '../services/rencana_service.dart';

class RencanaProvider extends ChangeNotifier {
  final RencanaService _service = RencanaService();
  StreamSubscription<List<Rencana>>? _sub;
  String? _uid;
  List<Rencana> _items = [];

  bool loading = true;
  String? error;

  /// Rencana terbaru dianggap rencana aktif.
  Rencana? get aktif => _items.isEmpty ? null : _items.first;
  List<Rencana> get semua => List.unmodifiable(_items);

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _items = [];
    error = null;
    loading = uid != null;
    if (uid == null) return;
    _sub = _service.watch(uid).listen(
      (list) {
        _items = list;
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (_) {
        error = 'Gagal memuat rencana';
        loading = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    final uid = _uid;
    _uid = null;
    bind(uid);
    notifyListeners();
  }

  Future<String?> add(Rencana r) async {
    final uid = _uid;
    if (uid == null) return 'Kamu belum masuk';
    try {
      await _service.add(uid, r);
      return null;
    } catch (_) {
      return 'Gagal menyimpan, periksa koneksi internet';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}