# Audio meja permainan

Dengarkan preview.mp3 di folder ini. Delapan detik pertama berisi musik menu dan delapan detik berikutnya musik pertandingan. Sesudahnya terdengar tombol, ketiga lemparan, langkah, tangkapan, bonus enam, finis dan kemenangan. Preview memperdengarkan aset terpisah, bukan rekaman dari HP.

| Aset | Peran |
|---|---|
| terrace.ogg | Menu, 100 BPM, petikan dan perkusi kayu, 19,2 detik |
| table.ogg | Papan, 80 BPM, aransemen lebih renggang, 24 detik |
| dice0–2.wav | Rangkaian tumbukan plastik dengan selang memendek |
| step0–2.wav | Variasi ketukan pendek pada papan berongga |
| tap.wav, capture.wav | Klik dan tumbukan ganda dengan gesekan |
| six.wav, finish.wav, victory.wav | Isyarat bernada untuk bonus dan pencapaian |

BGM stereo Ogg Vorbis dan SFX umumnya mono PCM 16-bit memakai 44,1 kHz. Langkah bergilir di antara tiga variasi. Saat permainan berlangsung, semua klik memakai assets/audio/sfx/click.wav stereo 44,1 kHz dan benturan kubus memakai roll.wav dari packages/azurium_ui/assets/audio/sfx/ui. Preview lama memuat varian dadu dan klik arsip. Periksa jeda loop Android, volume di speaker HP, respons lemparan pertama, tumpang tindih langkah, dan jeda saat aplikasi di latar belakang.

Untuk mengubah bunyi, gunakan Python 3 dengan NumPy, SciPy dan FFmpeg di PATH dari root. Jalankan python tools/soundtrack.py lalu python tools/preview.py dan python tools/check_audio.py. Generator menimpa aset yang sesuai. Pengguna game tidak memerlukan Python.

Tiga efek tambahan open.wav, close.wav dan defeat.wav berasal dari python tools/panel_sounds.py. Ketiganya belum masuk preview lama. TableAudio memuat awal click, roll dan step0, memakai satu pemutar musik dan empat kanal efek lowLatency. Setiap kanal memiliki antrean dan mengabaikan permintaan lama setelah silence. Musik dijeda saat hasil akhir sehingga isyarat kemenangan atau kekalahan terdengar. Volume independen mengalikan level dasar, disimpan 220 ms setelah perubahan terakhir dan saat panel ditutup atau aplikasi dijeda. Pemutar menunggu operasi aktif sebelum dispose.

Uji mute saat suara pertama dimuat, transisi menu ke papan, panggilan masuk dan penyambungan headset. Pengukuran peak tiap aset tidak membuktikan campuran bebas clipping atau latensi perangkat.

Karena game tidak menampilkan posisi putar, setel positionUpdater ke null untuk semua AudioPlayer. Pada audioplayers 6.7.1, FramePositionUpdater menjadwalkan callback frame berulang selama pemutaran. Uji test/audio_test.dart menjaga konfigurasi ini dan memeriksa mute saat stop masih berjalan.
