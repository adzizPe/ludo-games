# Distribusi internal

GitHub Actions Ludo Android menjalankan audio dan verify pada PR, push main, tag v* dan manual. Runner Ubuntu memakai Flutter 3.35.7, JDK 17 serta cache Gradle. PR menjalankan analisis, tes, pemeriksaan format, audio dan 300 simulasi. Tag dan opsi stress manual menambah 10.000 simulasi.

Selain PR, verify membangun debug dan tiga split release, memvalidasi metadata dan ukuran lalu menyiapkan arsip terpisah. Pilih Actions → Ludo Android → run sukses → Artifacts. Unduh ludo-release atau ludo-debug, ekstrak dan cocokkan SHA256SUMS dengan Get-FileHash -Algorithm SHA256. test-reports menyertakan JSON, LCOV dan lockfile. Hanya tag v* yang membuat draf internal sesudah kedua job sukses. Tidak ada publikasi otomatis.

APK release saat ini menggunakan kunci debug lokal atau runner. Kunci dari run berbeda dapat tidak cocok. Jangan hapus instalasi berisi progres demi mengatasi konflik tanda tangan. Gunakan perangkat uji terpisah. Pertahankan ID com.games.ludogames. Peralihan dari ID lama berarti aplikasi terpisah.

Sebelum publikasi, verifikasi hak aset dan ikon, versionCode, signing produksi di luar Git, AAB, kebijakan toko, perangkat sasaran serta uji pembaruan. Hentikan distribusi bila regresi terkonfirmasi. Siapkan perbaikan dengan versionCode lebih tinggi dan uji lagi simpanan lama.
