import 'package:flutter_test/flutter_test.dart';
import 'package:mowee/models/bahan.dart';
import 'package:mowee/utils/format.dart';

void main() {
  test('Bahan toMap dan fromMap konsisten', () {
    const b = Bahan(nama: 'Telur ayam', harga: 28000, satuan: 'butir', isi: 10);
    final copy = Bahan.fromMap('abc', b.toMap());
    expect(copy.id, 'abc');
    expect(copy.nama, 'Telur ayam');
    expect(copy.harga, 28000);
    expect(copy.satuan, 'butir');
    expect(copy.isi, 10);
  });

  test('rupiah memberi pemisah ribuan', () {
    expect(rupiah(150000), 'Rp 150.000');
    expect(rupiah(8500), 'Rp 8.500');
  });
}