# Alur state

lib/main.dart masih mengelola navigasi, panel, lifecycle, waktu animasi dan adapter SharedPreferences. Widget Game menerima GameAudio dan Random opsional agar tes dapat mengendalikan keduanya. Pisahkan controller dan penyimpanan pada refaktor berikutnya.

1. human atau bot memanggil roll. busy mengunci input. Nilai final diambil sekali sebelum frame dadu.
2. MatchState.roll menghitung choices. Jika tidak ada langkah, advance memproses giliran. State disimpan.
3. move menampilkan langkah sementara lewat step. Domain baru berubah pada akhir animasi. MatchState.move menjalankan tangkapan dan giliran. State disimpan kembali.
4. Saat aplikasi dihentikan di tengah animasi langkah, snapshot terakhir masih berisi pilihan yang tertunda. Kemenangan menghapus match.

Domain di lib/features/gameplay/domain/rules.dart tidak memerlukan Flutter. Fungsi slot dan painter dalam presentation/art.dart memetakan posisi ke gambar. TableAudio di core/audio menangani dua scene dan empat kanal efek.
