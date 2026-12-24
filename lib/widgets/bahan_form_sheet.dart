import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/bahan.dart';
import '../providers/bahan_provider.dart';
import '../theme/app_colors.dart';

Future<void> showBahanSheet(BuildContext context, {Bahan? bahan}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.kapas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    ),
    builder: (_) => _BahanForm(bahan: bahan),
  );
}

class _BahanForm extends StatefulWidget {
  final Bahan? bahan;
  const _BahanForm({this.bahan});

  @override
  State<_BahanForm> createState() => _BahanFormState();
}

class _BahanFormState extends State<_BahanForm> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.bahan?.nama ?? '');
  late final _harga = TextEditingController(
      text: widget.bahan == null ? '' : widget.bahan!.harga.toString());
  late String _satuan = widget.bahan?.satuan ?? 'gram';
  // NEW: isi sekali beli
  late final _isi = TextEditingController(
      text: widget.bahan == null ? '' : widget.bahan!.isi.toString());
  bool _saving = false;

  bool get _isEdit => widget.bahan != null;

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _isi.dispose(); // NEW
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final provider = context.read<BahanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    final data = Bahan(
      id: widget.bahan?.id ?? '',
      nama: _nama.text.trim(),
      harga: int.parse(_harga.text),
      satuan: _satuan,
      isi: int.parse(_isi.text), // NEW
    );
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
      ..showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Bahan diperbarui' : 'Bahan ditambahkan')));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, bottom + 24),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_isEdit ? 'Ubah bahan' : 'Tambah bahan',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Nama bahan',
                prefixIcon: Icon(Icons.shopping_basket_outlined),
              ),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return 'Nama bahan wajib diisi';
                if (s.length < 2) return 'Nama terlalu pendek';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _harga,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: 'Harga sekali beli' /* UBAH */,
                prefixIcon: Icon(Icons.payments_outlined),
                prefixText: 'Rp ',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Harga wajib diisi';
                final n = int.tryParse(v);
                if (n == null || n <= 0) return 'Harga harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 18),
            const Text('Satuan',
                style: TextStyle(
                    color: AppColors.sogan,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final s in daftarSatuan) // UBAH
                  ChoiceChip(
                    label: Text(s),
                    selected: _satuan == s,
                    showCheckmark: false,
                    selectedColor: AppColors.pandan,
                    backgroundColor: AppColors.kapas,
                    side: BorderSide(
                        color: _satuan == s
                            ? AppColors.pandan
                            : AppColors.rotan),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _satuan == s ? Colors.white : AppColors.kopi,
                    ),
                    onSelected: (_) => setState(() => _satuan = s),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // NEW: isi sekali beli
            TextFormField(
              controller: _isi,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: 'Dapat berapa, mis. 10',
                prefixIcon: const Icon(Icons.scale_outlined),
                suffixText: _satuan,
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n <= 0) return 'Isi harus lebih dari 0';
                return null;
              },
            ),
            // NEW: tombol cepat untuk berat dan cairan
            if (_satuan == 'gram' || _satuan == 'ml')
              Wrap(
                spacing: 8,
                children: [
                  for (final n in [100, 250, 500, 1000])
                    ActionChip(
                      label: Text('$n $_satuan'),
                      onPressed: () => _isi.text = '$n',
                    ),
                ],
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Text('Simpan bahan'),
            ),
          ],
        ),
      ),
    );
  }
}