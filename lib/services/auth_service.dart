import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get userChanges => _auth.userChanges();

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user!.updateDisplayName(name);
    await cred.user!.reload();
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logout() => _auth.signOut();

  // NEW: ubah profil
  Future<void> ubahNama(String nama) async {
    await _auth.currentUser!.updateDisplayName(nama);
    await _auth.currentUser!.reload();
  }

  Future<void> _masukUlang(String sandi) {
    final u = _auth.currentUser!;
    return u.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: u.email!, password: sandi));
  }

  Future<void> ubahEmail(String email, String sandi) async {
    await _masukUlang(sandi);
    await _auth.currentUser!.verifyBeforeUpdateEmail(email);
  }

  Future<void> ubahSandi(String baru, String sandi) async {
    await _masukUlang(sandi);
    await _auth.currentUser!.updatePassword(baru);
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}