import 'bahan.dart';

class BahanMenu {
  final String bahanId;
  final String nama;
  final String satuan;
  final double jumlah;

  const BahanMenu({
    required this.bahanId,
    required this.nama,
    required this.satuan,
    required this.jumlah,
  });

  factory BahanMenu.fromMap(Map<String, dynamic> m) => BahanMenu(
        bahanId: (m['bahanId'] as String?) ?? '',
        nama: (m['nama'] as String?) ?? '',
        satuan: (m['satuan'] as String?) ?? '',
        jumlah: (m['jumlah'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'bahanId': bahanId,
        'nama': nama,
        'satuan': satuan,
        'jumlah': jumlah,
      };
}

class MenuTag {
  static const pedas = 'pedas';
  static const seafood = 'seafood';
}

String labelTag(String t) =>
    t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

class Menu {
  final String id;
  final String nama;
  final List<BahanMenu> bahan;
  final List<String> tag;

  const Menu({
    this.id = '',
    required this.nama,
    required this.bahan,
    this.tag = const [],
  });

  factory Menu.fromMap(String id, Map<String, dynamic> m) => Menu(
        id: id,
        nama: (m['nama'] as String?) ?? '',
        bahan: ((m['bahan'] as List?) ?? [])
            .map((e) => BahanMenu.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        tag: ((m['tag'] as List?) ?? []).map((e) => e.toString()).toList(),
      );

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'bahan': bahan.map((b) => b.toMap()).toList(),
        'tag': tag,
      };

  /// Biaya per porsi, dihitung dari harga bahan terbaru.
  int biaya(List<Bahan> semua) {
    var total = 0.0;
    for (final b in bahan) {
      final cocok = semua.where((x) => x.id == b.bahanId);
      if (cocok.isNotEmpty) total += cocok.first.harga * b.jumlah;
    }
    return total.round();
  }
}