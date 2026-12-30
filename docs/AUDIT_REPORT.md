# Audit stabilisasi Ludo Games

## 7.0.5 (4010)

AAB 55.646.774 byte. Bundletool, CRC dan tanda tangan lulus. Sertifikat sama dengan 4009. Alamat VPS serta preferensi kedua mode terdapat di tiga ABI. Analyzer bersih, 71 tes aplikasi, 5 tes Node, audio, 10.000 simulasi dan sinkronisasi lokal 2–4 klien lulus. Tanpa build APK, pengujian fisik atau perubahan VPS.

## Pemilihan jumlah pemain dan orientasi online

Tes awal menunjukkan kursi kedua tetap memakai rotasi kursi pertama. Setelah perbaikan, 71 tes aplikasi, 4 tes paket, 6 render, 300 simulasi dan pengecekan sinkronisasi lokal 2 sampai 4 klien lulus. Pengujian mencakup setiap kursi, giliran sendiri dan lawan, posisi markas, titik awal dadu, ID pion dan pembatalan penggantian simpanan. Setelah perbaikan kontras, 27 tes posisi dan tata letak serta 3 render diulang dan lulus. Analyzer aplikasi dan paket bersih. Pratinjau menggunakan data simulasi. ADB tanpa perangkat. Tidak membangun APK atau AAB.

## 7.0.4 (4009)

AAB 55.641.389 byte. Bundletool, CRC, tanda tangan dan alamat VPS pada tiga ABI lulus verifikasi. Sertifikat cocok dengan 4008. Analyzer bersih, 61 tes Flutter, 5 tes Node, audio, 10.000 simulasi dan sinkronisasi lokal 2–4 pemain lulus. VPS belum diperbarui. Tidak membangun APK.

## Bonus finis dan Toko

Tes awal mereproduksi giliran yang berpindah dan pion terakhir menunggu input. Setelah revisi, 61 tes Flutter, 6 render, 5 tes Node dan 10.000 simulasi lulus. Sinkronisasi server lokal dengan Dart lulus untuk 2, 3 dan 4 pemain. Belum dipasang pada VPS atau perangkat. Tidak membuat APK atau AAB.

## 7.0.3 (4008)

AAB 55.640.865 byte. Bundletool, CRC, jarsigner dan sertifikat upload 4007 cocok. Alamat VPS dan ID reward diperiksa pada tiga ABI. Analyzer bersih, 60 tes Flutter, 5 tes server, 10.000 simulasi, audio dan sinkronisasi lokal 2-4 klien lulus. Belum diuji lewat Play di dua HP atau dengan iklan produksi. APK tidak dibangun.

## Alamat bawaan VPS

Lobi tanpa input alamat. 19 tes tata letak dan online serta 3 render lulus. Skrip pemasangan diperiksa secara sintaksis. VPS, TLS, timer perpanjangan dan jaringan luar belum diuji.

## Main Online

60 tes aplikasi, 4 tes paket, 5 tes Node, 3 render dan 300 simulasi lulus. Analyzer aplikasi dan paket bersih. Pada 320 x 480 posisi tombol keluar semula melewati batas. Aksi tambahan kini mengikuti tombol keluar di tata letak ringkas. tools/online_check.dart mencocokkan 268, 485 dan 528 aksi melalui Socket.IO loopback dengan aturan Dart untuk 2, 3 dan 4 pemain. Batas frekuensi produksi dilonggarkan khusus proses simulasi. Pengujian lokal belum mencakup dua HP, VPS, latensi internet atau beban produksi. Tidak ada build Android.

## Misi dan Toko

58 tes aplikasi dan 4 tes paket lulus. Setelah pengetatan validasi saldo, tes dompet dan render toko pada 320, 360 dan 412 px lulus. Analyzer bersih. Saldo 2000 hanya untuk preview_shop.dart. Iklan produksi, perangkat fisik dan sinkronisasi lintas perangkat belum diuji. Tidak membangun APK atau AAB.

