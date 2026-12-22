# Ukuran APK Ludo Games

## Universal 0.2.0+4004

APK internal berukuran 24.438.603 byte, turun 47,4% dari 46.474.123 byte pada 4003. APK memuat arm64-v8a, armeabi-v7a dan x86_64. Pustaka native dikompresi untuk distribusi APK dan diekstrak saat pemasangan. Penghematan ini berlaku untuk berkas unduhan. Ukuran terpasang belum diukur.

SHA-256 `ae2c1e72b7a2fe253fbce8776534d56ddb74ad1a452ba7d45b690be5af917150`.

## Kepulauan Langit • Release per ABI

Flutter 3.35.7, versi 0.2.0+2. Hasil ada di build/app/outputs/flutter-apk/ beserta SHA256SUMS. Kunci debug digunakan untuk pengujian internal.

| APK | Byte | MB | MiB | Hasil |
|---|---:|---:|---:|---|
| app-arm64-v8a-release.apk | 17.817.113 | 17,817 | 16,992 | Lulus |
| app-armeabi-v7a-release.apk | 15.051.001 | 15,051 | 14,354 | Lulus |
| app-x86_64-release.apk | 18.972.981 | 18,973 | 18,094 | Lulus |

APK terbesar berjarak 31.027.019 byte dari batas eksklusif 50.000.000 byte. Ketiganya lulus verifikasi tanda tangan, ID com.games.ludogames, label, aktivitas, API minimum 24, ABI dan izin. Perbandingan byte aset dengan sumber lulus. Pada setiap arsip, gambar WebP memakai 558.140 byte, audio 1.111.267 byte dan font 62.710 byte terkompresi. Berkas splash.webp dan menu.webp disertakan. game.webp serta master ikon tetap di luar APK. Berkas sumber tetap ada di repository.

Analisis ARM64 berikut berasal dari build sebelum penyesuaian bingkai dan tipografi. APK analisis tunggal sebesar 18.075.293 byte. Flutter melaporkan sekitar 82 KB simbol aplikasi dan 42 KB simbol paket azurium_ui. Untuk instalasi gunakan salah satu APK split di atas.

## Riwayat sebelum integrasi Kepulauan Langit

### Release per ABI

Build lokal Flutter 3.35.7 versi 0.2.0+2. Folder keluaran `build/app/outputs/flutter-apk/`. MB memakai 1.000.000 byte, MiB memakai 1.048.576 byte. Setiap berkas wajib lebih kecil dari 50.000.000 byte.

| APK | Byte | MB | MiB | Gate |
|---|---:|---:|---:|---|
| app-arm64-v8a-release.apk | 17.736.406 | 17,736 | 16,915 | Lulus |
| app-armeabi-v7a-release.apk | 14.986.678 | 14,987 | 14,292 | Lulus |
| app-x86_64-release.apk | 18.892.274 | 18,892 | 18,017 | Lulus |

Ketiganya di bawah sasaran 20–30 MB. APK terbesar masih berjarak 31.107.726 byte dari batas. Pemeriksaan apksigner verify lulus untuk tiga APK internal. SHA256SUMS berada di folder keluaran lokal dan juga dibuat pada CI. Kunci debug runner bisa berbeda sehingga checksum antarbuild bisa berbeda.

### Kontribusi ukuran arsip

Hasil tools/inspect_apk.py untuk entri ZIP dalam byte. Kolom terakhir mencakup entri lain, padding, direktori arsip dan tanda tangan.

| ABI | libflutter.so | libapp.so | Native lain | DEX | Audio | WebP | Font | Resource Android | Lainnya |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| arm64-v8a | 11037032 | 3998640 | 139056 | 469116 | 1252737 | 334442 | 835 | 302896 | 201652 |
| armeabi-v7a | 7926848 | 4407900 | 86848 | 469116 | 1252737 | 334442 | 835 | 302896 | 205056 |
| x86_64 | 12143760 | 4064176 | 126664 | 469116 | 1252737 | 334442 | 835 | 302896 | 197648 |

Engine dan AOT mendominasi setiap ABI. R8 dan penyusutan resource aktif. Flutter melaporkan MaterialIcons-Regular.otf dari 1.645.184 menjadi 1.348 byte sebelum kompresi arsip. Animasi menggunakan kode. Tidak ada video, MP3 pratinjau atau folder referensi di dalam paket. Setiap aset sumber dibandingkan byte demi byte. Tidak ada kompresi ulang gambar maupun audio lama.

## Pengukuran ulang

```sh
flutter build apk --release --split-per-abi
dart tools/check_apk_size.dart
python tools/inspect_apk.py
flutter build apk --release --analyze-size --target-platform=android-arm64
```

Analisis ARM64 menghasilkan app-release.apk terpisah sebesar 17.994.494 byte. Laporan Flutter memperkirakan 4 MB simbol AOT terurai, termasuk sekitar 2 MB Flutter, 78 KB aplikasi, 37 KB jni, 18 KB audioplayers dan 12 KB shared_preferences_android. Angka simbol tidak dijumlahkan lagi ke ukuran ZIP. APK analisis juga berisi pustaka native tambahan dari plugin. Gunakan APK split untuk instalasi sesuai ABI dan evaluasi anggaran.

Pemeriksa ukuran menolak file kosong, hilang, tepat 50.000.000 byte atau lebih. Pemeriksa metadata memvalidasi ID com.games.ludogames, label Ludo Games, MainActivity, minimum API 24, ABI tunggal dan ketiadaan izin INTERNET. Debug tidak dipakai sebagai acuan.

### Perbandingan terkendali

Repository awal tidak memiliki APK atau host. Untuk acuan, kode dan aset commit 49d85da dibangun ulang di direktori terpisah dengan host Android yang sama, versi dependensi identik dan konfigurasi split release yang sama. Ini mengukur perubahan aplikasi dalam kondisi tersebut. Tidak ada artefak publik lama yang dijadikan acuan.

| ABI | Acuan (byte) | Revisi (byte) | Selisih (byte) |
|---|---:|---:|---:|
| arm64-v8a | 16.882.336 | 17.736.406 | +854.070 |
| armeabi-v7a | 14.099.840 | 14.986.678 | +886.838 |
| x86_64 | 18.038.204 | 18.892.274 | +854.070 |

Pada ARM64 libapp.so bertambah dari 3.277.744 ke 3.998.640 byte. Tiga isyarat WAV tambahan berjumlah 132.604 byte. Perubahan manifest aset dan tata letak ZIP ikut memengaruhi total. Build acuan dengan --no-pub semula gagal akibat registrant tes yang tertinggal. Build standar tanpa opsi itu lulus.
