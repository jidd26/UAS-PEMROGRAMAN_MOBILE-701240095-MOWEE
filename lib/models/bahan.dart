// NEW: daftar satuan. Semua jumlah berupa angka bulat.
const daftarSatuan = [
  'gram', 'ml', 'butir', 'keping', 'saset', 'botol', 'bungkus', 'buah', 'ikat', 'papan'
];

// NEW: data lama (kg/liter) diubah otomatis ke satuan kecil.
String satuanBaru(String s) => s == 'kg' ? 'gram' : (s == 'liter' ? 'ml' : s);
int faktorSatuan(String s) => (s == 'kg' || s == 'liter') ? 1000 : 1;

class Bahan {
  final String id;
  final String nama;
  final int harga; // harga sekali beli
  final String satuan;
  final int isi; // NEW: isi sekali beli, mis. 10 butir atau 250 gram

  const Bahan({
    this.id = '',
    required this.nama,
    required this.harga,
    required this.satuan,
    this.isi = 1,
  });

  factory Bahan.fromMap(String id, Map<String, dynamic> m) {
    final lama = (m['satuan'] as String?) ?? 'gram';
    final isi = (m['isi'] as num?)?.toInt() ?? 1;
    return Bahan(
      id: id,
      nama: (m['nama'] as String?) ?? '',
      harga: (m['harga'] as num?)?.toInt() ?? 0,
      satuan: satuanBaru(lama),
      isi: (isi > 0 ? isi : 1) * faktorSatuan(lama),
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'harga': harga,
        'satuan': satuan,
        'isi': isi,
      };

  Bahan copyWith({String? nama, int? harga, String? satuan, int? isi}) => Bahan(
        id: id,
        nama: nama ?? this.nama,
        harga: harga ?? this.harga,
        satuan: satuan ?? this.satuan,
        isi: isi ?? this.isi,
      );
}
