# Anggaran kinerja awal

Ukur dengan flutter run --profile di HP fisik kelas rendah dan menengah. Catat model, versi Android, commit dan suhu awal. Buka Flutter DevTools bagian Performance dan Memory.

Ulangi lima kali pembukaan dingin. Ukur waktu sampai menu dapat disentuh termasuk splash. Target awal kurang dari tiga detik. Pada layar 60 Hz, pantau frame UI dan raster di atas 16,7 ms saat lemparan dan berjalan. Bandingkan memori setelah sepuluh siklus permainan dan kembali ke menu. Catat jumlah frame lambat dan selisih memori setelah GC. Target ini belum diukur.