## 7.0.2 (4007)

Tes awal menemukan lawan tetap di posisi 1. Setelah revisi, 57 tes aplikasi, 4 tes paket, 3 render, analyzer, audio dan 10.000 simulasi lulus. Simulasi memeriksa bonus berdasarkan pion yang kembali ke rumah. AAB 53.654.926 byte lolos bundletool, CRC dan pemeriksaan sertifikat upload. Belum diuji di perangkat atau diunggah ke Play.

## 7.0.1 (4006)

Tes awal mendapati efek klik tanpa konfigurasi fokus khusus dan pion finis tidak dirender. Setelah perubahan, 55 tes aplikasi, 4 tes paket, 3 render dan 300 simulasi lulus. Analyzer bersih. Periksa audio pada HP fisik. ADB tanpa perangkat. Kandidat AAB 7.0.1 (4006) berukuran 53.619.456 byte. Bundletool 1.18.2, jarsigner, perbandingan sertifikat upload dan CRC ZIP lulus. Paket com.games.ludogames, minSdk 24, target 36, tiga ABI. Simulasi 10.000 pertandingan, pemeriksaan audio dan tes popup lulus. APK tidak dibangun. Ukuran per perangkat dan FPS belum diukur. Uji AdMob, perlindungan anak, UMP dan update dari jalur Play masih diperlukan. SDK Google Mobile Ads menambah akses jaringan dan dependensi WebView.

## Petak aman dan piala

Tes awal mendapati dua pion lawan kembali ke markas dan pilihan setelah mendarat belum tersedia. Perubahan mengizinkan tumpukan campuran di semua petak, termasuk saat memuat ulang. Bot memakai progres, bonus keluar markas dan finis. Simpanan versi 1 dan tanpa versi tetap terbaca. Versi lama yang masih melarang tumpukan campuran tidak dapat membaca semua simpanan baru.

Analyzer bersih, 52 tes aplikasi dan tiga render lulus. Simulasi 300 dan 10.000 pertandingan selesai. Pemeriksaan audio memverifikasi berkas baru. Animasi hasil konversi video mempunyai 120 frame RGBA dan pengulangan tanpa batas. Tampilan piala dan absensi ditinjau pada render Flutter. Pengujian fisik waktu frame dan suara belum tersedia karena ADB tidak mendeteksi perangkat. Teks hadiah tambahan belum terhubung ke sistem pemberian hadiah.

## Navigasi langsung dan APK universal 4004

Rekaman 720 × 1280 selama 105,58 detik menunjukkan pengaturan, bantuan dan bilah aksi saat bermain. Rata-rata 15,8 frame per detik pada rekaman tidak cukup untuk mengukur respons 10–20 ms. Tes sebelum perbaikan masih menemukan Musik setelah satu frame pembukaan Bantuan. Setelah perubahan, tes satu frame lulus untuk Bantuan, pengaturan dan kembali ke menu. Tes tambahan memeriksa Pemain 1 di bawah, pilihan langsung dan pion bertumpuk.

Analyzer aplikasi dan paket bersih. Lulus 49 tes aplikasi, 4 tes paket, 3 render, 300 simulasi dan pemeriksaan audio. LCOV aplikasi 1.183 dari 1.233 baris. APK universal internal lolos pemeriksaan tanda tangan, tiga ABI, identitas, arsip, aset dan batas ukuran. Piksel RGB ikon 1254 × 1254 sesuai master. ADB tanpa perangkat. Tampilan splash sistem, instalasi, TalkBack dan frame timing 60/120 Hz masih memerlukan pengujian fisik.

## Respons tombol dan pilihan pion

