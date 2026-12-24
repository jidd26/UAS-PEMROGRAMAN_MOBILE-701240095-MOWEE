import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/bahan.dart';
import '../models/menu.dart';
import '../models/rencana.dart';
import '../providers/bahan_provider.dart';
import '../providers/menu_provider.dart';
import '../providers/rencana_provider.dart';
import '../services/rekomendasi.dart';
import '../theme/app_colors.dart';
import '../widgets/muncul.dart'; // NEW
import '../utils/format.dart';
import '../widgets/app_dialog.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  static const _hari = 7;
  final _budget = TextEditingController();
  List<Menu>? _hasil;
  int _nilai = 0;
  String? _error;
  bool _saving = false;
  bool _tanpaPedas = false;
  bool _tanpaSeafood = false;
  bool _hemat = false;
  int _kali = 1; // NEW

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  List<Bahan> get _bahan => context.read<BahanProvider>().all;
  List<Menu> get _menu => context.read<MenuProvider>().items;
    List<Menu> get _menuTersaring => _menu.where((m) {
        if (_tanpaPedas && m.tag.contains(MenuTag.pedas)) return false;
        if (_tanpaSeafood && m.tag.contains(MenuTag.seafood)) return false;
        return true;
      }).toList();

  Widget _selera(String label, bool value, ValueChanged<bool> set) {
    return FilterChip(
      label: Text(label),
      selected: value,
      showCheckmark: false,
      selectedColor: AppColors.pandan,
      backgroundColor: AppColors.kapas,
      side: BorderSide(color: value ? AppColors.pandan : AppColors.rotan),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: value ? Colors.white : AppColors.kopi,
      ),
      onSelected: (v) {
        setState(() => set(v));
        // Kalau rekomendasi sudah tampil, langsung susun ulang sesuai selera.
        if (_hasil != null) _buat();
      },
    );
  }

  String _labelHari(int i) {
    final n = DateTime.now();
    final hari = namaHari(DateTime(n.year, n.month, n.day + i ~/ _kali));
    return _kali == 1 ? hari : '$hari · ${labelWaktu(i, _kali)}';
  }

    void _buat() {
    FocusScope.of(context).unfocus();
    final nilai = int.tryParse(_budget.text) ?? 0;
    if (nilai <= 0) {
      setState(() => _error = 'Budget wajib diisi dan lebih dari 0');
      return;
    }
    if (_menu.isEmpty) {
      setState(() => _error = 'Belum ada menu. Tambah menu dulu di tab Menu.');
      return;
    }
    final pool = _menuTersaring;
    if (pool.isEmpty) {
      setState(() {
        _hasil = null;
        _error = 'Semua menumu tidak cocok dengan selera yang dipilih. '
            'Kurangi pilihan selera atau tambah menu baru.';
      });
      return;
    }
    final hasil =
        Rekomendasi.susun(pool, _bahan, nilai, hari: _hari * _kali, hemat: _hemat);
    if (hasil == null) {
      final min = Rekomendasi.minimalBudget(pool, _bahan, hari: _hari * _kali);
      setState(() {
        _hasil = null;
        _error = min > 0
            ? 'Budget terlalu kecil. Minimal ${rupiah(min)} untuk $_hari hari '
                'dengan menu termurahmu.'
            : 'Biaya menu belum terhitung, periksa bahan di tiap menu.';
      });
      return;
    }
    setState(() {
      _nilai = nilai;
      _hasil = hasil;
      _error = null;
    });
  }

  Future<void> _ganti(int i) async {
    final hasil = _hasil!;
        final alt = Rekomendasi.pengganti(hasil, i, _menuTersaring, _bahan, _nilai);
    final pilih = await showModalBottomSheet<Menu>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.kapas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
      builder: (_) => _GantiSheet(
        hari: _labelHari(i),
        saatIni: hasil[i],
        alternatif: alt,
        bahan: _bahan,
      ),
    );
    if (pilih != null && mounted) setState(() => hasil[i] = pilih);
  }

  Future<void> _konfirmasi() async {
    final provider = context.read<RencanaProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final bahan = _bahan;

    final items = [
      for (final m in _hasil!)
        RencanaItem(
          menuId: m.id,
          nama: m.nama,
          biaya: m.biaya(bahan),
          jumlahBahan: m.bahan.length,
        ),
    ];
    final total = items.fold<int>(0, (s, i) => s + i.biaya);

    final ok = await showConfirmDialog(
      context,
      icon: Icons.check,
      title: 'Konfirmasi rencana?',
      message: '${items.length} menu untuk $_hari hari\n'
          'Total ${rupiah(total)} · sisa ${rupiah(_nilai - total)}',
      confirmLabel: 'Konfirmasi',
      iconBg: AppColors.pandanMuda,
      iconColor: AppColors.pandan,
      confirmColor: AppColors.pandan,
    );
    if (ok != true) return;

    final n = DateTime.now();
    setState(() => _saving = true);
    final err = await provider.add(Rencana(
      budget: _nilai,
      kali: _kali,
      mulai: DateTime(n.year, n.month, n.day),
      dibuat: n,
      items: items,
    ));
    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Rencana disimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;
    final bahan = context.watch<BahanProvider>().all;
    final total = hasil == null
        ? 0
        : hasil.fold<int>(0, (s, m) => s + m.biaya(bahan));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari menu'),
        backgroundColor: AppColors.kremGading,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const Text('Budget makan 7 hari',
              style: TextStyle(
                  color: AppColors.sogan,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
           TextField(
            controller: _budget,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _buat(),
            decoration: InputDecoration(
              hintText: 'Misalnya 150000',
              prefixText: 'Rp ',
              prefixIcon: const Icon(Icons.payments_outlined),
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 16),
          // NEW: pilih frekuensi masak
          const Text('Masak sehari',
              style: TextStyle(
                  color: AppColors.sogan,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final k in [1, 2])
                ChoiceChip(
                  label: Text('$k kali'),
                  selected: _kali == k,
                  onSelected: (_) {
                    setState(() {
                      _kali = k;
                      _hasil = null;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Selera',
              style: TextStyle(
                  color: AppColors.sogan,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _selera('Tanpa pedas', _tanpaPedas, (v) => _tanpaPedas = v),
              _selera('Tanpa seafood', _tanpaSeafood, (v) => _tanpaSeafood = v),
              _selera('Hemat', _hemat, (v) => _hemat = v),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _buat,
            child: Text(hasil == null ? 'Buat rekomendasi' : 'Susun ulang'),
          ),
          if (hasil != null) ...[
            const SizedBox(height: 22),
            _Ringkasan(budget: _nilai, total: total),
            const SizedBox(height: 18),
            Text('Rekomendasi $_hari hari', // $_kali x sehari

                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Ketuk ikon tukar kalau ada menu yang kurang cocok',
                style: TextStyle(color: AppColors.sogan, fontSize: 12.5)),
            const SizedBox(height: 12),
            for (var i = 0; i < hasil.length; i++) ...[
              Muncul(key: ValueKey('$i-${hasil[i].id}'), urutan: i, child: _MenuRow(
                hari: _labelHari(i),
                menu: hasil[i],
                biaya: hasil[i].biaya(bahan),
                onGanti: () => _ganti(i),
              )),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _konfirmasi,
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Text('Konfirmasi rencana'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  final int budget;
  final int total;
  const _Ringkasan({required this.budget, required this.total});

  @override
  Widget build(BuildContext context) {
    final progress = budget == 0 ? 0.0 : (total / budget).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.terakota,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total rekomendasi',
              style: TextStyle(
                  color: AppColors.terakotaMuda,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
          Text(rupiah(total),
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: Colors.white)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFF8F4326),
              color: AppColors.kunyit,
            ),
          ),
          const SizedBox(height: 8),
          Text('Dari budget ${rupiah(budget)} · sisa ${rupiah(budget - total)}',
              style: const TextStyle(
                  color: AppColors.terakotaMuda,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String hari;
  final Menu menu;
  final int biaya;
  final VoidCallback onGanti;

  const _MenuRow({
    required this.hari,
    required this.menu,
    required this.biaya,
    required this.onGanti,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.rotan, width: 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.pasir,
            child: Text(hari.substring(0, 3).toUpperCase(),
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(menu.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                Text(
                    '${hari.contains('·') ? '${hari.split('· ').last} · ' : ''}'
                    '${rupiah(biaya)} · ${menu.bahan.length} bahan',
                    style: const TextStyle(
                        color: AppColors.sogan, fontSize: 12.5)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ganti menu',
            icon: const Icon(Icons.swap_horiz, color: AppColors.terakota),
            onPressed: onGanti,
          ),
        ],
      ),
    );
  }
}

class _GantiSheet extends StatefulWidget {
  final String hari;
  final Menu saatIni;
  final List<Menu> alternatif;
  final List<Bahan> bahan;

  const _GantiSheet({
    required this.hari,
    required this.saatIni,
    required this.alternatif,
    required this.bahan,
  });

  @override
  State<_GantiSheet> createState() => _GantiSheetState();
}

class _GantiSheetState extends State<_GantiSheet> {
  Menu? _pilih;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ganti menu ${widget.hari}',
                  style: Theme.of(context).textTheme.titleLarge),
              Text('Sekarang: ${widget.saatIni.nama}',
                  style: const TextStyle(
                      color: AppColors.sogan, fontSize: 13)),
              const SizedBox(height: 4),
              const Text('Pilihan yang masih muat di budget',
                  style: TextStyle(color: AppColors.sogan, fontSize: 13)),
              const SizedBox(height: 12),
              if (widget.alternatif.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text('Tidak ada menu lain yang muat di budget.',
                        style: TextStyle(color: AppColors.sogan)),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: widget.alternatif.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final m = widget.alternatif[i];
                      final aktif = _pilih?.id == m.id;
                      return Material(
                        color: aktif ? AppColors.pandanMuda : AppColors.kapas,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                              color: aktif
                                  ? AppColors.pandan
                                  : AppColors.rotan,
                              width: aktif ? 2 : 1.5),
                        ),
                        child: ListTile(
                          onTap: () => setState(() => _pilih = m),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          title: Text(m.nama,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              '${rupiah(m.biaya(widget.bahan))} · ${m.bahan.length} bahan'),
                          trailing: Icon(
                            aktif
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: aktif
                                ? AppColors.pandan
                                : AppColors.sogan,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed:
                    _pilih == null ? null : () => Navigator.pop(context, _pilih),
                child: const Text('Pakai menu ini'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}