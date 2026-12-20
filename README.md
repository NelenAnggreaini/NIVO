# NIVO — Media Pembelajaran Interaktif

NIVO adalah prototype aplikasi mobile berbasis Flutter yang dikembangkan untuk mendukung pembelajaran melalui materi, evaluasi, dan remedial interaktif.

## Deskripsi Proyek

NIVO berfokus pada materi pengenalan Flutter dan widget, meliputi:
- Pengenalan Flutter
- Struktur Project Flutter
- Widget Dasar
- Flutter dan Widget
- Layout dan Navigasi

Prototype ini dikembangkan sebagai proyek Ujian Tengah Semester (UTS) mata kuliah Mobile Programming. Fitur dan mekanisme penyimpanan masih dalam tahap pengembangan.

## Teknologi

- **Framework:** Flutter
- **Bahasa pemrograman:** Dart
- **IDE:** Visual Studio Code
- **Version control:** Git dan GitHub

## Struktur Folder

- `lib/` — kode utama aplikasi
- `test/` — berkas pengujian Flutter
- `android/` — konfigurasi platform Android
- `ios/` — konfigurasi platform iOS
- `web/` — konfigurasi platform web
- `pubspec.yaml` — konfigurasi proyek dan dependensi

## Cara Menjalankan Proyek

Pastikan Flutter SDK sudah terpasang dan dikonfigurasi di komputer.

1. Clone repository:

   ```bash
   git clone https://github.com/NelenAnggreaini/NIVO.git
   ```

2. Masuk ke folder proyek:

   ```bash
   cd NIVO
   ```

3. Unduh dependensi:

   ```bash
   flutter pub get
   ```

4. Jalankan aplikasi pada emulator atau perangkat yang tersedia:

   ```bash
   flutter run
   ```

Perintah tersebut merupakan langkah menjalankan proyek Flutter. Keberhasilan build dan eksekusi aplikasi bergantung pada konfigurasi lingkungan pengembangan.

## Status Pengembangan

NIVO masih berupa prototype yang dikembangkan secara bertahap. Beberapa bagian, seperti pengelolaan progres belajar dan penyempurnaan fitur, masih memiliki keterbatasan dan dapat dikembangkan lebih lanjut.

## Profil Siswa dan Firebase

Profil siswa disimpan di Cloud Firestore pada `users/{uid}`. Avatar dipilih dari
aset SVG lokal di `assets/avatars/`, sedangkan ID avatar tersimpan di dokumen
profil siswa agar pilihan tetap mengikuti akun setelah login kembali. Avatar NIVO
digunakan jika profil belum memiliki pilihan avatar yang valid.

## Repository

GitHub: https://github.com/NelenAnggreaini/NIVO
