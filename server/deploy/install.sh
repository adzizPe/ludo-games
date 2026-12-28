#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source /etc/os-release
[[ "$EUID" == 0 && "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]] || { echo 'Gunakan sudo pada Ubuntu 24.04.'; exit 1; }
case "$(uname -m)" in
 x86_64) arch=x64 ;;
 aarch64) arch=arm64 ;;
 *) echo 'Arsitektur belum didukung'; exit 1 ;;
esac
umask 022
base=/opt/ludo-games
ip=129.226.88.24
if [[ ! -f "$base/.installer" ]]; then
  if [[ -e "$base" || -e /etc/systemd/system/ludo.service || -d /etc/nginx || -d /etc/letsencrypt ]] || ss -Hltn 'sport = :80 or sport = :443 or sport = :3030' | grep -q .; then
    echo 'Sudah ada konfigurasi atau port terpakai. Integrasikan manual sesuai ONLINE.md.'
    exit 1
  fi
  install -d "$base"
  touch "$base/.installer"
fi
apt-get update
apt-get install -y nginx curl ca-certificates snapd xz-utils
if ! snap list certbot >/dev/null 2>&1; then snap install certbot --classic; fi
/snap/bin/certbot --version
install -d /var/www/ludo-acme "$base/app" "$base/node"
if [[ ! -x "$base/node/bin/node" ]]; then
  (
    cd "$base"
    url=https://nodejs.org/dist/latest-v22.x
    curl -fsS "$url/SHASUMS256.txt" -o SHASUMS256.txt
    file=$(awk -v suffix="linux-$arch.tar.xz" 'index($2,suffix) {print $2;exit}' SHASUMS256.txt)
    [[ -n "$file" ]]
    curl -fsS "$url/$file" -o "$file"
    grep -F "  $file" SHASUMS256.txt | sha256sum -c -
    tar -xf "$file" --strip-components=1 -C "$base/node"
    rm -- "$file"
  )
fi
export PATH="$base/node/bin:$PATH"
install -m644 main.js rooms.js game.js package.json package-lock.json "$base/app/"
(cd "$base/app" && npm ci --omit=dev --ignore-scripts --no-audit --no-fund)
install -m644 deploy/ludo.service /etc/systemd/system/ludo.service
systemctl daemon-reload
systemctl enable ludo
systemctl restart ludo
install -m644 deploy/http.conf /etc/nginx/conf.d/ludo-http.conf
nginx -t
systemctl enable --now nginx
systemctl reload nginx
curl --retry 5 --retry-connrefused -fsS http://127.0.0.1:3030/
install -d /etc/letsencrypt/renewal-hooks/deploy
printf '%s\n' '#!/bin/sh' '/usr/sbin/nginx -t && systemctl reload nginx' > /etc/letsencrypt/renewal-hooks/deploy/ludo-reload
chmod 755 /etc/letsencrypt/renewal-hooks/deploy/ludo-reload
/snap/bin/certbot certonly --non-interactive --agree-tos --email azuriumstudio@gmail.com --preferred-profile shortlived --webroot --webroot-path /var/www/ludo-acme --ip-address "$ip" --cert-name "$ip" --keep-until-expiring
install -m644 deploy/https.conf /etc/nginx/conf.d/ludo-https.conf
nginx -t
systemctl reload nginx
curl --retry 5 --retry-connrefused -fsS --connect-to "$ip:443:127.0.0.1:443" "https://$ip/"
systemctl list-timers --all | grep certbot
echo 'Ludo Games aktif. Uji dari jaringan luar.'
