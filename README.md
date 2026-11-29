# fumiga-plagas-infra

Entorno local de Fumiga Plagas (ADR-004): PostgreSQL, **RabbitMQ** (eventos, ADR-005, consola http://localhost:15672), las migraciones de cada microservicio y el **gateway** (:8080).

**Mailpit** (ADR-007): bandeja de correo de prueba en http://localhost:8025. Todo lo que envía `notifications-service` en desarrollo llega ahí; nada sale a internet. Para producción con Gmail ver `.env.example`.

## Repos que necesita al lado
Clona todos los repos en la misma carpeta:
```
fumiga-plagas/
├── fumiga-plagas-infra            ← este
├── fumiga-plagas-iam-db           fumiga-plagas-iam-service
├── fumiga-plagas-customers-db     fumiga-plagas-customers-service
├── fumiga-plagas-operations-db    fumiga-plagas-operations-service
├── fumiga-plagas-documents-db     fumiga-plagas-documents-service
├── fumiga-plagas-billing-db       fumiga-plagas-billing-service
├── fumiga-plagas-web              fumiga-plagas-mobile
└── fumiga-plagas-contracts        fumiga-plagas-docs
```

## Arrancar todo
```bash
cp .env.example .env                       # y cambia los valores
docker compose up -d postgres rabbitmq gateway
docker compose run --rm liquibase-iam
docker compose run --rm liquibase-customers
docker compose run --rm liquibase-operations
docker compose run --rm liquibase-documents
docker compose run --rm liquibase-billing

# cada servicio en su terminal, con las variables de .env exportadas:
(cd ../fumiga-plagas-iam-service        && mvn -q install -DskipTests && mvn -pl iam-app spring-boot:run)         # :8091
(cd ../fumiga-plagas-customers-service  && mvn -q install -DskipTests && mvn -pl customers-app spring-boot:run)   # :8092
(cd ../fumiga-plagas-operations-service && mvn -q install -DskipTests && mvn -pl operations-app spring-boot:run)  # :8093
(cd ../fumiga-plagas-documents-service  && mvn -q install -DskipTests && mvn -pl documents-app spring-boot:run)   # :8094
(cd ../fumiga-plagas-billing-service    && mvn -q install -DskipTests && mvn -pl billing-app spring-boot:run)     # :8095

(cd ../fumiga-plagas-web && npm install && npm run dev)       # http://localhost:5173
(cd ../fumiga-plagas-mobile && npm install && npx expo start) # http://localhost:8081
```

## Gateway (`gateway/nginx.conf`)
| Prefijo | Servicio |
|---|---|
| `/api/v1/auth`, `users` | iam-service :8091 |
| `/api/v1/customers`, `plans`, `sites`, `stations` | customers-service :8092 |
| `/api/v1/technicians`, `products`, `orders`, `me`, `sync`, `alerts`, `dashboard` | operations-service :8093 |
| `/api/v1/certificates`, `settings`, `public` | documents-service :8094 |
| `/api/v1/invoices`, `billing` | billing-service :8095 |

Un servicio nuevo = un bloque nuevo en `nginx.conf` + su runner `liquibase-<dominio>` en `docker-compose.yml`.

Los usuarios de prueba y su clave de desarrollo están en `fumiga-plagas-iam-db/iam/900-seed-dev.sql`.
