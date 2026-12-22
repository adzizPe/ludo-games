# Anggaran kinerja awal

Timer splash 600 ms. Tes widget memeriksa tombol Mulai pada 650 ms waktu simulasi. Pembacaan preferensi berjalan bersamaan dengan permintaan orientasi. Piala dan konfeti dimuat setelah frame pertama papan. Waktu simulasi tidak mengukur waktu mulai atau FPS perangkat.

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

Setelah frame pertama, menu dan mahkota masuk cache secara berurutan. Splash 900 ms tidak menunggu seluruh aset. Profil ulang pada perangkat diperlukan untuk menilai target 16,67 ms per frame dan waktu mulai dingin.

## Navigasi langsung

Tampilan menu dan papan digunakan kembali selama perubahan panel. Tanpa transisi silang, panel lama dilepas saat panel baru ditampilkan. Saat jendela aktif, Android menerima preferensi refresh rate hingga 120 Hz jika tersedia pada resolusi yang sama. Sistem tetap menentukan mode layar.

Profil integration_test/android_test.dart mencatat jumlah frame UI dan raster di atas 16.667 dan 8.333 mikrodetik. Untuk menilai target respons 10–20 ms, ukur juga jarak antara sentuhan dan perubahan visual pada HP. Waktu build widget saja tidak mengukur latensi ini.

## Gerakan pion dan angka enam

Satu petak tetap memakai 230 ms, termasuk 210 ms gerakan visual. Transform.translate menggeser pion tanpa animasi tata letak seluruh papan. Langkah antara memicu pembaruan lapisan pion saja. Saat ada pilihan sah, giliran manusia terbuka segera setelah dadu mendarat tanpa timer 120 ms. Efek enam memakai 18 partikel dan satu gerakan singkat pada pion. Uji waktu frame secara terpisah dari durasi langkah. Target maksimum 20 ms per frame saat melangkah belum diukur di HP.