Sebelum perbaikan, skala tombol di ListView tetap 1,0 pada 16 ms setelah sentuhan. Tes sekarang memeriksa perubahan pada frame pertama dan memastikan guliran tidak memicu klik. Tes lain menunggu 35 detik saat empat pion di markas atau dua pion di jalur tersedia dan memeriksa hanya pion pilihan yang bergerak. Tes bot memeriksa posisi lama setelah 200 ms dan posisi baru pada 230 ms.

Sebanyak 47 tes aplikasi, 4 tes paket dan 3 render lulus. Cakupan baris aplikasi pada LCOV mencapai 1.201 dari 1.246 (96,4%). Galeri mencakup 25 tampilan, termasuk balon untuk empat posisi. Perangkat tidak terdeteksi oleh ADB. Ikon saat mulai, kelancaran di perangkat, waktu mulai dingin dan TalkBack masih perlu pemeriksaan fisik. APK sebelumnya belum mencakup iterasi ini.

## Giliran, absensi dan pembaruan Play

Tes mereproduksi giliran yang tidak otomatis melempar setelah 30 detik serta panel yang tetap terkunci setelah pembaruan ditarik. Pemeriksaan Play memakai respons simulasi dalam tes Flutter. Galeri membandingkan hasil render Flutter Test pada tiga ukuran, dengan 23 bingkai animasi per versi. Simulasi 300 dan 10.000 pertandingan serta pemeriksaan audio lulus.

ADB tanpa perangkat. Belum mengukur respons sentuh, waktu frame, RAM atau pemuatan di HP lama. Belum menguji distribusi Play. Tidak membuat APK pada iterasi ini. Ukuran rilis terdahulu tidak berlaku untuk perubahan ini.

## Riwayat dadu 65% dan galeri

Perbandingan 36 pasang PNG menunjukkan perubahan hanya pada tampilan lemparan di tiga ukuran. Galeri menyimpan 23 bingkai untuk masing-masing versi. Analyzer aplikasi dan paket bersih, 42 tes aplikasi, 3 tes paket serta 3 render lulus. Simulasi 300 dan 10.000 pertandingan, pemeriksaan audio, ukuran dan metadata ketiga APK release lulus. ADB tanpa perangkat. Render berasal dari Flutter Test.

## Penyesuaian visual dengan referensi

Panel pengaturan memakai judul biru, sakelar ON/OFF, tombol kapsul dan teks berkontur. Render pertama pada 320 × 480 mendeteksi tepi tombol keluar pada 460,2 dp, melewati batas tes 458 dp. Setelah merapatkan pengaturan, ketiga skenario render lulus. Analyzer aplikasi dan paket bersih, 42 tes aplikasi serta 3 tes paket lulus. Simulasi 300 dan 10.000 pertandingan dan audit audio lulus. Tidak ada perangkat ADB saat pemeriksaan.

## Pemulihan ilustrasi asli

Dua tes awal gagal karena splash masih menggunakan LinearProgressIndicator. Sesudah perubahan, keduanya lulus untuk animasi aktif dan pengurangan gerak sistem. Aplikasi memutar potongan lingkaran titik dari splash.webp dan menampilkan ilustrasi menu.webp tanpa tombol statis. File asli tetap utuh. Pemeriksaan visual memakai Flutter Test pada 320 × 480, 360 × 640 dan 412 × 915. ADB tidak mendeteksi perangkat pada pengujian ini.

Flutter analyze bersih. Sebanyak 42 tes aplikasi, 3 tes paket dan 3 skenario render lulus. Cakupan aplikasi 927/952 baris (97,37%) dan domain 99/99. Simulasi 300 dan 10.000 pertandingan serta pemeriksaan audio lulus.

## Integrasi Kepulauan Langit

Flutter 3.35.7 dan Dart 3.9.2 dipakai untuk integrasi paket lokal. Resolusi terkunci berhasil di aplikasi, paket dan example. Analisis bersih pada paket dan aplikasi. Seluruh 40 tes aplikasi serta 3 tes paket lulus. LCOV aplikasi mencatat 860/885 baris (97,18%) dan domain 99/99. Pengujian paket dilaporkan terpisah. Simulasi 300 dan 10.000 pertandingan selesai dengan maksimum 620 dan 717 lemparan. Pemeriksaan FFmpeg mencakup berkas proyek dan kedua WAV paket.

