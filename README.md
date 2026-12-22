# Ludo Games

Permainan Ludo potret untuk Android oleh **Azurium Digital Studio**. Mainkan 2–4 tim di satu perangkat atau lawan bot. Satu pertandingan bisa dilanjutkan. Fitur online belum tersedia.

Antarmuka Kepulauan Langit berasal dari paket lokal [azurium_ui](packages/azurium_ui/README.md). Splash dan menu memakai ilustrasi asli dari assets/images. Lingkaran titik biru dari splash.webp berputar selama pemuatan. Latar, logo, Nunito Bold dan suara tombol dimuat dari APK. Menu, dialog dan papan mengikuti ukuran jendela. Tombol Kembali Android membuka pilihan untuk melanjutkan atau menyimpan dan kembali ke menu.

## Menjalankan

Gunakan Flutter stable 3.35.7 (Dart 3.9.2), Android SDK 36, NDK 27.0.12077973 dan JDK 17 atau 21. Gunakan Python 3 dan FFmpeg dengan ffprobe untuk validasi audio. Pilih SDK yang sama di terminal dan VS Code.

```sh
flutter doctor -v
dart tools/bootstrap.dart
cd packages/azurium_ui
flutter pub get
cd example
flutter pub get
cd ../../..
flutter pub get
flutter devices
flutter run -d DEVICE_ID
```

Host Android disertakan. Bootstrap memeriksa identitas host atau membuatnya bila belum ada. Ganti DEVICE_ID dengan ID dari Flutter. Untuk HP aktifkan USB debugging dan setujui koneksi komputer. Di VS Code pasang ekstensi Flutter, pilih **Flutter: Change SDK**, pilih HP, lalu jalankan **Ludo • Debug** dengan F5. Lihat [panduan pengembangan](docs/DEVELOPMENT_GUIDE.md).

Android memakai `com.games.ludogames` dan label **Ludo Games**. Paket Dart tetap `ludo_azurium`. Jika versi ber-ID lama terpasang, Android menganggapnya aplikasi terpisah. Progres dan pengaturan lama tidak otomatis berpindah. Pertahankan instalasi lama selama progresnya dibutuhkan.

## Pemeriksaan

Untuk melihat hasil tanpa instalasi, buka build/Galeri-Ludo.html di browser. Untuk membuat ulang galeri perbandingan, simpan hasil render versi sebelumnya dari build/preview ke build/preview-before-trophy, jalankan flutter test test/preview_ui.dart untuk versi baru lalu python tools/preview_gallery.py. Kedua versi perlu menyertakan 23 bingkai lemparan.

Gunakan perangkat khusus tes untuk integrasi. Flutter dapat mencopot aplikasi setelah tes dan menghapus progres dengan ID yang sama.

```sh
dart format lib test tools integration_test packages/azurium_ui/lib packages/azurium_ui/test packages/azurium_ui/example/lib
cd packages/azurium_ui
flutter analyze
flutter test
cd ../..
flutter test test/preview_ui.dart
flutter analyze
flutter test --coverage
dart tools/stress.dart 300
dart tools/stress.dart 10000
python tools/check_audio.py
flutter test integration_test/android_test.dart -d DEVICE_ID
```

## APK internal

```sh
flutter build apk --debug
flutter build apk --release --split-per-abi
dart tools/check_apk_size.dart
python tools/inspect_apk.py
flutter build apk --release --analyze-size --target-platform=android-arm64
```

Hasil di `build/app/outputs/flutter-apk/`. Batas mutlak tiap APK split 50.000.000 byte eksklusif. Gunakan `app-arm64-v8a-release.apk` untuk HP ARM64. APK analisis tunggal tidak menggantikan hasil split. Semua build internal memakai kunci debug. Lihat [laporan ukuran](docs/APK_SIZE_REPORT.md) dan [panduan rilis](docs/RELEASE.md).

Windows menyediakan `run_tests.bat`, `check_quality.bat`, `build_android.bat` dan `build_release.bat`. Pada GitHub Actions pilih **Ludo Android** lalu run yang sukses dan unduh **ludo-debug**, **ludo-release** atau **test-reports**. PR hanya menjalankan pemeriksaan ringan.

## Struktur dan kontribusi

`lib/main.dart` memulai aplikasi. `lib/app` mengelola layar dan dialog, `lib/features/gameplay` memuat aturan, bot, pengendali, simpanan dan papan. `lib/core/audio` memisahkan plugin dari UI. Lihat [arsitektur](docs/ARCHITECTURE.md), [aturan](docs/GAME_RULES.md), [audit](docs/AUDIT_REPORT.md), [kontribusi](CONTRIBUTING.md) dan [keamanan](SECURITY.md).

### Giliran dan absensi

Balon “Lempar yuk!” menunjuk kartu pemain aktif. Ketuk dadu pada kartu tersebut. Setelah 30 detik aktif, game melempar otomatis. Pemain 1 berada di kanan bawah. Ketuk pion bercahaya secara langsung. Semua petak aman meski ditempati lawan. Jika area sentuh bertumpuk, pion terdekat yang bisa bergerak dipilih. Absensi menghitung tanggal lokal berbeda tanpa menghapus kemajuan jika sehari terlewat. Hadiah hari ke-14 berupa lencana Bintang Azurium. Data ini hanya ada di perangkat dan tidak memverifikasi status penguji Play.

Versi dengan integrasi Play memeriksa pembaruan saat dibuka dan saat kembali aktif. Jika Play menawarkan versi lebih tinggi, panel wajib update mengarahkan pemain ke toko. Uji dengan akun yang berhak menerima versi lebih tinggi. Versi lama tanpa integrasi tidak dapat menampilkan panel ini.

## Persiapan Play Store

Lihat [panduan pembuatan aplikasi dan pengujian](docs/PLAY_CONSOLE.md). Gameplay dapat berjalan offline. Android release memakai AdMob dengan akses jaringan dan pemeriksaan persetujuan.
