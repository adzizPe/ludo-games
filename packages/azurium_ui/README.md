# Azurium • Kepulauan Langit

Paket UI lokal untuk disambungkan ke source Ludo Games terbaru di VS Code. Ini bukan pengganti folder lib aplikasi. Ekstrak sehingga folder packages/azurium_ui/ berada di dalam repository. Buka PROMPT_CODEX.md untuk menjalankan integrasi dengan Codex.

## Pratinjau tanpa menyentuh kode game

Di terminal Windows dari packages/azurium_ui jalankan perintah berikut setelah Flutter dan Android SDK siap.

```powershell
flutter pub get
flutter test
cd example
flutter create --platforms=android --no-pub --project-name island_demo .
flutter pub get
flutter run
```

Demo menampilkan menu, pengaturan, dialog, papan kosong, dadu 3D dan SFX. Mode offline membuka layar uji yang sama. Musik dan pengaturan jumlah pemain pada demo hanya menyimpan nilai dalam memori. Pemain, bot, musik, simpanan, kemenangan dan logika interaksi berasal dari aplikasi induk setelah integrasi. Jangan salin folder android demo ke aplikasi utama.

## Aset dan komponen

- launcher/master.png adalah gambar ikon sumber. launcher/res berisi lima mipmap ic_launcher.png dari mdpi hingga xxxhdpi. Pastikan manifest dan resource adaptive icon lama tidak menutupi ikon baru.
- assets/art memuat latar tanpa tombol dan logo terpisah. assets/fonts memuat Nunito Bold beserta SIL OFL. Ikon, logo dan latar dibuat untuk paket ini. WAV sementara berasal dari sintesis proyek Ludo sebelumnya.
- Ganti assets/audio/sfx/ui/click.wav dengan SFX milikmu. Gunakan WAV PCM 16 bit pendek. Pertahankan nama file, lalu hentikan dan buka ulang aplikasi. roll.wav untuk benturan dadu.
- Press menggunakan 0.96 selama 50 ms lalu spring. Callback click dipanggil sekali per aktivasi sah. Pembatalan saat scroll tidak mengeluarkan suara. Pengurangan gerak sistem tetap dihormati.
- DiceFlight menerima hasil 1–6 dari game. Enam bidang diproyeksikan dari koordinat 3D dengan perspektif, rotasi, pencahayaan dan pantulan yang dianimasikan. Angka hasil ditampilkan di muka depan. Gerak menggunakan kurva, bukan simulasi rigid body. Pasang pada Stack berukuran penuh dengan key unik untuk setiap lemparan.
- IslandBoard menyediakan kisi 13 × 13 persegi. Pion harus diletakkan memakai ukuran bagian dalam dari callback overlay. Jangan memakai koordinat lama berbasis gambar 900 × 1600.
- Uji kembali clipping, latensi, batas sistem Android dan kinerja di perangkat nyata. SDK Flutter tidak tersedia saat paket ini disusun.
