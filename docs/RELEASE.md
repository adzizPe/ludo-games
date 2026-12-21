# Distribusi internal

Push main, PR, tag v* dan Run workflow memicu verify. Job memakai Ubuntu, Flutter 3.35.7 dan JDK 17. Hasilnya APK debug, SHA256SUMS, laporan cakupan dan lockfile. Simpan pubspec.lock yang berhasil diselesaikan dalam Git. Periksa tab Actions jika setup gagal.

Untuk kandidat internal, sesuaikan version di pubspec.yaml dan CHANGELOG.md lalu commit. Setelah main lulus, pemilik dapat menjalankan git tag -a v0.2.0 -m "Internal 0.2.0" lalu git push origin v0.2.0. Hanya push tag yang memicu job draft setelah verify dan audio lulus. Job memerlukan izin contents write. Draf berisi APK debug dan checksum. Jika draf sudah ada, tinjau manual sebelum mencoba lagi.

Tidak ada unggahan Play Store otomatis. Sebelum rilis publik, tetapkan application ID, ikon, versionCode yang meningkat, keystore produksi di luar git, konfigurasi signing release dan pengujian AAB. Jangan memakai kunci debug untuk publikasi. Untuk rollback internal, hentikan distribusi, revert perubahan, uji simpanan lama dan buat versi baru.
