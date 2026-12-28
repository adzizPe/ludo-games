# Pemasangan VPS Ludo Games

Aplikasi memakai https://129.226.88.24 melalui WebSocket aman di port 443. Tidak perlu mengetik alamat di HP. Pastikan IP publik statis dan mengarah ke VPS ini. Hanya versi aplikasi yang memuat perubahan ini memiliki lobi baru.

## Ubuntu 24.04 baru

1. Pastikan bisa SSH dengan akun sudo. Pada firewall penyedia VPS izinkan TCP masuk 80 dan 443 dari internet, pertahankan akses SSH administrator. Port 3030 harus tetap privat. Periksa juga firewall OS. Jika UFW aktif, jalankan `sudo ufw allow 80/tcp` dan `sudo ufw allow 443/tcp`. Jangan menonaktifkan firewall atau mengubah port SSH.
2. Periksa OS dan layanan pada VPS dengan `cat /etc/os-release`, `uname -m`, `sudo ss -ltnp` dan `sudo ufw status`. Pemasang otomatis ditujukan untuk Ubuntu 24.04 amd64 atau arm64 baru dengan systemd, snapd dan port 80, 443, 3030 bebas. Jika ada Nginx, panel hosting, aplikasi lain atau sertifikat, gunakan integrasi manual di bawah.
3. Di PowerShell laptop, ganti ubuntu dengan nama akun SSH kamu. Gunakan opsi -P untuk scp dan -p untuk ssh jika port SSH khusus. Cocokkan sidik jari host yang pertama kali muncul dengan informasi dari penyedia VPS.

```powershell
scp D:\Ludo-VPS\ludo-server.tar.gz ubuntu@129.226.88.24:~/
ssh ubuntu@129.226.88.24
```

4. Di terminal VPS, jalankan perintah berikut setelah membaca pemasang. Pemasang memasang paket, menjalankan layanan dan menyetujui ketentuan pelanggan Let's Encrypt menggunakan azuriumstudio@gmail.com. Pastikan kamu menyetujui ketentuannya dan alamat tersebut benar sebelum menjalankan sudo.

```bash
mkdir -p ~/ludo-server
tar -xzf ~/ludo-server.tar.gz -C ~/ludo-server
cd ~/ludo-server
cat deploy/install.sh
sudo bash deploy/install.sh
```

5. Verifikasi layanan dan pembaruan sertifikat. Sertifikat IP berumur sekitar enam hari, sehingga jadwal perpanjangan harus aktif. Biarkan port 80 terbuka untuk validasi. Pastikan simulasi renew berhasil dan timer snap.certbot.renew terjadwal.

```bash
sudo systemctl status ludo nginx --no-pager
sudo nginx -t
sudo /snap/bin/certbot certificates
sudo /snap/bin/certbot renew --dry-run
systemctl list-timers --all | grep certbot
sudo journalctl -u ludo -n 40 --no-pager
```

6. Dari PowerShell laptop periksa HTTPS dan koneksi WebSocket aktual.

```powershell
curl.exe -fsS https://129.226.88.24/
Set-Location D:\ludo-games\server
node deploy/check.mjs
```

Hasil yang diharapkan adalah Ludo Games v1 dan WebSocket OK. Pemeriksaan memakai socket.io-client dari dependensi pengembangan lokal. Jika dependensi belum tersedia jalankan npm.cmd ci dari folder server di laptop. Setelah build diizinkan, uji dua HP pada jaringan berbeda dengan Buat room dan Gabung room. Coba putuskan jaringan sebentar lalu sambungkan lagi.

## VPS yang sudah dipakai

Jangan jalankan pemasang otomatis. Cadangkan konfigurasi layanan lama. Siapkan Node.js 22 dan salin main.js, game.js, rooms.js, package.json dan package-lock.json ke /opt/ludo-games/app. Jalankan npm ci --omit=dev --ignore-scripts di sana. Sesuaikan ExecStart di deploy/ludo.service dengan path absolut node yang dapat dijalankan akun layanan. Pasang unit ke /etc/systemd/system/ludo.service, jalankan sudo systemctl daemon-reload dan sudo systemctl enable --now ludo. Cek curl http://127.0.0.1:3030/. Jika port ini terpakai pilih port loopback kosong yang sama di unit dan proxy.

Untuk Nginx, gabungkan lokasi challenge dari deploy/http.conf ke virtual host IP port 80, buat /var/www/ludo-acme dan uji nginx -t sebelum reload. Gunakan Certbot 5.4 atau lebih baru. Perintah berikut mengasumsikan Certbot sudah terpasang dan bisa diakses lewat PATH.

```bash
sudo certbot certonly --preferred-profile shortlived --webroot --webroot-path /var/www/ludo-acme --ip-address 129.226.88.24 --cert-name 129.226.88.24
```

Sertifikat IP perlu disajikan untuk koneksi TLS tanpa SNI. Periksa default_server 443 yang sudah ada sebelum menggabungkan deploy/https.conf. Jangan menduplikasi default_server atau mengganti sertifikat situs lain. Jika konflik, gunakan IP khusus atau subdomain dan sesuaikan LUDO_SERVER saat kompilasi. Pasang hook reload Nginx seperti di deploy/install.sh dan periksa timer renew. Untuk panel hosting, Apache atau Caddy gunakan konfigurasi ekuivalen sesuai layanan yang sudah ada.

## Perawatan

Jika muncul 502, periksa journalctl dan port lokal 3030. Jika validasi gagal, periksa IP, NAT dan akses HTTP publik ke /.well-known/acme-challenge/. Jangan melewati validasi TLS. Jika gagal tersambung saat HTTPS normal, periksa jalur /socket.io/, upgrade WebSocket, dan pengaturan proxy. Saat memperbarui backend lakukan pada jam sepi karena restart memutus semua pertandingan aktif. Gunakan satu proses Node, jangan aktifkan cluster karena kondisi room hanya ada di RAM. Tinjau log, keamanan, pembatasan trafik dan kebijakan privasi sebelum menyediakan akses publik.

Referensi [sertifikat IP dari Let's Encrypt](https://letsencrypt.org/2026/03/11/shorter-certs-certbot).
