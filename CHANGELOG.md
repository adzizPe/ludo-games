# Riwayat

## 7.0.5 (4010)

- Pilih jumlah pemain saat membuka Vs Komputer atau Mabar. Setiap mode menyimpan pilihan terakhir yang dikonfirmasi.
- Saat main online, markas, kartu dan dadu sendiri berada di kanan bawah pada setiap HP.

## 7.0.4 (4009)

- Bonus lemparan saat finis dan gerakan otomatis pion terakhir di papan, untuk permainan lokal dan server.
- Toko memakai aksi Beli, Pakai dan Lepas pada tiap item. Misi tetap di Pengaturan.

## 7.0.3 (4008)

- Lobi terhubung ke alamat bawaan tanpa kolom server. Paket VPS disediakan terpisah.

- Main Online memakai Socket.IO untuk 2 sampai 4 pemain, kode privat, antrean cepat, ping, batas waktu dan sambung ulang.

- Misi harian, iklan berhadiah sukarela, saldo lokal dan Toko dengan lima dadu serta lima latar permainan.

## 7.0.2 (4007)

- Tendangan, bonus giliran, petak aman, finis otomatis, strategi bot dan panduan bermain baru.

## 7.0.1 (4006) • Belum dirilis

- Timer splash 600 ms, pemuatan efek kemenangan setelah papan tampil, dan skrip AAB dengan kunci upload khusus Play.

- Efek suara tidak mengambil fokus musik Android. Pion yang finis tetap terlihat.
- Banner menu dan interstisial pada jeda navigasi memakai AdMob dengan UMP. Lihat docs/PLAY_CONSOLE.md.

## Petak aman dan kemenangan • Belum dirilis

- Pion berbagai tim dapat berbagi petak dan melanjutkan permainan dari simpanan.
- Pemilihan pion langsung aktif setelah dadu mendarat. Animasi langkah memakai transformasi dan hanya memperbarui lapisan pion di langkah antara.
- Musik baru terus berputar dengan volume otomatis. Piala dan konfeti transparan muncul pada kemenangan dengan satu bunyi pop.
- Tombol Mengerti pada absensi tanpa ikon dan teks hadiah hari ke-14 diperbarui.

## Navigasi langsung dan papan • Belum dirilis

- Panel Bantuan dan menu langsung berganti. Splash menggunakan 900 ms. Android menerima preferensi hingga 120 Hz.
- Pemain utama di kanan bawah. Ketuk pion langsung, termasuk saat bertumpuk. Bilah aksi dan status di bawah papan serta centang Mengerti dihapus.
- Ikon adaptif memakai sumber asli, ikon pembuka lebih kecil, dan APK memakai kompresi pustaka native.

## Respons sentuhan dan giliran • Belum dirilis

- Latar awal Android biru tua, ikon adaptif dan putaran titik splash selama 1,85 detik.
- Balon hitung mundur menggantikan tombol lempar di bawah. Ketuk dadu pada kartu aktif.
- Pion yang tersedia bergerak singkat untuk mengundang pilihan. Langkah dan putaran dadu lebih lambat.
- Respons visual langsung saat disentuh dan pemuatan bertahap gambar menu.

## Giliran pemain dan absensi • Belum dirilis

- Dadu kecil dari kartu pemain ke tengah papan, hitung mundur 30 detik, penanda pion dan konfeti saat mendapat enam.
- Jeda melalui Kembali Android, pilihan biru tanpa centang, garis nama studio dan suara klik baru.
- Absensi lokal dua minggu, lencana hari ke-14 dan panel wajib update melalui Google Play.

## Kepulauan Langit • Belum dirilis

- Perkecil sisi dadu 3D sebesar 35% selama lemparan. Galeri lokal membandingkan kedua versi pada bingkai yang sama.

- Sesuaikan tombol, kontur huruf, panel pengaturan, sakelar dan bingkai papan dengan gambar asli Azurium.

- Splash dan menu kembali memakai ilustrasi asli. Lingkaran titik biru dari gambar splash berputar selama pemuatan tanpa bar horizontal.
- Latar layar penuh, logo, ikon Android, Nunito Bold, panel enamel dan tombol berpegas.
- Papan persegi, kartu pemain, pintasan, jeda dan kubus 3D dengan satu hasil tersimpan per lemparan.
- Musik dan efek dapat dibisukan terpisah. Semua klik memakai click.wav. Pengurangan gerak mengikuti sistem. Opsi getaran dan gerak di menu dihapus.
## Belum dirilis
- Identitas Android permanen com.games.ludogames, launcher Ludo Games, host Kotlin dan lockfile.
- Simpan hasil sebelum animasi selesai, bekukan giliran di latar belakang, tolak snapshot tidak konsisten dan pulihkan preferensi invalid dengan nilai bawaan.
- Bot menilai ancaman dan petak aman. Aturan permainan tetap.
- Dialog adaptif, pintasan P1–P4, simbol tim, umpan balik gerak dan suara, volume terpisah.
- CI memeriksa APK per ABI, checksum, metadata dan batas ukuran. Lihat docs/AUDIT_REPORT.md untuk hasil lokal.

## 0.2.0 — kandidat internal
- Dua musik latar, 11 efek dan pemisahan layanan audio.
- Validasi simpanan lama, pemisahan acak visual dan dadu, tes dan workflow GitHub.
- Setup Android, VS Code dan pedoman Codex.

Nomor versi dipilih untuk fase prototipe. ZIP awal memakai 1.0.0+1 sebagai nilai awal. Paket ini memakai 0.2.0+2.

## Prototipe awal
- Menu, papan, bot, permainan lokal, pengaturan dan penyimpanan.
