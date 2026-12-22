# Pengukuran kinerja

Pengukuran berikut berasal dari tahap stabilisasi sebelum integrasi Kepulauan Langit. Profil perangkat untuk antarmuka baru perlu diukur ulang.

## Perangkat dan metode

Samsung SM-G935F, Android 8.0 API 26 ARM64, area keluaran Android 1080 × 1920, Flutter 3.35.7 profile. Dua run flutter drive memuat pengaturan, bantuan, Mabar, satu lemparan serta 10 kali kembali dan lanjutkan. Pencatatan FrameTiming dimulai setelah menu tersedia. PSS diperoleh melalui adb shell dumpsys meminfo berkala. Pengambilan memori dapat memicu GC dan memengaruhi durasi frame.

Run pertama sudah memakai pengendali terpisah dan pelaporan posisi audio yang dimatikan. Run kedua mengisolasi penggambaran panggung, tombol dan panel dengan RepaintBoundary, memisahkan latar redup dari animasi dialog serta menghapus lapisan opacity layar penuh. Cegah pembaruan status tekan saat nilainya sama.

| Ukuran | Run pertama | Run kedua | Sasaran |
|---|---:|---:|---|
| Frame terlapor | 341 | 353 | Skenario sama |
| UI >16,667 ms | 10 (2,93%) | 10 (2,83%) | Mendekati 0 |
| Raster >16,667 ms | 136 (39,88%) | 135 (38,24%) | Mendekati 0 |
| PSS tertinggi tersampel | 139.413 KiB (136,1 MiB) | 127.898 KiB (124,9 MiB) | <200 MB, diutamakan <150 MB |
| Dari main Dart sampai tombol menu | 1.494 ms | 1.486 ms | Bedakan dari startup proses |

PSS kedua sesi berada di bawah 150 MB desimal pada saat sampel diambil. Ini belum membuktikan puncak sepanjang sesi, bebas kebocoran, maupun perubahan yang signifikan. PSS juga dipengaruhi oleh swap. Variasi angka dadu, kondisi cache, suhu dan proses lain tidak dikontrol. Angka frame UI dan raster dapat saling tumpang tindih. Jumlah frame yang dilaporkan tidak sama dengan FPS. Perubahan raster kecil dan belum membuktikan percepatan.

## Tindak lanjut

Target 60 FPS belum tercapai pada skenario ini. Pisahkan trace layar bantuan, lompatan, transisi menu dan pemuatan tekstur pertama di DevTools. Ulangi dengan seed sama dan tanpa pengambilan PSS bersamaan. Bandingkan biaya bayangan kartu, overscroll dan skala kanvas sebelum mengubah aset. Ukur sesi 30 menit di HP RAM 2 GB serta tablet fisik. Belum ada bukti pemakaian baterai, persentase CPU/GPU, latensi audio, waktu cold start lengkap hingga input, atau situasi interupsi panggilan.

Lihat APK_SIZE_REPORT.md untuk pengaruh kode dan audio pada ukuran. Sesudah migrasi grafik dan audio lama tetap identik dengan sumber.

## Peluncuran release ARM64

Lima proses baru dengan adb shell am start -W -S pada perangkat sama memberi TotalTime berturut-turut 2.885, 2.692, 1.529, 1.716 dan 1.201 ms. Median 1.716 ms. Seluruh pengukuran sampai aktivitas tampil di bawah tiga detik. Durasi ini tidak membuktikan waktu dari ikon diketuk hingga interaksi menu diterima. Jangan menjumlahkan angka profil dan release.

Sampel PSS sekitar lima detik setelah setiap peluncuran sebesar 56.102, 54.272, 52.559, 54.652 dan 52.995 KiB. Angka ini hanya untuk awal sesi, bukan pertandingan panjang.
