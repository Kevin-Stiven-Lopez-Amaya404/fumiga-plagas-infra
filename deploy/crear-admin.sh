#!/usr/bin/env bash
# Crea el PRIMER administrador en produccion (la base arranca sin usuarios).
# Uso:  bash crear-admin.sh correo@empresa.co "Nombre Completo"
# Luego esa persona entra a https://<dominio>, pulsa "¿Olvidaste tu clave?" y recibe la invitacion para crear su clave.
set -euo pipefail
EMAIL=$(echo "${1:?Falta el correo}" | tr '[:upper:]' '[:lower:]')
NAME=${2:?Falta el nombre completo}
cd "$(dirname "$0")"
docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U fumiga -d fumiga \
  -v email="$EMAIL" -v name="$NAME" <<'SQL'
INSERT INTO iam.app_user (id, email, password_hash, full_name, role, status)
VALUES (gen_random_uuid(), :'email', NULL, :'name', 'admin', 'invited')
ON CONFLICT (email) DO NOTHING;
SQL
echo "Listo. $EMAIL debe abrir la web y usar \"¿Olvidaste tu clave?\" para recibir la invitacion."
