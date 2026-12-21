# Ludo Games · Azurium Digital Studio

Prototipe Android Flutter 0.2.0. Main offline melawan komputer atau bergantian 2–4 orang di satu HP. Papan 13 × 13, pion manusia, simpan otomatis dan musik orisinal. Tombol online masih membuka informasi. Belum ada backend, iklan atau akun.

## Mulai di Windows

1. Ekstrak ZIP. Buka folder **ludo-games** yang memuat pubspec.yaml di VS Code. Aktifkan ekstensi Flutter dan Dart.
2. Siapkan Flutter, Android SDK, JDK 17 dan emulator atau HP. CI menargetkan Flutter 3.35.7. Periksa terminal dengan `flutter doctor -v`.
3. Untuk jalur cepat jalankan **build_android.bat**. Skrip membuat host Android jika belum ada, memasang paket, memformat kode, menjalankan analisis dan tes lalu membuat APK debug di `build/app/outputs/flutter-apk/app-debug.apk`. Internet diperlukan saat setup.
4. Untuk mengembangkan tanpa membuat APK, pilih Terminal → Run Task → **Ludo • Setup**, pilih perangkat di VS Code lalu tekan F5. Jalur manual berikut juga bisa digunakan.

```sh
dart tools/bootstrap.dart
flutter pub get
dart format lib test tools integration_test
flutter analyze
flutter test --coverage
flutter run
```

Folder android dan pubspec.lock dibuat pada setup pertama. Bootstrap memakai templat lokal di direktori sementara dan tidak menimpa folder android yang sudah ada. Setelah setup berhasil, commit keduanya. Jangan jalankan flutter create di root untuk menghindari berkas contoh tambahan. Aplikasi memakai ID awal com.azuriumdigitalstudio.ludo_azurium dan ikon launcher bawaan. Tetapkan identitas final sebelum publikasi.

## GitHub pertama kali

Buat repository kosong, disarankan private, tanpa README otomatis. Sesudah setup dan pengecekan, ganti NAMA_AKUN di bawah.

```sh
git init -b main
git add .
git status --short
git diff --cached --stat
git commit -m "feat: initialize Azurium Ludo offline"
git remote add origin https://github.com/NAMA_AKUN/ludo-games.git
git push -u origin main
```

Periksa daftar file sebelum commit. Setelah push, buka Actions → Ludo Android → run terkait → Artifacts. Unduh ludo-debug bila semua tahap berhasil. Jangan jadikan APK debug sebagai rilis publik.

## Peta proyek

- [AGENTS.md](AGENTS.md) untuk Codex, [CONTRIBUTING.md](CONTRIBUTING.md) untuk alur perubahan.
- [Desain permainan](docs/GDD.md) dan [aturan](docs/GAME_RULES.md).
- [Arsitektur](docs/ARCHITECTURE.md) dan [keputusan teknis](docs/TDD.md).
- [Tampilan](docs/DESIGN_SYSTEM.md), [aset](docs/ASSET_GUIDELINES.md), [audio](docs/AUDIO_GUIDELINES.md), [asal aset](docs/ASSET_LICENSES.md).
- [Pengujian](docs/TESTING.md), [kinerja](docs/PERFORMANCE.md), [keamanan](SECURITY.md).
- [Rilis](docs/RELEASE.md), [rencana](docs/ROADMAP.md), [monetisasi](docs/MONETIZATION.md), [perubahan](CHANGELOG.md).

Paket sumber ini belum dikompilasi atau dijalankan di perangkat. Gunakan hasil CI pertama dan uji HP untuk menilai kesiapan.
