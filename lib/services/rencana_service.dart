import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/rencana.dart';

class RencanaService {
  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('rencana');

  Stream<List<Rencana>> watch(String uid) => _col(uid)
      .orderBy('dibuat', descending: true)
      .limit(30)
      .snapshots()
      .map((s) =>
          s.docs.map((d) => Rencana.fromMap(d.id, d.data())).toList());

  Future<void> add(String uid, Rencana r) => _col(uid).add(r.toMap());

  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}