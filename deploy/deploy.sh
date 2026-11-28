#!/bin/bash
# Dijalankan otomatis di server setiap ada perubahan di GitHub (cron unl-sync, tiap 5 menit).
set -e
cp /opt/unl-web/deploy/nginx-unl.conf /etc/nginx/sites-available/unl
ln -sf /etc/nginx/sites-available/unl /etc/nginx/sites-enabled/unl
rm -f /etc/nginx/sites-enabled/default
D="-d umrohnextlevel.com -d www.umrohnextlevel.com"
if [ -d /etc/letsencrypt/live/umrohnextlevel.com ]; then
  # sertifikat sudah ada: pasang lagi ke config nginx yang baru disalin
  certbot install --nginx -n --redirect --cert-name umrohnextlevel.com $D || true
else
  # HTTPS pertama kali: hanya dicoba kalau DNS domain sudah mengarah ke server ini
  MYIP=$(curl -s https://api.ipify.org || true)
  DNSIP=$(getent ahostsv4 umrohnextlevel.com | awk 'NR==1{print $1}')
  nginx -t && systemctl reload nginx
  if [ -n "$MYIP" ] && [ "$MYIP" = "$DNSIP" ]; then
    certbot --nginx -n --agree-tos -m ilmizainal1499@gmail.com --redirect $D || true
  fi
fi
nginx -t && systemctl reload nginx