Hasil render awal menunjukkan simbol bintang dan centang berupa kotak. Penggantian dengan jalur vektor dan ikon Flutter diperiksa ulang. Latar memenuhi tepi pada 320 × 480, 360 × 640 serta 412 × 915. Uji interaksi mencakup sembilan ukuran dengan inset dan skala teks 160%. Pemeriksaan launcher mencakup lima kepadatan, dua mask simulasi serta bootstrap pada direktori kosong. Tes gerak memeriksa satu benturan, interupsi, duplikasi callback, pendaratan cadangan, pilihan pion bertumpuk dan preferensi animasi sistem.

Pada pengaturan dalam permainan 320 × 480, batas bawah tombol Simpan & keluar semula mencapai 506,8 dp. Susunan ringkas Ulangi dan Bantuan memperbaikinya. Tes test/preview_ui.dart memeriksa batas tombol dan sentuhan tanpa menggulir pada skala normal. Tersedia 37 render lokal termasuk splash, pilihan mode, pengaturan, bantuan, jeda, dadu, konfirmasi, kemenangan dan mask ikon di build/preview. Untuk teks besar, isi panjang tetap dapat digulir.

Ketiga APK release internal lulus tools/check_apk_size.dart, tools/inspect_apk.py dan apksigner verify. Checksum dicatat di build/app/outputs/flutter-apk/SHA256SUMS. Lihat APK_SIZE_REPORT.md untuk ukuran per ABI.

Samsung SM-G935F sempat terdeteksi dengan sekitar 670 MiB tersedia, lalu terputus sebelum APK baru siap. Tidak ada emulator Android di host. Skenario integration_test/android_test.dart, tangkapan layar HP, suara melalui speaker, pemulihan fullscreen setelah resume, TalkBack dan profil kinerja antarmuka baru belum terverifikasi pada perangkat. Pengujian GitHub Actions belum dijalankan. Hasil sesi perangkat di bawah adalah riwayat versi sebelumnya.

## Riwayat stabilisasi sebelum integrasi UI

### Ruang lingkup

Awal 49d85da di main bersih. README satu baris, host Android dan lockfile belum tersedia. SDK aktif 3.24.5 membawa Dart 3.5.4 sehingga resolusi gagal. Pengujian acuan kemudian memakai kode asli di direktori terisolasi dengan Flutter 3.35.7, Dart 3.9.2 dan versi paket sama dengan revisi ini. Sepuluh tes asli lulus dengan 263/333 baris (78,98%), termasuk 43/43 domain. Alat awal 300 pertandingan mencapai maksimum 690 lemparan. Itu hasil simulasi, bukan pengukuran kecepatan.

## Temuan dan penanganan

