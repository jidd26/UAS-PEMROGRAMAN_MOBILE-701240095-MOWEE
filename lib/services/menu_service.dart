import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu.dart';

class MenuService {
  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid).collection('menu');

  Stream<List<Menu>> watch(String uid) => _col(uid).snapshots().map((s) {
        final list = s.docs.map((d) => Menu.fromMap(d.id, d.data())).toList();
        list.sort(
            (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
        return list;
      });

  Future<void> add(String uid, Menu m) =>
      _col(uid).add({...m.toMap(), 'dibuat': FieldValue.serverTimestamp()});

  Future<void> update(String uid, Menu m) =>
      _col(uid).doc(m.id).update(m.toMap());

  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}