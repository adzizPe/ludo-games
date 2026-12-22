# Aset Kepulauan Langit

Simpan latar dan logo terpisah di packages/azurium_ui/assets/art. Gunakan transparansi logo dan pertahankan rasio gambar. Daftarkan aset paket di pubspec.yaml milik paket. Font Nunito disertai OFL. Aplikasi menyertakan assets/images/splash.webp dan assets/images/menu.webp yang diberikan pemilik. OriginalSplash mengambil ilustrasi utama, lingkaran titik dan nama studio dari bagian berbeda pada kanvas 900 × 1600. Pertahankan koordinat di lib/app/original_art.dart agar bar yang tercetak di gambar tetap tersembunyi. OriginalMenuArt memakai ilustrasi bagian atas menu tanpa tombol bawaan. game.webp dan launcher/master.png tetap di luar bundel Flutter.

Ikon Android berasal dari launcher/res di paket. Jalankan dart tools/bootstrap.dart untuk menyalin lima kepadatan dan memeriksa host. Periksa android:icon, android:roundIcon serta kemungkinan resource pengganti pada mipmap-anydpi-v26. Jalankan flutter test test/preview_ui.dart untuk melihat simulasi mask bundar dan squircle di build/preview.

Audio menu dan pertandingan tetap di assets/audio. Klik aplikasi memakai assets/audio/sfx/click.wav. Bunyi dadu memakai assets/audio/sfx/ui/roll.wav dari paket. Gunakan python tools/check_audio.py serta python tools/inspect_apk.py setelah split untuk memeriksa format dan isi bundel. Simpan sumber produksi terpisah.

Bootstrap memasang ikon adaptif mulai API 26 dengan gambar asli xxxhdpi dan latar #062694. Android 12 ke atas memakai warna yang sama untuk splash sistem dan alas ikon pada tema terang maupun gelap.
