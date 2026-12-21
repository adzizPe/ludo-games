# Pedoman Codex untuk Ludo Games

Berlaku di seluruh repository. Jelaskan hasil dalam bahasa Indonesia. Gunakan nama simbol Dart berbahasa Inggris. Periksa git status dan baca README serta dokumen fitur terkait sebelum mengedit. Pertahankan perubahan pengguna yang tidak terkait.

## Prioritas

1. Jaga aturan, simpanan dan giliran pemain. Reproduksi bug dengan tes sebelum memperbaiki.
2. Pertahankan identitas grafis Azurium dan dukungan perangkat kecil. Periksa dialog dan sentuhan pada 360 × 640 dan 412 × 915.
3. Ukur sebelum mengklaim perbaikan kinerja. Hindari dependensi yang tidak dibutuhkan.

## Batas modul

- lib/features/gameplay/domain harus murni Dart. Jangan tambahkan BuildContext, waktu animasi, plugin atau I/O ke MatchState.
- Hasil dadu memakai Game.random. Random kosmetik hanya untuk frame visual. Satu lemparan hanya boleh mengubah state sekali.
- Ubah jalur dan fungsi slot bersamaan. Periksa posisi 0, 42, 43 dan 47 di semua rotasi.
- Simpanan match versi 1 dan data lama tanpa nomor versi harus tetap terbaca. Tambahkan migrasi dan tes jika skema berubah. Jangan mengganti simpanan rusak tanpa konfirmasi.
- Akses audioplayers melalui GameAudio. Jeda saat background, hentikan efek saat dimatikan dan lepas player. Gunakan FakeAudio untuk tes widget.
- Labeli tombol dengan Semantics dan pertahankan key action-* yang dipakai tes. Jangan mengandalkan warna saja untuk informasi baru.
- Untuk aset, perbarui pubspec.yaml, panduan aset dan catatan sumber. Hindari mengubah gambar asli tanpa permintaan.

## Verifikasi

Gunakan dart tools/bootstrap.dart jika host Android belum dibuat. Jalankan flutter pub get, dart format lib test tools integration_test, flutter analyze, flutter test --coverage dan dart tools/stress.dart 300. Untuk perubahan aturan jalankan 10000 simulasi. Untuk audio, UI, penyimpanan atau lifecycle uji juga integration_test/android_test.dart pada perangkat bila tersedia. Periksa diff akhir.

Jangan menonaktifkan tes atau aturan analyzer untuk meloloskan CI. Laporkan tes yang benar-benar berjalan, kegagalan dan yang belum dapat diverifikasi. Jangan menyimpan kunci atau token. Jangan push, membuat tag atau memublikasikan rilis tanpa permintaan pemilik.
