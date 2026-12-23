# Ludo Games di Google Play Console

Versi yang disiapkan adalah 7.0.2 (4007), paket com.games.ludogames, pengembang Azurium Digital Studio. Kerjakan bagian 1 dan 2 sebelum unggah.

## 1. Buat aplikasi

1. Buka [Play Console](https://play.google.com/console/) dan pilih akun developer yang benar. Periksa apakah Ludo Games sudah terdaftar agar tidak membuat entri ganda.
2. Di Semua aplikasi, pilih Buat aplikasi. Pilih Bahasa Indonesia dan isi nama Ludo Games. Pilih Game. Pilih Gratis jika memang akan didistribusikan gratis dengan iklan.
3. Isi email kontak aktif dan konfirmasi deklarasi setelah dibaca. Klik Buat aplikasi. Nama paket berasal dari berkas Android yang diunggah. Pastikan paket tepat sebelum unggahan pertama.
4. Buka Dasbor aplikasi dan selesaikan tugas penyiapan. Isi kategori Papan, kontak, bahasa, nama, deskripsi pendek dan panjang, ikon, grafik fitur dan screenshot permainan aktual. Hindari janji hadiah yang belum dapat diberikan.

Contoh deskripsi pendek

> Main Ludo bersama teman di satu HP atau lawan bot. Kejar lawan dan rebut finis!

Lihat [pembuatan aplikasi](https://support.google.com/googleplay/android-developer/answer/9859152).

## 2. Siapkan konten dan AdMob

- Buka Kebijakan dan program → Konten aplikasi. Lengkapi kebijakan privasi dengan URL publik aktif, deklarasi berisi iklan, akses aplikasi, rating konten, target usia, ID iklan, Keamanan data dan tugas lain yang muncul. Bila seluruh game bisa dimainkan tanpa login, nyatakan akses tanpa pembatasan. Periksa data SDK dan izin manifest gabungan sebelum mengisi jawaban final.
- Di AdMob, pastikan aplikasi dan unit iklan terkait dengan paket yang benar. Siapkan pesan yang berlaku di Privacy & messaging lalu publikasikan. Periksa status kesiapan aplikasi, tautan ke listing Play dan verifikasi app-ads.txt bila diminta. Jangan mengeklik iklan sendiri atau meminta tester menghasilkan klik. Untuk pengujian iklan, daftarkan perangkat pengembang sebagai perangkat uji di AdMob. Ini tetap memakai ID unit produksi.
- Jika menyasar anak atau audiens campuran, tinjau konfigurasi iklan khusus anak, SDK yang memenuhi syarat dan layar usia netral bila diperlukan sebelum distribusi. Alur persetujuan UMP saja belum menyelesaikan kewajiban tersebut.

Referensi [Keamanan data SDK](https://developers.google.com/admob/android/privacy/play-data-disclosure), [UMP Flutter](https://developers.google.com/admob/flutter/privacy), [perangkat uji](https://developers.google.com/admob/flutter/test-ads) dan [Families](https://support.google.com/googleplay/android-developer/answer/9893335).

## 3. Siapkan AAB saat akan merilis

Untuk AAB jalankan `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/build_play.ps1` dari root dengan Flutter di PATH. Skrip membaca upload.p12 dan password.dpapi di `%USERPROFILE%\.android\ludo-games-upload`. Perlindungan DPAPI terkait profil Windows. Cadangkan kunci dan sandi secara terpisah di penyimpanan terenkripsi sebelum mengganti profil. Jangan kirim kunci atau sandi lewat chat. APK internal tetap memakai tanda tangan debug.

Periksa build/app/outputs/bundle/release/app-release.aab, sertifikat, versi, paket, target API dan izin. Pastikan 4007 belum digunakan di Play Console. Untuk rilis baru berikutnya, naikkan versionCode. Aktifkan Play App Signing pada penyiapan rilis. Gunakan perangkat terpisah bila tanda tangan APK lama berbeda. Jangan menghapus instalasi yang masih menyimpan pertandingan penting.

Referensi [penandatanganan Android](https://developer.android.com/studio/publish/app-signing) dan [penyiapan rilis](https://support.google.com/googleplay/android-developer/answer/9859348).

## 4. Pengujian internal

1. Buka Uji dan rilis → Pengujian → Pengujian internal. Pada tab Penguji, buat daftar alamat akun Google yang dipakai di Play Store, pilih daftar, isi saluran masukan dan simpan. Jalur ini mendukung hingga 100 penguji.
2. Buka Rilis → Buat rilis baru, ikuti penyiapan signing, unggah AAB, isi nama rilis dan catatan perubahan bahasa Indonesia. Klik Berikutnya, selesaikan error dan periksa peringatan, lalu mulai peluncuran ke internal. Kirim perubahan untuk ditinjau bila diminta.
3. Setelah tersedia, salin tautan keikutsertaan dari tab Penguji. Penguji membuka tautan memakai akun yang terdaftar, memilih ikut serta, lalu menginstal dari Play Store.
4. Uji BGM saat membuka Pengaturan, gerak dan finis pion, simpan dan lanjutkan, jaringan terputus, privasi iklan, serta pastikan tidak ada iklan di papan. Catat versi, model HP, langkah, hasil dan bukti. Periksa laporan pra-peluncuran jika tersedia.

## 5. Pengujian tertutup

1. Selesaikan penyiapan aplikasi di Dasbor. Pilih Pengujian tertutup → Kelola jalur atau Buat jalur. Pilih negara penguji, tambahkan daftar email atau Google Group, saluran masukan, lalu simpan.
2. Promosikan rilis internal yang lulus atau pilih AAB yang sudah ada dari pustaka. Untuk kode yang berubah, unggah AAB baru dengan versionCode lebih tinggi. Tinjau, luncurkan ke jalur tertutup dan kirim untuk peninjauan lewat Ringkasan publikasi bila diminta.
3. Tunggu hingga rilis tersedia. Bagikan tautan khusus jalur tertutup. Penguji yang sama harus keluar dari internal lebih dulu, lalu ikut jalur tertutup. Pastikan akun Play Store cocok. Lihat [pengelolaan jalur dan penguji](https://support.google.com/googleplay/android-developer/answer/9845334).
4. Untuk akun personal yang dibuat setelah 13 November 2023, minimal 12 penguji harus tetap ikut tertutup selama 14 hari berturut-turut sebelum mengajukan akses produksi. Pantau Dasbor. Absen lokal 14 hari dan durasi internal tidak menggantikan keikutsertaan di Play. Rekrut beberapa cadangan sejak awal dan kumpulkan masukan penggunaan nyata.
5. Setelah syarat di Dasbor terpenuhi, pilih Ajukan akses produksi. Jelaskan rekrutmen, keterlibatan, masukan, perubahan dan kesiapan game. Persetujuan akses tidak otomatis menerbitkan game. Lihat [ketentuan akun personal](https://support.google.com/googleplay/android-developer/answer/14151465).
