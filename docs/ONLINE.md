# Main Online Ludo Games

Untuk revisi bonus finis dan pion terakhir, perbarui server/game.js pada VPS bersamaan dengan distribusi klien baru. Cadangkan game.js lama di luar direktori layanan. Instalasi saat ini memakai /opt/ludo-games/app dan unit ludo-games.service. Restart memutus room aktif. Klien lama tidak mendukung semua perubahan aturan.

Endpoint bawaan https://129.226.88.24. Pemain cukup memilih mode. Lihat [panduan pemasangan VPS](../server/deploy/PANDUAN.md).

## Pengujian lokal

Gunakan Node.js 22 dan Flutter proyek. Dari root jalankan perintah berikut.

```powershell
npm.cmd --prefix server ci
npm.cmd --prefix server test
dart tools/online_check.dart
npm.cmd --prefix server start
```

Pemeriksaan Dart menyalakan server sementara pada port acak di loopback. Klien membandingkan semua langkah dengan aturan lokal sampai ada pemenang untuk 2, 3 dan 4 pemain. Server sementara melonggarkan batas frekuensi pesan untuk simulasi tanpa animasi. Server biasa memakai 60 pesan per koneksi per 10 detik.

Saat pengujian Android debug sudah diizinkan, sambungkan tiap HP via USB. Jalankan `adb -s SERIAL reverse tcp:3030 tcp:3030` untuk setiap perangkat dengan serial masing-masing. Untuk uji lokal gunakan opsi kompilasi Flutter `--dart-define=LUDO_SERVER=http://127.0.0.1:3030` saat menjalankan debug. Hanya build debug yang mengizinkan alamat HTTP loopback. Koneksi server selama pengujian otomatis ditutup saat tes selesai.

## Sudut pandang setiap HP

Flutter memutar papan berdasarkan tim kursi lokal sehingga setiap pemain melihat markas dan dadu sendiri di kanan bawah. Nomor kursi, warna, ID pion dan arah permainan tetap sama di server. Perubahan giliran tidak memutar papan. Pada duel, kursi kedua memakai tim emas yang berseberangan dengan biru.

## Jalur bermain

- Pilih 2P, 3P atau 4P. Main cepat memasangkan pemain dengan kapasitas sama. Buat room menghasilkan kode enam digit untuk teman. Gabung room mengikuti kapasitas pembuat.
- Lobi kedaluwarsa setelah 5 menit. Saat penuh, semua pemain menerima nomor kursi dan status papan. Server memilih dadu dan memeriksa kursi, revisi dan pilihan pion. Klien hanya menampilkan animasi setelah hasil server diterima.
- Setiap lemparan dan pemilihan pion punya waktu 30 detik. Saat habis, server melempar atau memilih pion legal pertama. Waktu tetap berjalan ketika koneksi putus. Server memberi kesempatan 60 detik untuk kembali dengan tiket sesi yang masih berada di RAM aplikasi. Setelah itu pertandingan ditutup. Keluar langsung menutup pertandingan. Belum ada pengganti bot.
- Server tidak menyimpan akun, IP ke berkas, saldo atau riwayat. Transport memproses alamat jaringan, kode room, tiket, waktu dan aksi. Hentinya proses server menghapus room. Menutup proses aplikasi menghilangkan tiket. Koin dan desain tetap lokal.