| Tingkat | Temuan dan sebab | Perubahan dan pemeriksaan |
|---|---|---|
| Critical | Tidak ditemukan kerusakan kritis yang masih dapat direproduksi dalam tes lokal | Tetap uji penghentian paksa dan migrasi pada perangkat |
| High | Host tidak ada dan bootstrap memakai identitas lama | Generator dan pemeriksa Kotlin, Gradle serta label permanen. Uji metadata APK |
| High | SDK lama gagal pub get | SDK terpisah sesuai CI, lockfile dan batas Flutter. JDK lokal 21, CI 17 |
| High | Penundaan asinkron tetap memajukan pion saat paused | Reproduksi pending 6 berubah menjadi 0, lalu pengendali menunggu resume |
| High | Hasil hilang jika animasi dadu terputus | Reproduksi hasil 6 dibaca 0, lalu simpan satu hasil sebelum animasi |
| High | Snapshot menunjuk list aktif, versi null dan tumpukan ilegal lolos | Salin posisi, validasi tipe, posisi silang, turn, pending dan pemenang. Pertahankan v1 dan data tanpa versi |
| High | Getter bertipe melempar saat preferensi salah | Pembacaan aman, uji nilai bool pada players dan angka nonhingga pada volume |
| Medium | Tulis tidak terurut dan kegagalan plugin diabaikan | GameStore mengantrekan perubahan, menampilkan kegagalan dan melanjutkan antrean. SharedPreferences belum menjamin penulisan atomik saat proses mati |
| Medium | Callback efek dapat berjalan lagi setelah mute | Antrean per kanal, pembatalan efek lama, disposal setelah operasi aktif. Tes audio dengan player pengganti |
| Medium | Kotlin tidak dapat merelatifkan cache lintas drive | kotlin.incremental=false di host. Dampak waktu build ulang belum dibandingkan |
| Medium | Main menampung UI, bot, plugin, lifecycle dan animasi | Pisah modul tanpa paket arsitektur tambahan. UI masih memakai beberapa ekstensi privat |
| Medium | Tombol 60 unit desain sebelumnya hanya 24 dp di kanvas 360 × 640 | Pintasan 158 unit, dialog responsif dan target diuji. Sentuhan langsung pada pion masih kecil |
| Medium | Warna dan tulisan tetap menyulitkan akses | Simbol, label Semantics, status giliran, gerak minimal dan teks dialog sistem. Uji TalkBack dan kontras manual masih perlu |
| Medium | Ukuran kandidat, versi dependensi dan laporan tes belum dipagari | CI split ABI, validasi isi dan ukuran, checksum, laporan JSON dan LCOV. Run GitHub belum diverifikasi |
| Low | Penilaian bot mengabaikan ancaman langsung | Heuristik risiko terbatas pada posisi terlihat, tanpa RNG tambahan. Keseimbangan terhadap manusia perlu playtest |
| Low | Dokumentasi berbeda dari konfigurasi build | Panduan build, desain, pengujian, keamanan dan distribusi diperbarui |
| Improvement | Gambar memuat teks, lokalisasi belum terpisah | Pertahankan WebP asli. Ekstrak label ke sumber lokalisasi saat menambah bahasa |
| Improvement | Belum ada bukti lintas kelas perangkat untuk CPU, GPU, baterai dan GC | Gunakan PERFORMANCE.md, profil ulang dan ukur sesi panjang sebelum mengubah resolusi atau cache |

## Privasi dan distribusi

Permainan offline tanpa akun, iklan, analitik atau backend. Online hanya dialog informasi. Tidak ada penambahan dependensi runtime langsung. flutter pub outdated melaporkan audioplayers 6.7.1 dan shared_preferences 2.5.5 sebagai versi teratas yang dapat diselesaikan untuk SDK ini. Versi lebih baru ada di luar resolusi. Dependabot mencakup pub, Gradle dan Actions. Pemeriksaan ini belum mencakup audit kerentanan independen atau tinjauan lisensi penuh.

Host memakai API minimum 24 sesuai plugin shared_preferences_android. Kompatibilitas Android 7 secara nyata, perangkat RAM 2 GB, tablet fisik dan pembaruan dari instalasi bertanda tangan produksi perlu pengujian. ID baru memisahkan data Android, tanpa migrasi antar-aplikasi. Kunci internal dan ikon template belum layak untuk toko.

## Bukti terkait

Lihat APK_SIZE_REPORT.md untuk ukuran dan OPTIMIZATION_REPORT.md untuk pengukuran. QUALITY_CHECKLIST.md berisi pemeriksaan yang perlu diulang pada setiap kandidat.

## Hasil otomatis akhir

