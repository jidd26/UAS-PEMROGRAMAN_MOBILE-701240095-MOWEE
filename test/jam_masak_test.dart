import 'package:flutter_test/flutter_test.dart';
import 'package:mowee/models/jam_masak.dart';
import 'package:mowee/utils/format.dart';

void main() {
  test('mode jam sama mengubah semua hari', () {
    final j = JamMasak.defaultValue().setJam(2, 8, 30);
    expect(j.hari.every((h) => h.jam == 8 && h.menit == 30), isTrue);
  });

  test('mode per hari hanya mengubah satu hari', () {
    final j = JamMasak.defaultValue().setSama(false).setJam(3, 12, 0);
    expect(j.hari[3].jam, 12);
    expect(j.hari[0].jam, 7);
  });

  test('menonaktifkan hari dan simpan lalu baca kembali', () {
    final j = JamMasak.defaultValue().setAktif(6, false);
    final copy = JamMasak.fromMap(j.toMap());
    expect(copy.hari[6].aktif, isFalse);
    expect(copy.hari[0].aktif, isTrue);
  });

  test('format jam memakai dua digit', () {
    expect(fmtJam(7, 5), '07.05');
  });
}