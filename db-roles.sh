#!/bin/sh
# DCL (2026-12-13): despues de las migraciones, da clave e inicio de sesion al rol de cada servicio (<servicio>_app).
# Los roles y sus permisos los crea cada repo *-db (100-dcl-app-role.sql); aqui solo van las claves, que viven en el .env.
# Corre como el usuario dueno (fumiga). Es idempotente: se ejecuta en cada "docker compose up".
set -eu
export PGPASSWORD="$FUMIGA_DB_PASSWORD"
DB="${FUMIGA_DB_NAME:-fumiga}"

for s in iam customers operations documents billing notifications; do
  var="FUMIGA_DB_PASSWORD_$(echo "$s" | tr 'a-z' 'A-Z')"
  eval "pass=\${$var:-}"
  if [ "${#pass}" -lt 16 ]; then echo "Falta $var en el .env (minimo 16 caracteres)" >&2; exit 1; fi
  psql -q -v ON_ERROR_STOP=1 -h postgres -U fumiga -d "$DB" -v role="${s}_app" -v pass="$pass" <<'SQL'
ALTER ROLE :"role" LOGIN PASSWORD :'pass' CONNECTION LIMIT 30;
SQL
  echo "Rol ${s}_app listo"
done

# Nadie mas que los roles con GRANT CONNECT (y el dueno) entra a la base; nadie crea tablas temporales.
psql -q -v ON_ERROR_STOP=1 -h postgres -U fumiga -d "$DB" -v db="$DB" <<'SQL'
REVOKE CONNECT, TEMPORARY ON DATABASE :"db" FROM PUBLIC;
-- las bases del sistema tambien vienen abiertas a todos por defecto
REVOKE CONNECT, TEMPORARY ON DATABASE postgres FROM PUBLIC;
REVOKE CONNECT, TEMPORARY ON DATABASE template1 FROM PUBLIC;
SQL
echo "DCL aplicado en $DB"
