import 'package:flutter_test/flutter_test.dart';
import 'package:mowee/models/bahan.dart';
import 'package:mowee/models/menu.dart';

void main() {
  test('biaya menu dihitung dari harga bahan dan jumlah', () {
    const telur = Bahan(id: '1', nama: 'Telur', harga: 20000, satuan: 'butir', isi: 10);
    const beras = Bahan(id: '2', nama: 'Beras', harga: 14500, satuan: 'gram', isi: 1000);
    const menu = Menu(nama: 'Nasi Telur', bahan: [
      BahanMenu(bahanId: '1', nama: 'Telur', satuan: 'butir', jumlah: 1),
      BahanMenu(bahanId: '2', nama: 'Beras', satuan: 'gram', jumlah: 150),
    ]);
    expect(menu.biaya([telur, beras]), 4175);
  });

  test('bahan yang sudah dihapus tidak ikut dihitung', () {
    const menu = Menu(nama: 'Tes', bahan: [
      BahanMenu(bahanId: 'x', nama: 'Hilang', satuan: 'kg', jumlah: 1),
    ]);
    expect(menu.biaya([]), 0);
  });

    test('tag menu tersimpan dan terbaca kembali', () {
    const m = Menu(nama: 'Ayam Geprek', bahan: [], tag: [MenuTag.pedas]);
    final copy = Menu.fromMap('1', m.toMap());
    expect(copy.tag, [MenuTag.pedas]);
  });

  test('menu lama tanpa tag terbaca kosong', () {
    final m = Menu.fromMap('1', {'nama': 'Lama', 'bahan': []});
    expect(m.tag, isEmpty);
  });
}