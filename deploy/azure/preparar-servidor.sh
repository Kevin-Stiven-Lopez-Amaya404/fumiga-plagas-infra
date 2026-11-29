#!/usr/bin/env bash
# Prepara una VM Ubuntu 24.04 (Azure u otra nube) para Fumiga Plagas. Correr UNA vez, como usuario normal con sudo:
#   curl -fsSL https://raw.githubusercontent.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-infra/main/deploy/azure/preparar-servidor.sh | bash
set -euo pipefail
OWNER=Kevin-Stiven-Lopez-Amaya404
REPOS="infra contracts iam-db customers-db operations-db documents-db billing-db notifications-db iam-service customers-service operations-service documents-service billing-service notifications-service web"

echo "== Zona horaria Colombia"
sudo timedatectl set-timezone America/Bogota

echo "== Docker (instalador oficial)"
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
fi

echo "== 2 GB de memoria de intercambio (swap): evita que un pico de memoria tumbe un servicio en una VM de 4 GB"
if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

echo "== Firewall: solo SSH, HTTP y HTTPS"
sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw --force enable

echo "== Repos en ~/fumiga"
mkdir -p ~/fumiga && cd ~/fumiga
for r in $REPOS; do
  [ -d "fumiga-plagas-$r" ] || git clone -q "https://github.com/$OWNER/fumiga-plagas-$r.git"
done

echo "== Respaldo diario a las 2:30 a. m."
( crontab -l 2>/dev/null | grep -v respaldo.sh; echo "30 2 * * * $HOME/fumiga/fumiga-plagas-infra/deploy/respaldo.sh >> $HOME/fumiga/respaldo.log 2>&1" ) | crontab -

cp -n ~/fumiga/fumiga-plagas-infra/deploy/.env.prod.example ~/fumiga/fumiga-plagas-infra/deploy/.env
echo
echo "Listo. Ahora:"
echo "  1) Cierra la sesion SSH y vuelve a entrar (para usar docker sin sudo)."
echo "  2) nano ~/fumiga/fumiga-plagas-infra/deploy/.env   y llena los valores."
echo "  3) cd ~/fumiga/fumiga-plagas-infra/deploy && docker compose up -d --build"
