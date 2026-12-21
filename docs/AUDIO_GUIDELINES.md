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

BGM stereo Ogg Vorbis dan SFX mono PCM 16-bit memakai 44,1 kHz. Efek dadu dan langkah bergilir agar tidak identik berturut-turut. Periksa jeda loop Android, volume di speaker HP, respons lemparan pertama, tumpang tindih langkah, dan jeda saat aplikasi di latar belakang.

Untuk mengubah bunyi, gunakan Python 3 dengan NumPy, SciPy dan FFmpeg di PATH dari root. Jalankan python tools/soundtrack.py lalu python tools/preview.py dan python tools/check_audio.py. Generator menimpa aset yang sesuai. Pengguna game tidak memerlukan Python.
