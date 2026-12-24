import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/bahan.dart';
import '../providers/bahan_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/muncul.dart'; // NEW
import '../utils/format.dart';
import '../widgets/app_dialog.dart';
import '../widgets/bahan_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

class BahanScreen extends StatefulWidget {
  const BahanScreen({super.key});

  @override
  State<BahanScreen> createState() => _BahanScreenState();
}

class _BahanScreenState extends State<BahanScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(Bahan b) async {
    final provider = context.read<BahanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      title: 'Hapus bahan?',
      message: '${b.nama} akan dihapus dari daftar.',
      confirmLabel: 'Hapus',
      iconBg: const Color(0xFFF6D5D0),
      iconColor: AppColors.cabai,
      confirmColor: AppColors.cabai,
    );
    if (ok != true) return;
    final err = await provider.remove(b.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(err ?? '${b.nama} dihapus'),
        action: err == null
            ? SnackBarAction(
                label: 'Batal',
                textColor: AppColors.kunyit,
                onPressed: () => provider.add(b),
              )
            : null,
      ));
  }

  Widget _body(BahanProvider p) {
    if (p.loading) return const LoadingView(message: 'Memuat bahan...');
    if (p.error != null) {
      return ErrorView(message: p.error!, onRetry: p.retry);
    }
    if (p.totalCount == 0) {
      return EmptyState(
        icon: Icons.shopping_basket_outlined,
        title: 'Belum ada bahan',
        subtitle: 'Tambah bahan pertama kamu',
        actionLabel: 'Tambah',
        onAction: () => showBahanSheet(context),
      );
    }
    if (p.items.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'Bahan tidak ditemukan',
        subtitle: 'Coba kata kunci lain',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 160),
      itemCount: p.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final b = p.items[i];
        // NEW: geser ke kiri untuk hapus, lalu konfirmasi
        return Muncul(key: ValueKey(b.id), urutan: i, child: Dismissible(
          key: ValueKey(b.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) async {
            await _delete(b);
            return false; // daftar diperbarui oleh provider
          },
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: AppColors.cabai,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          child: _BahanTile(
            bahan: b,
            onEdit: () => showBahanSheet(context, bahan: b),
          ),
        ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BahanProvider>();
    final t = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bahan', style: t.headlineLarge),
                    const Text('Harga bahan dapurmu',
                        style: TextStyle(color: AppColors.sogan)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: TextField(
                  controller: _search,
                  onChanged: p.setQuery,
                  decoration: const InputDecoration(
                    hintText: 'Cari bahan',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(child: _body(p)),
            ],
          ),
          Positioned(
            right: 24,
            bottom: 100,
            child: FloatingActionButton(
              onPressed: () => showBahanSheet(context),
              backgroundColor: AppColors.terakota,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }
}

class _BahanTile extends StatelessWidget {
  final Bahan bahan;
  final VoidCallback onEdit;

  const _BahanTile({
    required this.bahan,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.kapas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.rotan, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.terakotaMuda,
                child: Icon(Icons.shopping_basket_outlined,
                    size: 20, color: AppColors.terakota),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bahan.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    Text('${rupiah(bahan.harga)} / ${bahan.isi} ${bahan.satuan}', // UBAH
                        style: const TextStyle(
                            color: AppColors.sogan, fontSize: 12.5)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ubah',
                icon: const Icon(Icons.edit_outlined,
                    size: 20, color: AppColors.sogan),
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}