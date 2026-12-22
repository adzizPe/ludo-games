# Keputusan teknis

Dart murni cukup untuk giliran diskret. IslandBoard menggambar kisi persegi 13 × 13. Posisi pion memakai ukuran sisi dalam overlay dan IslandBoard.center. DiceFlight menerima hasil dari TurnController. Lagoon memakai BoxFit.cover di belakang SafeArea kontrol.

SharedPreferences menyimpan music, sound, players dan match. Contoh snapshot sebelum pion keluar untuk dua pemain berikut dapat dipakai sebagai fixture.

```json
{"version":1,"count":2,"cpu":true,"turn":0,"pos":[-1,-1,-1,-1,-1,-1,-1,-1],"pending":6,"last":6}
```

Versi yang hilang diperlakukan sebagai versi satu. Versi asing atau data rusak menampilkan dialog. Penyimpanan bersifat asinkron dan belum menjamin pemulihan bila proses dibunuh tepat saat penulisan. Jika menambah akun atau inventaris, pisahkan data tersebut dari progres satu pertandingan.

GameStore menerima match berupa string JSON sampai 16 KiB. Snapshot lama tanpa version valid. Version null eksplisit, tipe salah, giliran di luar rentang, pilihan mustahil, tumpukan campuran di petak biasa dan posisi pemenang ditolak. Tombol permainan baru meminta konfirmasi saat kunci match ada.

musicVolume dan soundVolume berupa double 0–1, bawaan 1. Kunci lama reduceMotion dan vibration diabaikan. Pengurangan gerak mengikuti sistem. Mute menyimpan level nonnol terakhir. Preferensi invalid memakai nilai bawaan. Tidak ada perubahan skema match. Jika kelak menambah server, validasi ulang perintah di server dan jangan percaya snapshot klien.
