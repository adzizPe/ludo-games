# Audio permainan

TableAudio memutar assets/audio/bgm/bgm.mp3 dalam loop. Musik berlanjut saat berpindah layar. Level dasar musik menu 64% dan pertandingan 16%. Ketukan dan langkah memakai 38% di menu dan 64% di papan. Efek lain memakai 72% dan 92%. confetti-pop-sound.mp3 diputar satu kali saat menang pada 100% pengaturan efek. Semua level dikalikan volume pilihan pemain. Musik dijeda saat hasil dan saat aplikasi masuk latar belakang.

Efek tendangan memakai aset proyek assets/audio/sfx/capture.wav sekali per pendaratan.

Empat kanal lowLatency berbagi cache klik, dadu, langkah awal dan pop kemenangan. Langkah bergilir memakai tiga WAV. Pemutar tidak meminta pembaruan posisi audio. Uji perpindahan layar saat musik mati, jalankan python tools/check_audio.py dan dengarkan hasil python tools/preview.py di docs/preview.mp3. Pratinjau mencakup delapan detik musik pada masing-masing level lalu contoh efek. BGM asli memiliki puncak hasil dekode di atas 1 sehingga pemeriksaan memperhitungkan pengali tertinggi 0,64.
