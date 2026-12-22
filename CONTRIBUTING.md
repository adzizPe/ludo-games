# Alur solo developer

Mulai dari main yang sudah sinkron. Buat cabang pendek seperti feature/pawn-labels atau fix/resume. Catat langkah reproduksi di issue, tambahkan tes, lalu implementasikan satu perubahan terukur. Gunakan commit feat, fix, perf, docs atau test. Periksa git diff dan jalankan pemeriksaan di AGENTS.md. Untuk perubahan pemain, tambahkan catatan di CHANGELOG.md.

Buka pull request ke main. Gunakan template PR untuk meninjau sendiri bukti uji. Setelah run pertama berhasil, pertimbangkan mewajibkan job verify di pengaturan branch tanpa mensyaratkan persetujuan orang lain. Gabungkan setelah pemeriksaan lulus. Gunakan git revert untuk membatalkan commit yang terlanjur digabungkan.

Gunakan Flutter 3.35.7 dan sertakan pubspec.lock ketika resolusi berubah. Tinjau izin, lisensi serta selisih ukuran untuk paket baru. Gunakan docs/QUALITY_CHECKLIST.md sebelum merge. PR tidak menghasilkan APK. Jalankan workflow manual untuk memeriksa kandidat sebelum tag.
