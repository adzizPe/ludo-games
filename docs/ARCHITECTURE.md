# Arsitektur

GameStore membaca jumlah pemain dari cpuPlayers atau localPlayers, dengan preferensi lama players sebagai cadangan. Pilihan disimpan saat pertandingan dimulai. Lanjutkan dan Main lagi menggunakan jumlah pemain dari pertandingan. Jumlah pemain online berasal dari room. Papan, posisi pion dan kartu memakai rotasi yang sama untuk kursi lokal.

Mode online memakai server Node.js satu proses. Lihat [operasi dan pengujian](ONLINE.md). Snapshot daring terpisah dari GameStore.

- main.dart mengunci potret dan menyiapkan SharedPreferences. app/game.dart mengelola splash, menu, papan, lifecycle dan navigasi lokal. Dialog ada di app/dialogs.dart.
- features/gameplay/domain adalah Dart murni. MatchState memvalidasi snapshot dan langkah. BotStrategy menilai pilihan yang sudah legal.
- application/turn_controller.dart mengunci input, menjadwalkan animasi langkah dan mengatur bot. ChangeNotifier membangun ulang wilayah papan. Audio dan penyimpanan masuk melalui callback.
- data/game_store.dart membaca preferensi bertipe dan mengantrekan operasi tulis. Kegagalan disampaikan melalui SnackBar.
- presentation/board.dart dan art.dart memetakan pion lewat IslandBoard.center, mengelompokkan tumpukan dan menggambar karakter serta konfeti. Paket azurium_ui menyediakan Lagoon, Press, panel, kartu, papan dan DiceFlight. Board dan dialog memakai ekstensi privat state Game. shared/game_button.dart mengatur sentuhan dan Semantics.
- core/audio/game_audio.dart membatasi akses plugin. Game menerima GameAudio dan Random untuk tes.

Pengendali mengambil satu angka, menjalankan roll di snapshot terpisah dan mengantrekannya sebelum animasi. Setiap lemparan memakai ID baru. Pengendali menolak callback lama atau ganda dan melanjutkan setelah 1,5 detik bila callback hilang. Papan tetap memperlihatkan pemain lama sampai dadu mendarat. Saat bergerak, hanya langkah visual berubah sebelum move dijalankan. Selama itu snapshot terakhir masih memiliki pending. Sesudah move, antrekan menyimpan posisi atau menghapus match bila menang.

Panel menutup akses papan. Saat latar belakang, proses menunggu resume dan audio dijeda. Dispose membatalkan timer dan membebaskan player. Bot berjalan hanya ketika layar aktif, giliran legal dan pengendali bebas.
