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
  final int kali; // NEW: masak berapa kali sehari

  const Rencana({
    this.id = '',
    required this.budget,
    required this.mulai,
    required this.dibuat,
    required this.items,
    this.kali = 1,
  });

  int get total => items.fold(0, (s, i) => s + i.biaya);
  int get sisa => budget - total;

  factory Rencana.fromMap(String id, Map<String, dynamic> m) => Rencana(
        id: id,
        kali: (m['kali'] as num?)?.toInt() == 2 ? 2 : 1,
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
        'kali': kali,
        'mulai': mulai.millisecondsSinceEpoch,
        'dibuat': dibuat.millisecondsSinceEpoch,
        'items': items.map((i) => i.toMap()).toList(),
      };

  // UBAH: satu hari bisa berisi 2 menu
  DateTime tanggalHari(int i) =>
      DateTime(mulai.year, mulai.month, mulai.day + i ~/ kali);

  List<RencanaItem> itemsPada(DateTime t) => [
        for (var i = 0; i < items.length; i++)
          if (tanggalHari(i) == DateTime(t.year, t.month, t.day)) items[i],
      ];
}

String labelWaktu(int i, int kali) =>
    kali == 1 ? '' : (i % kali == 0 ? 'Pagi' : 'Sore');
