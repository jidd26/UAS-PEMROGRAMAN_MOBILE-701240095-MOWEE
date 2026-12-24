import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mowee/models/bahan.dart';
import 'package:mowee/models/menu.dart';
import 'package:mowee/services/rekomendasi.dart';

Menu _menu(String id, int jumlah) => Menu(id: id, nama: 'Menu $id', bahan: [
      BahanMenu(bahanId: 'b', nama: 'Bahan', satuan: 'butir', jumlah: jumlah),
    ]);

void main() {
  const bahan = [Bahan(id: 'b', nama: 'Bahan', harga: 1000, satuan: 'butir')];
  final semua = [_menu('1', 5), _menu('2', 8), _menu('3', 10)]; // 5k, 8k, 10k

  test('rekomendasi 7 hari tidak melebihi budget', () {
    for (var seed = 0; seed < 30; seed++) {
      final hasil =
          Rekomendasi.susun(semua, bahan, 70000, rng: Random(seed))!;
      final total = hasil.fold<int>(0, (s, m) => s + m.biaya(bahan));
      expect(hasil.length, 7);
      expect(total <= 70000, isTrue);
    }
  });

  test('budget terlalu kecil mengembalikan null', () {
    expect(Rekomendasi.susun(semua, bahan, 30000), isNull);
    expect(Rekomendasi.minimalBudget(semua, bahan), 35000);
  });

  test('menu pengganti selalu muat di budget', () {
    final hasil = Rekomendasi.susun(semua, bahan, 70000, rng: Random(1))!;
    final alt = Rekomendasi.pengganti(hasil, 0, semua, bahan, 70000);
    final total = hasil.fold<int>(0, (s, m) => s + m.biaya(bahan));
    for (final m in alt) {
      final baru = total - hasil[0].biaya(bahan) + m.biaya(bahan);
      expect(baru <= 70000, isTrue);
    }
  });

    test('mode hemat tidak memilih menu termahal di hari pertama', () {
    for (var seed = 0; seed < 30; seed++) {
      final hasil = Rekomendasi.susun(semua, bahan, 70000,
          hemat: true, rng: Random(seed))!;
      expect(hasil.first.id, isNot('3')); // menu '3' = Rp 10.000
    }
  });
}