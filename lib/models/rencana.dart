class RencanaItem {
  final String menuId;
  final String nama;
  final int biaya;
  final int jumlahBahan;

  const RencanaItem({
    required this.menuId,
    required this.nama,
    required this.biaya,
    required this.jumlahBahan,
  });

  factory RencanaItem.fromMap(Map<String, dynamic> m) => RencanaItem(
        menuId: (m['menuId'] as String?) ?? '',
        nama: (m['nama'] as String?) ?? '',
        biaya: (m['biaya'] as num?)?.toInt() ?? 0,
        jumlahBahan: (m['jumlahBahan'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'menuId': menuId,
        'nama': nama,
        'biaya': biaya,
        'jumlahBahan': jumlahBahan,
      };
}

class Rencana {
  final String id;
  final int budget;
  final DateTime mulai;
  final DateTime dibuat;
  final List<RencanaItem> items;

  const Rencana({
    this.id = '',
    required this.budget,
    required this.mulai,
    required this.dibuat,
    required this.items,
  });

  int get total => items.fold(0, (s, i) => s + i.biaya);
  int get sisa => budget - total;

  factory Rencana.fromMap(String id, Map<String, dynamic> m) => Rencana(
        id: id,
        budget: (m['budget'] as num?)?.toInt() ?? 0,
        mulai: DateTime.fromMillisecondsSinceEpoch(
            (m['mulai'] as num?)?.toInt() ?? 0),
        dibuat: DateTime.fromMillisecondsSinceEpoch(
            (m['dibuat'] as num?)?.toInt() ?? 0),
        items: ((m['items'] as List?) ?? [])
            .map((e) =>
                RencanaItem.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'budget': budget,
        'total': total,
        'mulai': mulai.millisecondsSinceEpoch,
        'dibuat': dibuat.millisecondsSinceEpoch,
        'items': items.map((i) => i.toMap()).toList(),
      };

  DateTime tanggalHari(int i) =>
      DateTime(mulai.year, mulai.month, mulai.day + i);

  int? get indexHariIni {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(mulai.year, mulai.month, mulai.day);
    final d = today.difference(start).inDays;
    return (d >= 0 && d < items.length) ? d : null;
  }

  RencanaItem? get hariIni {
    final i = indexHariIni;
    return i == null ? null : items[i];
  }

  RencanaItem? get besok {
    final i = indexHariIni;
    if (i == null || i + 1 >= items.length) return null;
    return items[i + 1];
  }
} 