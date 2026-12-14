import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/jam_masak.dart';

class JamMasakService {
  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('pengaturan')
          .doc('jam_masak');

  Stream<JamMasak> watch(String uid) => _doc(uid).snapshots().map((s) {
        final d = s.data();
        return d == null ? JamMasak.defaultValue() : JamMasak.fromMap(d);
      });

  Future<void> save(String uid, JamMasak j) => _doc(uid).set(j.toMap());
}