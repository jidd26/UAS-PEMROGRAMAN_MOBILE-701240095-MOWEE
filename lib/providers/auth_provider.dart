import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  late final StreamSubscription<User?> _sub;

  User? user;
  bool loading = false;
  String? error;

  AuthProvider() {
    user = _service.currentUser;
    _sub = _service.userChanges.listen((u) {
      user = u;
      notifyListeners();
    });
  }

  bool get isLoggedIn => user != null;

  String get name {
    final n = user?.displayName?.trim();
    if (n != null && n.isNotEmpty) return n;
    return user?.email?.split('@').first ?? 'Teman';
  }

  String get email => user?.email ?? '';

  Future<bool> register(String name, String email, String pass) =>
      _run(() => _service.register(name, email, pass));

  Future<bool> login(String email, String pass) =>
      _run(() => _service.login(email, pass));

  Future<bool> resetPassword(String email) =>
      _run(() => _service.resetPassword(email));

  // NEW
  Future<bool> ubahNama(String nama) => _run(() => _service.ubahNama(nama));
  Future<bool> ubahEmail(String email, String sandi) =>
      _run(() => _service.ubahEmail(email, sandi));
  Future<bool> ubahSandi(String baru, String sandi) =>
      _run(() => _service.ubahSandi(baru, sandi));

  Future<void> logout() => _service.logout();

  Future<bool> _run(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _message(e.code);
      return false;
    } catch (_) {
      error = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau kata sandi salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'weak-password':
        return 'Kata sandi terlalu lemah';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      default:
        return 'Terjadi kesalahan ($code)';
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}