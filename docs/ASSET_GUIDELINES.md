# Aset Kepulauan Langit

Simpan latar dan logo terpisah di packages/azurium_ui/assets/art. Gunakan transparansi logo dan pertahankan rasio gambar. Daftarkan aset paket di pubspec.yaml milik paket. Font Nunito disertai OFL. Aplikasi menyertakan assets/images/splash.webp dan assets/images/menu.webp yang diberikan pemilik. OriginalSplash mengambil ilustrasi utama, lingkaran titik dan nama studio dari bagian berbeda pada kanvas 900 × 1600. Pertahankan koordinat di lib/app/original_art.dart agar bar yang tercetak di gambar tetap tersembunyi. OriginalMenuArt memakai ilustrasi bagian atas menu tanpa tombol bawaan. game.webp dan launcher/master.png tetap di luar bundel Flutter.

Ikon Android berasal dari launcher/res di paket. Jalankan dart tools/bootstrap.dart untuk menyalin lima kepadatan dan memeriksa host. Periksa android:icon, android:roundIcon serta kemungkinan resource pengganti pada mipmap-anydpi-v26. Jalankan flutter test test/preview_ui.dart untuk melihat simulasi mask bundar dan squircle di build/preview.

Audio menu dan pertandingan tetap di assets/audio. Klik aplikasi memakai assets/audio/sfx/click.wav. Bunyi dadu memakai assets/audio/sfx/ui/roll.wav dari paket. Gunakan python tools/check_audio.py serta python tools/inspect_apk.py setelah split untuk memeriksa format dan isi bundel. Simpan sumber produksi terpisah.

Bootstrap memasang ikon adaptif mulai API 26 dengan sumber launcher/master.png 1254 × 1254 yang disalin ke drawable-xxxhdpi dan latar #062694. Android 12 ke atas memakai warna yang sama untuk splash sistem dan alas ikon pada tema terang maupun gelap. Inset khusus ikon startup 15% per sisi mempertahankan ukuran ikon layar utama.

Piala memakai assets/Piala.png. Konfeti kemenangan bersumber dari assets/efekconfetti.mp4. Buat ulang versi transparan untuk panel dengan perintah berikut. MP4 4K tetap di luar APK.

```
ffmpeg -i assets/efekconfetti.mp4 -vf "fps=24,crop=2160:1000,scale=648:300:flags=lanczos,format=rgba,colorkey=black:0.065:0.19" -c:v libwebp_anim -quality 84 -loop 0 -y assets/confetti-loop.webp
```
