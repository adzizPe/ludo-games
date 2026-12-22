# Diagnostik

- Bila Dart 3.5.4 muncul, periksa where.exe flutter dan where.exe dart. Dahulukan bin dari Flutter 3.35.7 untuk terminal aktif dan pilih SDK yang sama di VS Code.
- Bila host hilang, jalankan dart tools/bootstrap.dart dari root. Bila host yang ada gagal validasi, periksa namespace, applicationId, paket Kotlin dan label sebelum memperbaiki manual. Jangan hapus host yang sudah disesuaikan.
- Bila Kotlin mengeluhkan different roots di Windows, letakkan PUB_CACHE pada drive proyek lalu ulangi flutter pub get, atau gunakan kotlin.incremental=false seperti konfigurasi proyek. Ini memengaruhi waktu build, tanpa mengubah aturan game.
- Bila HP tidak muncul, periksa adb devices dan konfirmasi debugging USB di HP. Gunakan kabel data. Peringatan Chrome dan Visual Studio tidak diperlukan untuk target Android.
- Bila simpanan ditolak, jangan mulai permainan baru sebelum memutuskan untuk menggantinya. Simpan versi aplikasi lama jika ID-nya berbeda.
- Bila APK hilang, periksa hasil --split-per-abi. Satu APK dari --analyze-size tidak cukup untuk gate tiga ABI.

Bila GeneratedPluginRegistrant merujuk integration_test saat build release, pastikan tidak ada flutter test atau flutter pub get lain yang sedang mengubah berkas yang dihasilkan. Tunggu proses lain selesai, lalu ulangi build release. Jangan edit registrant manual atau membundel plugin tes dalam rilis.

Hindari --no-pub ketika beralih antara mode pengujian dan release pada SDK ini. Build pembanding dengan opsi itu mereproduksi registrant tes yang tertinggal. Gunakan flutter build apk --release --split-per-abi secara langsung.

Bila INSTALL_FAILED_INSUFFICIENT_STORAGE muncul, gunakan perangkat uji dengan cukup ruang. Jangan menghapus data atau aplikasi pemain untuk memaksa instalasi. Periksa adb shell df -h /data. Flutter test dapat menimpa app-debug.apk dengan APK khusus tes. Buat ulang flutter build apk --debug setelah pengujian untuk mendapatkan game utama.
