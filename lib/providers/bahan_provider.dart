import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/bahan.dart';
import '../services/bahan_service.dart';

class BahanProvider extends ChangeNotifier {
  final BahanService _service = BahanService();
  StreamSubscription<List<Bahan>>? _sub;
  String? _uid;
  List<Bahan> _items = [];
  String _query = '';

  bool loading = true;
  String? error;

  int get totalCount => _items.length;
  List<Bahan> get all => List.unmodifiable(_items);

  List<Bahan> get items {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((b) => b.nama.toLowerCase().contains(q)).toList();
  }

  // Dipanggil dari ProxyProvider saat user berganti (login/logout).
  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _items = [];
    error = null;
    _query = '';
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
        error = 'Gagal memuat data bahan';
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

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  Future<String?> add(Bahan b) => _run((uid) => _service.add(uid, b));
  Future<String?> update(Bahan b) => _run((uid) => _service.update(uid, b));
  Future<String?> remove(String id) => _run((uid) => _service.delete(uid, id));

  Future<String?> _run(Future<void> Function(String uid) action) async {
    final uid = _uid;
    if (uid == null) return 'Kamu belum masuk';
    try {
      await action(uid);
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