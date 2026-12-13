import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/menu.dart';
import '../services/menu_service.dart';

class MenuProvider extends ChangeNotifier {
  final MenuService _service = MenuService();
  StreamSubscription<List<Menu>>? _sub;
  String? _uid;
  List<Menu> _items = [];

  bool loading = true;
  String? error;

  List<Menu> get items => List.unmodifiable(_items);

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
        error = 'Gagal memuat data menu';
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

  Future<String?> add(Menu m) => _run((uid) => _service.add(uid, m));
  Future<String?> update(Menu m) => _run((uid) => _service.update(uid, m));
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