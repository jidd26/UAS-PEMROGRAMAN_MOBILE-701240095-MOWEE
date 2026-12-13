import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bahan.dart';

class BahanService {
  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('bahan');

  Stream<List<Bahan>> watch(String uid) => _col(uid).snapshots().map((s) {
        final list =
            s.docs.map((d) => Bahan.fromMap(d.id, d.data())).toList();
        list.sort(
            (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
        return list;
      });

  Future<void> add(String uid, Bahan b) =>
      _col(uid).add({...b.toMap(), 'dibuat': FieldValue.serverTimestamp()});

  Future<void> update(String uid, Bahan b) =>
      _col(uid).doc(b.id).update(b.toMap());

  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}