# Anggaran kinerja awal

Ukur dengan flutter run --profile di HP fisik kelas rendah dan menengah. Catat model, versi Android, commit dan suhu awal. Buka Flutter DevTools bagian Performance dan Memory.

Ulangi lima kali pembukaan dingin. Ukur waktu sampai menu dapat disentuh termasuk splash. Target awal kurang dari tiga detik. Pada layar 60 Hz, pantau frame UI dan raster di atas 16,7 ms saat lemparan dan berjalan. Bandingkan memori setelah sepuluh siklus permainan dan kembali ke menu. Catat jumlah frame lambat dan selisih memori setelah GC. Target ini belum diukur.

Sasaran 60 FPS, RAM <200 MB (diutamakan <150 MB), startup dingin <3 detik (diutamakan <2). Perangkat RAM 2 GB dan Android 7 perlu diuji tersendiri.

```sh
flutter drive --profile --driver=integration_test/profile_driver.dart --target=integration_test/android_test.dart -d DEVICE_ID
adb shell dumpsys meminfo com.games.ludogames
adb shell am start -W -S -n com.games.ludogames/.MainActivity
```

Catat menuFromDartMs dari masuk main sampai tombol menu tersedia dalam tes. Ini mengecualikan inisialisasi proses native. TotalTime dari am start hanya sampai aktivitas tampil dan belum menjamin tombol aktif. FrameTiming memisahkan waktu UI dan raster. Gunakan sesi baru untuk mengukur sepuluh siklus. Bila ada simpanan, tes hanya membuka bantuan. PSS adalah cuplikan memori proses. Lihat OPTIMIZATION_REPORT.md.

Gunakan perangkat pengujian tanpa progres penting. Flutter drive dapat mencopot aplikasi setelah tes. Jangan menjalankan am start -S selama ada permainan aktif yang belum tersimpan.

## Respons sentuhan dan pemuatan

Press mulai mengecil saat pointer menyentuh kontrol. Aksi menunggu ketukan yang sah. Tes widget memeriksa perubahan skala pada pump pertama di dalam ListView dan pembatalan saat menggulir. Tes ini tidak mengukur latensi layar fisik.

Setelah frame pertama, menu dan mahkota masuk cache secara berurutan. Splash 1,85 detik tidak menunggu seluruh aset. Profil ulang pada perangkat diperlukan untuk menilai target 16,67 ms per frame dan waktu mulai dingin.
