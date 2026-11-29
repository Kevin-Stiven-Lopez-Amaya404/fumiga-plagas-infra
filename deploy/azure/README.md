# Publicar en Azure con créditos de estudiante (Azure for Students)

Resultado: una máquina virtual Ubuntu con todo Fumiga Plagas, HTTPS automático y respaldo diario (ADR-008).
Costo estimado: **B2s (2 vCPU, 4 GB) ≈ USD 30–35/mes** → los USD 100 de crédito alcanzan ~3 meses. Verifica en https://azure.microsoft.com/pricing/calculator/

## 1. Crear la máquina virtual (portal.azure.com) — lo haces tú
1. **Crear un recurso → Máquina virtual**.
2. Suscripción: **Azure for Students**. Grupo de recursos: nuevo, `fumiga-prod`.
3. Nombre: `fumiga-prod`. Región: **East US** (o la más cercana que el portal te permita; la suscripción de estudiante limita algunas).
4. Imagen: **Ubuntu Server 24.04 LTS (x64)**. Tamaño: **B2s** (si no aparece, B2as_v2 o B2ls_v2 con 4 GB+).
5. Autenticación: **Clave pública SSH** (descarga el `.pem` y guárdalo bien; sin él no entras). Usuario: `fumiga`.
6. Puertos de entrada: marca **SSH (22), HTTP (80), HTTPS (443)**.
7. Disco: **SSD estándar, 64 GB**.
8. Pestaña *Administración*: **apagado automático: DESACTIVADO** (es producción).
9. **Revisar y crear**. Al terminar, copia la **IP pública** y en *Configuración → Dirección IP* ponla como **Estática**.

> Restringe el puerto 22 a tu IP: *Redes → regla SSH → Origen: Mi dirección IP*.

## 2. Dominio
En tu proveedor de dominio crea un registro **A**: `app` → IP pública de la VM (p. ej. `app.fumigaplagas.co`). Espera a que resuelva: `nslookup app.fumigaplagas.co`.

> Sin dominio aún: Azure da uno gratis. VM → *Configuración → DNS name* → `fumigaplagas` ⇒ `fumigaplagas.eastus.cloudapp.azure.com`. Sirve para Caddy/HTTPS.

## 3. Preparar el servidor (una vez)
```bash
ssh -i fumiga-prod_key.pem fumiga@<IP>
curl -fsSL https://raw.githubusercontent.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-infra/main/deploy/azure/preparar-servidor.sh | bash
exit            # y vuelve a entrar con ssh
```
Instala Docker, 2 GB de swap, firewall (22/80/443), clona los repos y programa el respaldo diario.

## 4. Configurar y arrancar
```bash
cd ~/fumiga/fumiga-plagas-infra/deploy
nano .env        # dominio, secretos (openssl rand -base64 48) y contraseña de aplicación de Gmail
# En 4 GB se construye de a una imagen para no quedarse sin memoria (~15 min la primera vez):
for s in iam customers operations documents billing notifications web; do docker compose build $s; done
docker compose up -d
docker compose ps        # todo en "running"; las liquibase-* en "exited (0)"
```
Abre `https://<dominio>`.

## 5. Primer administrador
```bash
bash crear-admin.sh tu-correo@empresa.co "Nombre Apellido"
```
En la web: **¿Olvidaste tu clave?** con ese correo → llega la invitación → creas tu clave.

## 6. Día a día
- Actualizar: `for d in ~/fumiga/fumiga-plagas-*; do git -C $d pull --ff-only; done && docker compose up -d --build`
- Logs: `docker compose logs -f --tail 100 operations`
- Respaldos en `deploy/respaldos/`: **descárgalos** de vez en cuando (`scp -i ... fumiga@<IP>:~/fumiga/fumiga-plagas-infra/deploy/respaldos/* .`).
- Créditos: revísalos en https://www.microsoftazuresponsorships.com/ — si se agotan, Azure **detiene** la VM. Antes de eso, sube a un plan de pago o múdate (copiar respaldos a otro servidor, ~30 min).
- Más clientes/lento: VM → *Tamaño* → **B2ms (8 GB)** y en `.env` `FUMIGA_JAVA_OPTS=-Xmx700m`.
