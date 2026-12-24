// NEW: ubah nama, email, dan kata sandi
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late final _nama =
      TextEditingController(text: context.read<AuthProvider>().name);
  final _email = TextEditingController();
  final _sandiEmail = TextEditingController();
  final _sandiLama = TextEditingController();
  final _sandiBaru = TextEditingController();

  @override
  void dispose() {
    for (final c in [_nama, _email, _sandiEmail, _sandiLama, _sandiBaru]) {
      c.dispose();
    }
    super.dispose();
  }

  void _pesan(String s) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s)));

  Future<void> _jalankan(
      String? salah, Future<bool> Function() aksi, String sukses) async {
    if (salah != null) return _pesan(salah);
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await aksi();
    if (mounted) _pesan(ok ? sukses : auth.error ?? 'Gagal menyimpan');
  }

  Widget _judul(String s) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(s, style: Theme.of(context).textTheme.titleLarge),
      );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sibuk = auth.loading;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Profil'),
          backgroundColor: AppColors.kremGading,
          scrolledUnderElevation: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
        children: [
          _judul('Nama'),
          AppTextField(
              controller: _nama,
              hint: 'Nama kamu',
              icon: Icons.person_outline),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: sibuk
                ? null
                : () => _jalankan(
                      _nama.text.trim().isEmpty ? 'Nama wajib diisi' : null,
                      () => auth.ubahNama(_nama.text.trim()),
                      'Nama diperbarui',
                    ),
            child: const Text('Simpan nama'),
          ),
          _judul('Email'),
          Text('Sekarang: ${auth.email}',
              style: const TextStyle(color: AppColors.sogan)),
          const SizedBox(height: 10),
          AppTextField(
              controller: _email,
              hint: 'Email baru',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 10),
          AppTextField(
              controller: _sandiEmail,
              hint: 'Kata sandi sekarang',
              icon: Icons.lock_outline,
              isPassword: true),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: sibuk
                ? null
                : () => _jalankan(
                      Validators.email(_email.text) ??
                          Validators.password(_sandiEmail.text),
                      () => auth.ubahEmail(
                          _email.text.trim(), _sandiEmail.text),
                      'Cek email baru, lalu klik link verifikasinya',
                    ),
            child: const Text('Ubah email'),
          ),
          _judul('Kata sandi'),
          AppTextField(
              controller: _sandiLama,
              hint: 'Kata sandi lama',
              icon: Icons.lock_outline,
              isPassword: true),
          const SizedBox(height: 10),
          AppTextField(
              controller: _sandiBaru,
              hint: 'Kata sandi baru',
              icon: Icons.lock_reset,
              isPassword: true),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: sibuk
                ? null
                : () => _jalankan(
                      Validators.password(_sandiLama.text) ??
                          Validators.password(_sandiBaru.text),
                      () => auth.ubahSandi(_sandiBaru.text, _sandiLama.text),
                      'Kata sandi diperbarui',
                    ),
            child: const Text('Ubah kata sandi'),
          ),
        ],
      ),
    );
  }
}
