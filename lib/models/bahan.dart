class Bahan {
  final String id;
  final String nama;
  final int harga;
  final String satuan;

  const Bahan({
    this.id = '',
    required this.nama,
    required this.harga,
    required this.satuan,
  });

  factory Bahan.fromMap(String id, Map<String, dynamic> m) => Bahan(
        id: id,
        nama: (m['nama'] as String?) ?? '',
        harga: (m['harga'] as num?)?.toInt() ?? 0,
        satuan: (m['satuan'] as String?) ?? 'kg',
      );

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'harga': harga,
        'satuan': satuan,
      };

  Bahan copyWith({String? nama, int? harga, String? satuan}) => Bahan(
        id: id,
        nama: nama ?? this.nama,
        harga: harga ?? this.harga,
        satuan: satuan ?? this.satuan,
      );
}