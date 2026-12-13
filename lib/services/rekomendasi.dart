import 'dart:math';
import '../models/bahan.dart';
import '../models/menu.dart';

class Rekomendasi {
  /// Memilih [hari] menu yang total biayanya tidak melebihi [budget].
  /// Setiap hari disisakan dana minimal untuk menu termurah, sehingga
  /// hari-hari berikutnya pasti masih bisa terisi. Menu yang belum dipakai
  /// diprioritaskan supaya variatif. Mengembalikan null kalau budget kurang.
    static List<Menu>? susun(
    List<Menu> semua,
    List<Bahan> bahan,
    int budget, {
    int hari = 7,
    Set<String> hindari = const {},
    bool hemat = false,
    Random? rng,
  }) {
    final r = rng ?? Random();
    final biaya = {for (final m in semua) m.id: m.biaya(bahan)};
    final pool = semua
        .where((m) => !hindari.contains(m.id) && (biaya[m.id] ?? 0) > 0)
        .toList();
    if (pool.isEmpty) return null;

    final termurah = pool.map((m) => biaya[m.id]!).reduce(min);
    if (termurah * hari > budget) return null;

    final hasil = <Menu>[];
    var sisa = budget;
    for (var i = 0; i < hari; i++) {
      final hariTersisa = hari - i - 1;
      final batas = sisa - hariTersisa * termurah;
      var kandidat = pool.where((m) => biaya[m.id]! <= batas).toList();
      final belumDipakai =
          kandidat.where((m) => !hasil.any((h) => h.id == m.id)).toList();
      if (belumDipakai.isNotEmpty) kandidat = belumDipakai;
      if (hemat && kandidat.length > 1) {
        kandidat.sort((a, b) => biaya[a.id]!.compareTo(biaya[b.id]!));
        kandidat = kandidat.sublist(0, (kandidat.length / 2).ceil());
      }
      final pilih = kandidat[r.nextInt(kandidat.length)];
      hasil.add(pilih);
      sisa -= biaya[pilih.id]!;
    }
    return hasil;
  }

  /// Menu pengganti untuk hari ke-[index] yang masih muat di budget.
  static List<Menu> pengganti(
    List<Menu> hasil,
    int index,
    List<Menu> semua,
    List<Bahan> bahan,
    int budget,
  ) {
    final total = hasil.fold<int>(0, (s, m) => s + m.biaya(bahan));
    final bebas = budget - (total - hasil[index].biaya(bahan));
    final list = semua.where((m) {
      final c = m.biaya(bahan);
      return m.id != hasil[index].id && c > 0 && c <= bebas;
    }).toList();
    list.sort((a, b) => a.biaya(bahan).compareTo(b.biaya(bahan)));
    return list;
  }

  static int minimalBudget(List<Menu> semua, List<Bahan> bahan,
      {int hari = 7}) {
    final biaya =
        semua.map((m) => m.biaya(bahan)).where((c) => c > 0).toList();
    if (biaya.isEmpty) return 0;
    return biaya.reduce(min) * hari;
  }
}