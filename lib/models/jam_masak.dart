class JamHari {
  final int jam;
  final int menit;
  final bool aktif;

  const JamHari({this.jam = 7, this.menit = 0, this.aktif = true});

  factory JamHari.fromMap(Map<String, dynamic> m) => JamHari(
        jam: (m['jam'] as num?)?.toInt() ?? 7,
        menit: (m['menit'] as num?)?.toInt() ?? 0,
        aktif: (m['aktif'] as bool?) ?? true,
      );

  Map<String, dynamic> toMap() =>
      {'jam': jam, 'menit': menit, 'aktif': aktif};

  JamHari copyWith({int? jam, int? menit, bool? aktif}) => JamHari(
        jam: jam ?? this.jam,
        menit: menit ?? this.menit,
        aktif: aktif ?? this.aktif,
      );
}

class JamMasak {
  final bool pengingat;
  final bool sama;
  final List<JamHari> hari; // indeks 0 = Senin ... 6 = Minggu

  final int jam2; // NEW: jam masak kedua
  final int menit2;

  JamMasak(
      {this.pengingat = true,
      this.sama = true,
      required this.hari,
      this.jam2 = 17,
      this.menit2 = 0});

  factory JamMasak.defaultValue() =>
      JamMasak(hari: List.generate(7, (_) => const JamHari()));

  factory JamMasak.fromMap(Map<String, dynamic> m) {
    final list = ((m['hari'] as List?) ?? [])
        .map((e) => JamHari.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    return JamMasak(
      jam2: (m['jam2'] as num?)?.toInt() ?? 17,
      menit2: (m['menit2'] as num?)?.toInt() ?? 0,
      pengingat: (m['pengingat'] as bool?) ?? true,
      sama: (m['sama'] as bool?) ?? true,
      hari: list.length == 7 ? list : List.generate(7, (_) => const JamHari()),
    );
  }

  Map<String, dynamic> toMap() => {
        'pengingat': pengingat,
        'jam2': jam2,
        'menit2': menit2,
        'sama': sama,
        'hari': hari.map((h) => h.toMap()).toList(),
      };

  String get signature => toMap().toString();

  JamMasak copyWith(
          {bool? pengingat,
          bool? sama,
          List<JamHari>? hari,
          int? jam2,
          int? menit2}) =>
      JamMasak(
        jam2: jam2 ?? this.jam2,
        menit2: menit2 ?? this.menit2,
        pengingat: pengingat ?? this.pengingat,
        sama: sama ?? this.sama,
        hari: hari ?? this.hari,
      );

  /// Kalau mode "jam sama" aktif, semua hari ikut berubah.
  JamMasak setJam(int i, int jam, int menit) => copyWith(hari: [
        for (var k = 0; k < hari.length; k++)
          if (sama || k == i)
            hari[k].copyWith(jam: jam, menit: menit)
          else
            hari[k],
      ]);

  JamMasak setAktif(int i, bool v) => copyWith(hari: [
        for (var k = 0; k < hari.length; k++)
          if (k == i) hari[k].copyWith(aktif: v) else hari[k],
      ]);

  /// Menyalakan mode "jam sama" menyeragamkan semua hari ke jam Senin.
  JamMasak setSama(bool v) {
    if (!v) return copyWith(sama: false);
    final h0 = hari.first;
    return copyWith(sama: true, hari: [
      for (final h in hari) h.copyWith(jam: h0.jam, menit: h0.menit),
    ]);
  }
}