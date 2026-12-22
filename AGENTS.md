# Pedoman Codex untuk Ludo Games

Berlaku di seluruh repository. Jelaskan hasil dalam bahasa Indonesia. Gunakan nama simbol Dart berbahasa Inggris. Periksa git status dan baca README serta dokumen fitur terkait sebelum mengedit. Pertahankan perubahan pengguna yang tidak terkait.

## Identitas tetap

Ludo Games oleh Azurium Digital Studio. Android potret dengan applicationId dan namespace `com.games.ludogames`. Jangan mengganti identitas tanpa persetujuan pemilik. Paket Dart `ludo_azurium`. Teks pemain berbahasa Indonesia.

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
- Gunakan paket lokal packages/azurium_ui dengan alias. Letakkan kontrol di SafeArea di atas Lagoon. Pakai Press untuk semua aktivasi, satu klik lewat GameAudio, dan hormati pengurangan gerak sistem. Hindari haptic. Pion mengikuti IslandBoard.center. Beri DiceFlight ID unik dan simpan hasil sebelum animasi.
- Untuk aset, perbarui pubspec.yaml, panduan aset dan catatan sumber. Hindari mengubah gambar asli tanpa permintaan.

## Standar dan kriteria selesai

- Pertahankan fitur offline, animasi terbatas, tombol mengilap dan audio meja asli. Dukung TalkBack, simbol tim, pengurangan gerak, dialog yang bisa digulir dan kontrol utama 48 dp. Uji ukuran dalam docs/ACCESSIBILITY.md.
- Pisahkan UI, pengendali giliran, domain, GameStore dan GameAudio sesuai docs/ARCHITECTURE.md. Batalkan timer, lepas sumber daya dan tangani kegagalan. Periksa dampak setiap dependensi.
- Sasaran 60 FPS, 16,67 ms per frame, RAM <200 MB dan mulai dingin <3 detik. Bedakan sasaran dan hasil profil dalam docs/PERFORMANCE.md.
- Setiap APK release arm64-v8a, armeabi-v7a dan x86_64 wajib **<50.000.000 byte**. Gunakan split ABI dan tools/check_apk_size.dart. Jangan ukur dari debug.
- Jangan masukkan kredensial, data pribadi, analitik atau layanan jaringan tanpa otorisasi. CI memakai izin minimum. Rilis internal memakai kunci debug dan tidak boleh dipublikasikan.
- Target cakupan domain ≥90% dan keseluruhan ≥80%. Selesai setelah pemeriksaan relevan lulus, diff ditinjau dan dokumentasi, CHANGELOG serta bukti dan batasan pada docs/AUDIT_REPORT.md diperbarui. Ikuti docs/QUALITY_CHECKLIST.md dan CONTRIBUTING.md.

## Verifikasi

Gunakan dart tools/bootstrap.dart jika host Android belum dibuat. Jalankan flutter pub get di packages/azurium_ui, subfolder example dan root. Jalankan flutter analyze dan flutter test juga di paket. Periksa tampilan mulai dari 320 × 480 dengan flutter test test/preview_ui.dart. Di root jalankan dart format lib test tools integration_test, flutter analyze, flutter test --coverage dan dart tools/stress.dart 300. Untuk perubahan aturan jalankan 10000 simulasi. Untuk audio, UI, penyimpanan atau lifecycle uji juga integration_test/android_test.dart pada perangkat bila tersedia. Untuk kandidat jalankan 10.000 simulasi, python tools/check_audio.py, build debug dan release per ABI, validasi metadata dan ukuran. Periksa diff akhir.

Jangan menonaktifkan tes atau aturan analyzer untuk meloloskan CI. Laporkan tes yang benar-benar berjalan, kegagalan dan yang belum dapat diverifikasi. Jangan menyimpan kunci atau token. Jangan push, membuat tag atau memublikasikan rilis tanpa permintaan pemilik.
