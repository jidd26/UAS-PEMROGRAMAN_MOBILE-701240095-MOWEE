import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/bahan.dart';
import '../models/menu.dart';
import '../providers/bahan_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';

class _Row {
  String? bahanId;
  final TextEditingController jumlah;
  _Row({this.bahanId, String text = ''})
      : jumlah = TextEditingController(text: text);
}

class MenuFormScreen extends StatefulWidget {
  final Menu? menu;
  const MenuFormScreen({super.key, this.menu});

  @override
  State<MenuFormScreen> createState() => _MenuFormScreenState();
}

class _MenuFormScreenState extends State<MenuFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.menu?.nama ?? '');
  final List<_Row> _rows = [];
  late final Set<String> _tag = {...?widget.menu?.tag};
  bool _saving = false;

  bool get _isEdit => widget.menu != null;

  @override
  void initState() {
    super.initState();
    final semua = context.read<BahanProvider>().all;
    for (final b in widget.menu?.bahan ?? <BahanMenu>[]) {
      // Bahan yang sudah dihapus dilewati.
      if (semua.any((x) => x.id == b.bahanId)) {
        _rows.add(_Row(bahanId: b.bahanId, text: _fmt(b.jumlah)));
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    for (final r in _rows) {
      r.jumlah.dispose();
    }
    super.dispose();
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  double? _parse(String s) => double.tryParse(s.replaceAll(',', '.'));

  Bahan? _find(List<Bahan> semua, String? id) {
    for (final b in semua) {
      if (b.id == id) return b;
    }
    return null;
  }

  int _total(List<Bahan> semua) {
    var t = 0.0;
    for (final r in _rows) {
      final b = _find(semua, r.bahanId);
      final j = _parse(r.jumlah.text);
      if (b != null && j != null) t += b.harga * j;
    }
    return t.round();
  }

  Future<void> _save(List<Bahan> semua) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_form.currentState!.validate()) return;
    if (_rows.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
            const SnackBar(content: Text('Tambahkan minimal 1 bahan')));
      return;
    }
    final provider = context.read<MenuProvider>();
    final navigator = Navigator.of(context);

    final bahan = <BahanMenu>[];
    for (final r in _rows) {
      final b = _find(semua, r.bahanId)!;
      bahan.add(BahanMenu(
        bahanId: b.id,
        nama: b.nama,
        satuan: b.satuan,
        jumlah: _parse(r.jumlah.text)!,
      ));
    }
    final data = Menu(
      id: widget.menu?.id ?? '',
      nama: _nama.text.trim(),
      bahan: bahan,
      tag: _tag.toList(),
    );

    setState(() => _saving = true);
    final err = _isEdit ? await provider.update(data) : await provider.add(data);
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
      ..showSnackBar(
          SnackBar(content: Text(_isEdit ? 'Menu diperbarui' : 'Menu ditambahkan')));
  }

  
  Widget _tagChip(String label, String value) {
    final on = _tag.contains(value);
    return FilterChip(
      label: Text(label),
      selected: on,
      showCheckmark: false,
      selectedColor: AppColors.pandan,
      backgroundColor: AppColors.kapas,
      side: BorderSide(color: on ? AppColors.pandan : AppColors.rotan),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w800,
        color: on ? Colors.white : AppColors.kopi,
      ),
      onSelected: (v) => setState(() => v ? _tag.add(value) : _tag.remove(value)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semua = context.watch<BahanProvider>().all;
    final sisa = semua
        .where((b) => !_rows.any((r) => r.bahanId == b.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah menu' : 'Tambah menu'),
        backgroundColor: AppColors.kremGading,
        scrolledUnderElevation: 0,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Nama menu, misalnya Nasi Telur Dadar',
                prefixIcon: Icon(Icons.ramen_dining_outlined),
              ),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return 'Nama menu wajib diisi';
                if (s.length < 3) return 'Nama terlalu pendek';
                return null;
              },
            ),
                        const SizedBox(height: 16),
            const Text('Ciri menu',
                style: TextStyle(
                    color: AppColors.sogan,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _tagChip('Pedas', MenuTag.pedas),
                _tagChip('Seafood', MenuTag.seafood),
              ],
            ),
            const SizedBox(height: 22),
            Text('Bahan yang dipakai',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Jumlah memakai satuan bahan (kg, ikat, dan lain-lain)',
                style: TextStyle(color: AppColors.sogan, fontSize: 12.5)),
            const SizedBox(height: 12),
            if (semua.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.terakotaMuda,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                    'Belum ada bahan. Tambah bahan dulu di tab Bahan, lalu kembali ke sini.'),
              ),
            for (var i = 0; i < _rows.length; i++) ...[
              _bahanRow(i, semua),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: sisa.isEmpty
                  ? null
                  : () => setState(() => _rows.add(_Row())),
              icon: const Icon(Icons.add),
              label: const Text('Tambah bahan'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
                foregroundColor: AppColors.terakota,
                side: const BorderSide(color: AppColors.terakota, width: 1.5),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.pandanMuda,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Perkiraan biaya per porsi',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(rupiah(_total(semua)),
                      style: const TextStyle(
                          color: AppColors.pandan,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _saving ? null : () => _save(semua),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Text('Simpan menu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bahanRow(int i, List<Bahan> semua) {
    final row = _rows[i];
    final pilihan = semua
        .where((b) =>
            b.id == row.bahanId || !_rows.any((r) => r.bahanId == b.id))
        .toList();
    final satuan = _find(semua, row.bahanId)?.satuan ?? '';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.kapas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.rotan, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ObjectKey(row),
                  initialValue: row.bahanId,
                  isExpanded: true,
                  decoration: const InputDecoration(hintText: 'Pilih bahan'),
                  items: [
                    for (final b in pilihan)
                      DropdownMenuItem(
                        value: b.id,
                        child: Text(
                          '${b.nama} (${rupiah(b.harga)}/${b.satuan})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => row.bahanId = v),
                  validator: (v) => v == null ? 'Pilih bahan' : null,
                ),
              ),
              IconButton(
                tooltip: 'Hapus baris',
                icon: const Icon(Icons.close, color: AppColors.cabai),
                onPressed: () => setState(() {
                  _rows.removeAt(i).jumlah.dispose();
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: row.jumlah,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Jumlah, misalnya 0,1',
              suffixText: satuan,
              prefixIcon: const Icon(Icons.scale_outlined),
            ),
            validator: (v) {
              final n = _parse(v ?? '');
              if (n == null || n <= 0) return 'Jumlah harus lebih dari 0';
              return null;
            },
          ),
        ],
      ),
    );
  }
}