- Flutter 3.35.7, Dart 3.9.2, platform 36, build-tools 35.0.1, NDK 27.0.12077973, CMake 3.22.1, AGP 8.13.0, Gradle 8.14.3, Kotlin 2.2.20 dan JDK 21.0.11. flutter doctor mengenali Flutter serta toolchain Android. Chrome tidak tersedia, Visual Studio kurang komponen C++ dan Android Studio tidak terpasang.
- Resolusi pub termasuk --enforce-lockfile, format dan flutter analyze lulus. Semua 36 tes unit dan widget lulus. LCOV melaporkan 813/844 baris (96,33%), domain 99/99 (100%) dan audio 61/67 (91,04%). Cakupan hanya menghitung berkas pada LCOV. Integrasi dan kode native tidak termasuk.
- Seed 0–299 selesai dengan maksimum 620 lemparan. Seed 0–9999 selesai dengan maksimum 717. Pemeriksa menguji giliran, rentang, pending, konsistensi pemenang, pemuatan ulang berkala dan batas 5.000 lemparan. Set seed beririsan.
- Validasi FFmpeg meluluskan 2 BGM dan 14 SFX. Git tidak melaporkan perubahan pada gambar dan audio lama. YAML Actions dan JSON VS Code dapat diparse. Pemeriksaan nama berkas sensitif, pola kunci dan ID usang tidak menemukan kecocokan aktif.
- Tes integrasi awal terhenti di bantuan dan dihentikan setelah 90 detik. Risiko High ditemukan pada penjadwalan frame berulang dari FramePositionUpdater. Pemutar musik dan empat kanal efek kini menonaktifkan pelaporan posisi yang tidak terpakai. Tes konfigurasi gagal pada kelima pemutar sebelum koreksi lalu lulus.

Setelah pembaruan audio dan pembatasan waktu tunggu tes, flutter test integration_test/android_test.dart lulus pada Samsung SM-G935F Android 8.0 (API 26). Durasi suite 48 detik, meliputi Pengaturan, Bantuan, Mabar, dadu dan 10 siklus kembali-lanjut. Build release awal gagal di compileReleaseJavaWithJavac saat tes Flutter lain berjalan dan GeneratedPluginRegistrant menyebut plugin khusus tes. Verifikasi berikutnya dijalankan berurutan.

Build debug ulang lulus setelah perubahan konfigurasi Kotlin. Build release per ABI lulus saat registrant khusus release dibuat ulang. Flutter --analyze-size ARM64, pemeriksaan tanda tangan, metadata dan batas ukuran ketiga ABI lulus. Run profil kedua juga menyelesaikan 10 siklus. Anggaran raster belum tercapai. Rincian dan batas metode tersedia dalam dua laporan pendamping.

## Pemeriksaan terakhir pada perangkat

Setelah perubahan batas penggambaran dialog, flutter drive --profile menyelesaikan skenario yang sama dengan 10 siklus. Pengulangan flutter test integration_test/android_test.dart pada debug kemudian gagal. Log menunjukkan sentuhan lain, sebuah lapisan dialog menangkap ketukan Pengaturan dan tombol Bantuan tidak ditemukan. Penyebab munculnya dialog belum terkonfirmasi. Tes tidak dinonaktifkan. Instalasi ulang APK tes ARM64 dengan adb install -r ditolak Android (INSTALL_FAILED_INSUFFICIENT_STORAGE, ruang dilaporkan 671 MiB). Tidak dilakukan pembersihan data HP. Jalankan ulang di perangkat khusus yang memiliki ruang cukup tanpa input luar.

APK release ARM64 internal tetap terpasang. Pemeriksaan langsung via ADB pada aplikasi ini berhasil membuka Pengaturan, Bantuan, Mengerti, menutup pengaturan dan kembali ke menu. Bagian bawah Pengaturan perlu digulir di HP ini. Lima peluncuran ulang berhasil. Durasi tercantum pada OPTIMIZATION_REPORT.md. Hasil ini tidak menggantikan pengulangan suite debug yang gagal.
