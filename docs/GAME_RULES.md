# Aturan varian Azurium

Online memakai waktu server 30 detik untuk melempar dan 30 detik untuk memilih. Setelah waktu pilihan habis, server menggerakkan pion sah pertama. Waktu tetap berjalan saat aplikasi di latar belakang. Keluar secara sengaja mengakhiri pertandingan.

Misi di Pengaturan memberi 1, 2 dan 3 koin per iklan yang dikonfirmasi SDK, serta 8 koin setelah 30 menit bermain aktif. Tiap misi berlaku sekali per tanggal lokal. Saldo dan pembelian disimpan per perangkat pada collection.v1. Beli menambah koleksi tanpa mengganti desain aktif. Pakai dan Lepas gratis untuk tiap kategori. Desain vektor dibuat di Flutter dan tidak memengaruhi angka dadu.

- Dua pemain memakai biru dan emas. Tiga memakai biru, merah, emas. Empat menambahkan hijau.
- Pion di markas bernilai -1. Angka enam dapat mengeluarkan pion ke posisi 0 atau memajukan pion aktif enam langkah. Enam memberi giliran lagi termasuk bila tak ada langkah legal. Tidak ada penalti tiga kali enam.
- Posisi relatif 0–42 memakai lintasan umum 44 petak dengan selisih awal 11 petak per tim.
- Petak awal dan bintang aman. Mendarat tepat di petak umum lain mengembalikan semua pion lawan di sana ke markas dan memberi satu giliran tambahan. Bonus tidak berlipat jika mendapat enam. Tumpukan lama tetap terbaca.
- Posisi 43–46 adalah jalur pribadi. Posisi 47 finis. Langkah yang melewati finis ditolak. Setiap pion yang finis memberi satu giliran tambahan, tanpa menggandakan bonus angka enam. Pion keempat langsung memenangkan permainan.
- Jika tepat satu pion bisa finis setelah lemparan 1 sampai 5, pion itu otomatis masuk. Jika tiga pion telah finis dan pion terakhir sudah keluar rumah, setiap lemparan sah langsung menggerakkannya, termasuk angka enam. Pion di rumah tetap dipilih manual. Untuk pilihan lain ketuk pion yang bersinar. Jika tidak ada langkah, giliran diproses otomatis.

Bot memberi skor posisi tujuan ditambah 200 untuk finis , 60 untuk menendang dan 34 untuk keluar markas. Nilai seri mengikuti urutan pion.
