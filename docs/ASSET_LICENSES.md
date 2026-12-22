# Catatan asal aset

| Berkas | Asal |
|---|---|
| splash.webp, menu.webp, game.webp | Gambar yang diberikan pemilik, nama berkas asli berakhir 09.53.56, 09.54.17, 09.55.47 |
| referensi/*.webp | Dua gambar pengaturan pemilik, 09.54.38 dan 09.56.14 |
| HeroArt dan konfeti angka enam | Digambar dengan kode Flutter proyek |
| packages/azurium_ui/assets/art/{lagoon,crown}.webp dan launcher | Ilustrasi, logo dan ikon dari paket Kepulauan Langit yang diberikan pemilik |
| Nunito_700Bold.ttf | The Nunito Project Authors, SIL Open Font License 1.1, lihat packages/azurium_ui/assets/fonts/OFL.txt |
| assets/audio/sfx/click.wav | Disediakan pemilik proyek untuk interaksi aplikasi. Konfirmasi hak distribusi sebelum publikasi. |
| click.wav dan roll.wav di paket UI | Sintesis proyek, byte identik dengan tap.wav dan dice0.wav saat integrasi |
| IslandBoard dan DiceFlight | Kode Flutter dalam paket pemilik |
| Piala.png, efekconfetti.mp4, bgm.mp3 dan confetti-pop-sound.mp3 | Berkas dari pemilik. Periksa hak distribusi sebelum publikasi. |
| confetti-loop.webp dan docs/preview.mp3 | Turunan video dan pratinjau campuran audio proyek serta berkas dari pemilik |

Splash dan bagian atas menu memakai WebP asli langsung dari pemilik. Flutter memutar bagian lingkaran titik milik splash.webp. Tampilan memotong gambar saat dirender dan mempertahankan berkas sumber utuh. game.webp tetap menjadi referensi papan.

Tanggal gambar mengikuti nama berkas. Sebelum distribusi, pastikan hak penggunaan gambar, logo dan nama studio. Belum ada lisensi open source yang dipilih untuk repository. Tinjau lisensi paket yang tercatat dalam pubspec.lock sebelum distribusi.

open.wav, close.wav dan defeat.wav disintesis khusus untuk proyek oleh tools/panel_sounds.py menggunakan gelombang sinus dengan peluruhan. Tidak memuat sampel eksternal. Konfeti angka enam, lambang tim dan variasi topi digambar oleh kode proyek.
