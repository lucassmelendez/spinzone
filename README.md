# SpinZone

Tienda en línea de artículos de tenis de mesa. Tres servicios sobre PostgreSQL:

| Servicio | Tecnología | Puerto |
| --- | --- | --- |
| `spinzone-web` | Next.js | 4322 (host) → 3000 |
| `spinzone-api` | Express (productos, autenticación, Webpay, dólar observado) | solo red interna (3001) |
| `spinzone-gestion-api` | FastAPI (clientes, empleados, pedidos) | solo red interna (8000) |
| `spinzone-db` | PostgreSQL 16 | solo red interna |

## Levantar con Docker Compose

```bash
cp .env.example .env      # ajusta POSTGRES_PASSWORD y JWT_SECRET
docker compose up -d --build
```

Abre http://localhost:4322. Es el único puerto publicado: el navegador solo habla
con la web, que reenvía `/api/*` a `spinzone-api` y `/gestion/*` a
`spinzone-gestion-api` por la red privada de Docker. Las APIs y la base de datos
no son accesibles desde fuera.

En el **primer arranque** (volumen vacío) la base de datos ejecuta `db/init.sql`
(esquema) y `db/seed.sql` (datos de demostración). Para volver a sembrar desde cero:

```bash
docker compose down -v && docker compose up -d --build
```

## Datos de demostración

17 productos en las 6 categorías (cada id coincide con su foto), 3 pedidos de ejemplo y estas cuentas
(solo para desarrollo local; las contraseñas se guardan en texto plano):

| Rol | Correo | Contraseña |
| --- | --- | --- |
| Administrador | admin@spinzone.cl | admin123 |
| Vendedor | vendedor@spinzone.cl | vendedor123 |
| Bodeguero | bodega@spinzone.cl | bodega123 |
| Contador | contabilidad@spinzone.cl | conta123 |
| Cliente | cliente@spinzone.cl | cliente123 |
| Cliente VIP | vip@spinzone.cl | vip12345 |

## Variables de entorno

Ver `.env.example`. `NEXT_PUBLIC_API_URL` y `NEXT_PUBLIC_FASTAPI_URL` son las URLs
que usa el **navegador** y se incorporan al build del frontend: si cambias
alguna, reconstruye con `docker compose up -d --build spinzone-web`.

Sin credenciales de Webpay, el backend usa las de integración de Transbank.
