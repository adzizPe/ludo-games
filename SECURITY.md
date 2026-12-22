# Keamanan proyek

Game menyimpan preferensi dan progres lokal. Anggap data lokal bisa berubah. Saat menambah fitur online, lakukan validasi giliran, posisi, hasil dadu dan hadiah di server. Jangan menyimpan token di preferensi biasa. Jangan masukkan keystore, kredensial, data pemain atau log sensitif ke git dan artefak.

Laporkan masalah sensitif melalui kanal privat pemilik repository. Sertakan versi, dampak dan reproduksi minimal tanpa data asli pemain. Sebelum mengaktifkan rilis produksi, tinjau izin workflow, kunci penandatanganan, sumber aset, serta akses tim. Gunakan persetujuan manual untuk distribusi publik.

Manifest utama membatasi lalu lintas HTTP biasa. INTERNET pada debug dan profile dipakai alat Flutter. Periksa hasil gabungan tiap release dengan tools/inspect_apk.py. Kunci debug lokal tidak boleh dipakai untuk distribusi publik. Hanya job draft tag memiliki contents write. Periksa perubahan Dependabot, hash lockfile dan lisensi sebelum merge. Identitas perangkat, dump log mentah dan data simpanan pribadi tidak boleh masuk laporan publik.
