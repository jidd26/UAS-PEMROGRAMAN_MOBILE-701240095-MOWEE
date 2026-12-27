# Mowee

Aplikasi Flutter untuk menyusun **menu masakan seminggu sesuai budget**, dibuat untuk anak kos dan siapa saja yang masak sendiri.

| | |
|---|---|
| Nama | M. Zahid Abdul Hafizh |
| NIM | 701240095 |
| Kelas | SI 5D |
| Program Studi | Sistem Informasi, UIN Sulthan Thaha Saifuddin Jambi |
| Mata Kuliah | Pemrograman Mobile (SIF65005) |
| Dosen | Ahmad Nasukha |

## Masalah yang Diselesaikan

Anak kos sering bingung mau masak apa, lupa bahan yang dibutuhkan, dan uang belanja habis sebelum seminggu. Mowee menghitung biaya tiap menu dan menyusun menu mingguan sesuai budget.

## Screenshot

| Splash | Login | Daftar | Beranda |
|---|---|---|---|
| <img src="screenshots/splash.jpg" width="200"> | <img src="screenshots/login.jpg" width="200"> | <img src="screenshots/daftar.jpg" width="200"> | <img src="screenshots/beranda.jpg" width="200"> |

| Tambah Bahan | Tambah Menu | Cari Menu | Akun |
|---|---|---|---|
| <img src="screenshots/tambah-bahan.jpg" width="200"> | <img src="screenshots/tambah-menu.jpg" width="200"> | <img src="screenshots/cari-menu.jpg" width="200"> | <img src="screenshots/akun.jpg" width="200"> |

## Fitur

- **Akun:** daftar dan masuk dengan email, reset kata sandi, ubah nama, email, dan kata sandi.
- **Bahan:** catat harga sekali beli dan isinya (gram, ml, butir, keping, saset, botol, bungkus, buah, ikat, papan). Geser untuk menghapus.
- **Menu:** buat menu beserta jumlah bahan yang dipakai, biaya per menu dihitung otomatis.
- **Rencana mingguan:** rekomendasi menu sesuai budget, masak 1 atau 2 kali sehari, pilihan selera, dan ganti menu.
- **Beranda:** sisa budget, menu hari ini dan besok beserta rincian bahannya.
- **Pengingat masak:** notifikasi sesuai jam masak yang bisa diatur.
- **Riwayat:** daftar rencana yang pernah disimpan.

## Cara Hitung Biaya

```
biaya bahan = harga sekali beli x jumlah dipakai / isi sekali beli
```

Contoh: telur Rp20.000 isi 10 butir, dipakai 1 butir, biayanya Rp2.000.

## Teknologi

- Flutter dan Dart
- Firebase Authentication
- Cloud Firestore
- Provider (state management)
- flutter_local_notifications dan timezone
- google_fonts (Quicksand)

Versi Flutter: 3.x (Dart 3.14.2 atau lebih baru).

## Sumber Paket dan Aset

- Paket diambil dari [pub.dev](https://pub.dev), daftar dan versinya ada di `pubspec.yaml`.
- Font Quicksand dari [Google Fonts](https://fonts.google.com/specimen/Quicksand).
- Ikon antarmuka dari Material Icons.

## Unduh dan Video

- APK: [GitHub Releases](https://github.com/jidd26/UAS-PEMROGRAMAN_MOBILE-701240095-MOWEE/releases/latest)
- Video penjelasan: (https://drive.google.com/drive/folders/1HZZWlG3IxEf5wiB5IUdfh3XgBmE86z6d)

## Struktur Folder

```
lib/
├── models/     # struktur data
├── services/   # Firebase, notifikasi, rekomendasi
├── providers/  # state aplikasi
├── screens/    # halaman
├── widgets/    # komponen pakai ulang
├── theme/      # warna, tema, transisi
├── utils/      # format dan validasi
└── main.dart
```

## Menjalankan Proyek

Kebutuhan: Flutter SDK (Dart 3.14.2 atau lebih baru), JDK 17, Android SDK 37, dan HP atau emulator Android.

```bash
git clone https://github.com/jidd26/UAS-PEMROGRAMAN_MOBILE-701240095-MOWEE.git
cd UAS-PEMROGRAMAN_MOBILE-701240095-MOWEE
flutter pub get
```

File konfigurasi Firebase tidak disertakan di repo, jadi buat dulu dengan proyek Firebase sendiri:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Di Firebase Console, aktifkan **Authentication (Email/Password)** dan **Cloud Firestore**. Lalu jalankan:

```bash
flutter run
```

## Pengujian dan Build

```bash
flutter analyze
flutter test
flutter build apk --release
```

APK ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Catatan

- Notifikasi hanya tersedia di Android dan butuh izin notifikasi. Waktu munculnya bisa terlambat karena pengaturan hemat baterai.
- Pengingat lewat email belum tersedia.
- Stok sisa bahan belum dicatat.
