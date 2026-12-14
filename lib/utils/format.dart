String rupiah(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp ${v < 0 ? '-' : ''}$b';
}

const daftarHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
];

String namaHari(DateTime d) => daftarHari[d.weekday - 1];

String fmtJam(int jam, int menit) =>
    '${jam.toString().padLeft(2, '0')}.${menit.toString().padLeft(2, '0')}';

String singkatHari(DateTime d) => namaHari(d).substring(0, 3).toUpperCase();