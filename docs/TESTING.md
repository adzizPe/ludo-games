# Pemeriksaan sebelum merge

| Perintah | Cakupan |
|---|---|
| flutter analyze | Pemeriksaan statis |
| flutter test --coverage | Unit, geometri, widget, simpanan dan 90 simulasi |
| dart tools/stress.dart 300 | Simulasi singkat CI |
| dart tools/stress.dart 10000 | Uji panjang lokal atau input stress pada Actions |
| flutter test integration_test/android_test.dart -d DEVICE_ID | Menu dan bantuan pada Android dengan plugin aktual |
| python tools/check_audio.py | Dekode, format, level dan keunikan aset audio |

Gunakan flutter devices untuk mendapatkan DEVICE_ID. Tes integrasi memerlukan perangkat dan tidak berjalan pada job Linux biasa. Coverage di coverage/lcov.info. Simulasi hanya menguji domain. Seed yang gagal bisa direproduksi dengan menjalankan sampai seed + 1.

## Skenario perangkat

- Mulai Mabar 2, 3 dan 4 pemain. Ketuk dadu dua kali cepat. Pastikan hanya satu hasil yang diproses.
- Keluarkan pion lalu uji tumpukan, bintang, pintasan, angka pas dan dialog menang. Pastikan Lanjutkan hilang setelah kemenangan.
- Tutup saat memilih pion. Buka dan lanjutkan. Periksa giliran dan angka sama. Uji kembali ketika bot aktif.
- Matikan musik saja, lalu efek saja. Uji Home, kunci layar, buka kembali dan dengarkan minimal tiga loop.
- Uji HP kecil, tablet, TalkBack serta font besar. Catat target sulit ditekan dengan tangkapan layar.

Catat commit, perangkat, Android, hasil dan langkah reproduksi. Jangan menandai pengujian perangkat lulus berdasarkan simulasi.

Tes layout mencakup 9 ukuran dan skala 160%. Tes audio menguji antrean dan mute dengan player pengganti. Tes ukuran menolak file hilang, kosong dan tepat pada batas. Gunakan flutter test --coverage --file-reporter json:build/tests.json untuk laporan mesin. Sasaran baris domain ≥90% dan keseluruhan ≥80%. Cek juga perilaku nyata di HP.

Tes Android memeriksa bantuan dan, hanya bila belum ada pertandingan, mencoba Mabar, dadu dan sepuluh siklus keluar-lanjut. Gunakan perangkat uji tanpa data penting. Flutter 3.35.7 dapat mencopot aplikasi setelah flutter test integration_test atau flutter drive sehingga progres aplikasi ber-ID sama dapat hilang. Jangan jalankan tes ini pada instalasi dengan data pemain. Untuk profil pakai perintah dalam PERFORMANCE.md. Hasil simulasi tidak mewakili laju frame.

Jangan menyentuh layar, menekan tombol sistem, atau memindahkan aplikasi ke latar belakang ketika skenario integrasi sedang berjalan. Pertahankan layar aktif. Bedakan interaksi manual di APK game dari simulasi pada APK tes.

Jalankan flutter test test/preview_ui.dart untuk merender aset, mask ikon dan layar di build/preview. Hasil berasal dari Flutter Test. Untuk pemeriksaan Android gunakan tangkapan layar perangkat secara terpisah. Jalankan flutter analyze dan flutter test di packages/azurium_ui setelah flutter pub get di paket dan example.
