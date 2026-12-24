import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/menu.dart';
import '../providers/bahan_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/muncul.dart'; // NEW
import '../utils/format.dart';
import '../widgets/app_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'menu_form_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _open(BuildContext context, [Menu? menu]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MenuFormScreen(menu: menu)),
    );
  }

  Future<void> _delete(BuildContext context, Menu m) async {
    final provider = context.read<MenuProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      title: 'Hapus menu?',
      message: '${m.nama} akan dihapus dari daftar menu.',
      confirmLabel: 'Hapus',
      iconBg: const Color(0xFFF6D5D0),
      iconColor: AppColors.cabai,
      confirmColor: AppColors.cabai,
    );
    if (ok != true) return;
    final err = await provider.remove(m.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(err ?? '${m.nama} dihapus'),
        action: err == null
            ? SnackBarAction(
                label: 'Batal',
                textColor: AppColors.kunyit,
                onPressed: () => provider.add(m),
              )
            : null,
      ));
  }

  Widget _body(BuildContext context, MenuProvider p) {
    if (p.loading) return const LoadingView(message: 'Memuat menu...');
    if (p.error != null) return ErrorView(message: p.error!, onRetry: p.retry);
    if (p.items.isEmpty) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Belum ada menu',
        subtitle: 'Buat menu pertama dari bahan yang kamu punya',
        actionLabel: 'Tambah menu',
        onAction: () => _open(context),
      );
    }
    final semua = context.watch<BahanProvider>().all;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 160),
      itemCount: p.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final m = p.items[i];
        return Muncul(key: ValueKey(m.id), urutan: i, child: Material(
          color: AppColors.kapas,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.rotan, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _open(context, m),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.pandanMuda,
                    child: Icon(Icons.ramen_dining_outlined,
                        color: AppColors.pandan),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700)),
                        Text(
                            '${m.bahan.length} bahan · ${rupiah(m.biaya(semua))}'
                            '${m.tag.isEmpty ? '' : ' · ${m.tag.map(labelTag).join(', ')}'}',
                            style: const TextStyle(
                                color: AppColors.sogan, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah',
                    icon: const Icon(Icons.edit_outlined,
                        size: 20, color: AppColors.sogan),
                    onPressed: () => _open(context, m),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: AppColors.cabai),
                    onPressed: () => _delete(context, m),
                  ),
                ],
              ),
            ),
          ),
        ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MenuProvider>();
    final t = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Menu', style: t.headlineLarge),
                    const Text('Resep dan biaya per porsi',
                        style: TextStyle(color: AppColors.sogan)),
                  ],
                ),
              ),
              Expanded(child: _body(context, p)),
            ],
          ),
          Positioned(
            right: 24,
            bottom: 100,
            child: FloatingActionButton(
              onPressed: () => _open(context),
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