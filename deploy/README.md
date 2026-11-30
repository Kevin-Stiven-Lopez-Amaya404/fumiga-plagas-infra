# Publicar Fumiga Plagas (producción)

Ver [ADR-008](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-docs/blob/main/05-architecture/decisions/ADR-008-despliegue-portable.md). Sirve para cualquier servidor Linux con Docker (recomendado: 2 vCPU, 4 GB RAM, 40 GB disco, Ubuntu 24.04).

> **Azure (créditos de estudiante):** guía paso a paso en [azure/README.md](azure/README.md).

## 1. Una sola vez
1. Comprar/usar un dominio y crear un registro **A** (p. ej. `app.fumigaplagas.co`) apuntando a la IP del servidor.
2. En el servidor: instalar Docker y clonar **todos** los repos `fumiga-plagas-*` en la misma carpeta.
3. `cd fumiga-plagas-infra/deploy && cp .env.prod.example .env` y llenar cada valor (secretos con `openssl rand -base64 48`; contraseña de aplicación de Gmail).
4. `docker compose up -d --build` (la primera vez tarda ~10 min).
5. `bash crear-admin.sh correo@empresa.co "Nombre Apellido"` y esa persona usa **"¿Olvidaste tu clave?"** en `https://<dominio>` para activar su cuenta.
6. Respaldos: `crontab -e` → `CRON_TZ=America/Bogota` y `30 2 * * * /ruta/fumiga-plagas-infra/deploy/respaldo.sh`. Copia fuera del servidor: en un PC Windows correr `deploy\programar-traer-respaldos.ps1` (descarga diaria a `S:\Respaldos-Fumiplagas`, guarda 30 días).
7. App móvil: compilar con `EXPO_PUBLIC_API_URL=https://<dominio>`.

## 2. Actualizar
```bash
for d in ../../fumiga-plagas-*; do git -C $d pull --ff-only; done
docker compose up -d --build     # aplica migraciones nuevas y reinicia lo que cambió
```

## 3. Revisar
- `docker compose ps` · `docker compose logs -f iam` · correos enviados/fallidos: tabla `notifications.email_log`.
