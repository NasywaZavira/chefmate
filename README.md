# ChefMate

Aplikasi mobile resep & rencana makan — Tugas Akhir Mata Kuliah Pemrograman Mobile (ILK3105). Dibangun dengan Flutter. Data resep, kalender, dan daftar belanja menggunakan state di memori; chatbot memakai Gemini Developer API.

## Unduh APK (Android)

Tidak perlu build sendiri. Unduh APK terbaru di halaman **[Releases](https://github.com/NasywaZavira/chefmate/releases)**, lalu install di HP Android. Kalau diminta, izinkan "Instal dari sumber tidak dikenal".

## Fitur utama

- **Beranda** — jelajah & cari resep (judul/bahan), filter kategori.
- **Kalender** — rencana makan per tanggal, modul CRUD dengan relasi ke resep.
- **Daftar Belanja** — modul CRUD kedua, tandai dibeli, bagikan lewat clipboard.
- **Detail Resep** — bahan, alat, langkah, bookmark resep favorit.
- **Chatbot** — asisten AI tanya-jawab seputar bahan/resep.
- **Profil & Pengaturan** — preferensi diet, anggaran, notifikasi.

## Cara menjalankan dari source code

1. Pastikan Flutter SDK sudah terpasang (`flutter --version`).
2. Clone repo ini, lalu masuk ke foldernya:

   ```
   git clone https://github.com/NasywaZavira/chefmate.git
   cd chefmate
   ```

3. Ambil dependency:

   ```
   flutter pub get
   ```

4. Salin `gemini.env.json.example` menjadi `gemini.env.json`, lalu isi dengan API key dari Google AI Studio.
5. Jalankan di emulator/device yang sudah terhubung:

   ```
   flutter run --dart-define-from-file=gemini.env.json
   ```

   Tanpa langkah 4, aplikasi tetap jalan tetapi fitur chatbot tidak aktif.

6. (Opsional) jalankan test:

   ```
   flutter test
   ```

## Build APK

```
flutter build apk --release --dart-define-from-file=gemini.env.json
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Struktur folder

```
lib/
  data/            data resep/kategori dummy + repository simulasi
  models/          model data (Recipe, MealPlanEntry, ShoppingItem, Category)
  screens/         semua layar UI
  state/           AppState (penyimpanan di memori, ChangeNotifier)
  theme/           warna, tipografi, style komponen bersama
assets/images/     gambar aplikasi
test/              unit/widget test
```

## Catatan data simulasi

Data aplikasi (`AppState`) hidup di memori dan reset setiap aplikasi dijalankan ulang. Operasi simpan/hapus di modul Kalender dan Daftar Belanja lewat `AppRepository` (`lib/data/app_repository.dart`), yang menambahkan jeda ~700ms dan opsi `simulateError` untuk menguji skenario loading/gagal/coba-lagi — ada toggle "Simulasikan gagal (untuk demo/uji)" di masing-masing form untuk memicunya.

## Catatan keamanan API key

`gemini.env.json` berisi API key dan sengaja tidak dilacak Git. API key yang dimasukkan ke aplikasi Flutter tetap dapat diekstrak dari APK yang didistribusikan; gunakan backend proxy untuk aplikasi production.
