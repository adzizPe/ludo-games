# Keputusan teknis

Dart murni cukup untuk giliran diskret. CustomPainter menggambar pion dan dadu di atas WebP pemilik. Papan memakai koordinat desain 900 × 1600 dengan SafeArea dan BoxFit.contain. Pertahankan rasio agar area sentuh cocok dengan gambar.

SharedPreferences menyimpan music, sound, players dan match. Contoh snapshot sebelum pion keluar untuk dua pemain berikut dapat dipakai sebagai fixture.

```json
{"version":1,"count":2,"cpu":true,"turn":0,"pos":[-1,-1,-1,-1,-1,-1,-1,-1],"pending":6,"last":6}
```

Versi yang hilang diperlakukan sebagai versi satu. Versi asing atau data rusak menampilkan dialog. Penyimpanan bersifat asinkron dan belum menjamin pemulihan bila proses dibunuh tepat saat penulisan. Jika menambah akun atau inventaris, pisahkan data tersebut dari progres satu pertandingan.
