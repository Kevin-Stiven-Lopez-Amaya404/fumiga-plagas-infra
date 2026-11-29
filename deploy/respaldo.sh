#!/usr/bin/env bash
# Respaldo diario: base de datos completa + archivos subidos (fotos, firmas, planos). Guarda los ultimos 14 dias.
# Programarlo en el servidor:  crontab -e  ->  30 2 * * * /ruta/fumiga-plagas-infra/deploy/respaldo.sh
# IMPORTANTE: copiar tambien la carpeta de respaldos FUERA del servidor (otro disco, S3, Google Drive...).
set -euo pipefail
cd "$(dirname "$0")"
DEST=${FUMIGA_BACKUP_DIR:-./respaldos}
STAMP=$(date +%Y%m%d-%H%M)
mkdir -p "$DEST"
docker compose exec -T postgres pg_dump -U fumiga -d fumiga -Fc > "$DEST/fumiga-$STAMP.dump"
for v in files-customers files-operations; do
  docker run --rm -v "fumiga-prod_$v:/data:ro" -v "$(realpath "$DEST"):/out" alpine tar czf "/out/$v-$STAMP.tgz" -C /data .
done
find "$DEST" -type f -mtime +14 -delete
echo "Respaldo listo en $DEST ($STAMP)"
# Restaurar la base:  docker compose exec -T postgres pg_restore -U fumiga -d fumiga --clean < respaldos/fumiga-AAAAMMDD-HHMM.dump
