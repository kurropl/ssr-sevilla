# Sprint 1 Completado — SSR-Sevilla

Fecha: 2026-05-08

## Infraestructura desplegada

| Componente | URL / ID |
|---|---|
| Worker (API) | https://ssr-sevilla-api.saesevilla.workers.dev |
| Base de datos D1 | `a7459d08-aa73-41b8-bb06-f48d76ef5ae1` |
| Frontend (healthcheck) | https://kurropl.github.io/ssr-sevilla/frontend/tecnicos/ |
| Repositorio | https://github.com/kurropl/ssr-sevilla |
| Cuenta Cloudflare | kurropl@gmail.com |

## Resultado de los 5 tests automaticos

| Test | Endpoint | Estado |
|---|---|---|
| 1 | `GET /` | PASS |
| 2 | `GET /health` | PASS — DB conectada, 10 servicios |
| 3 | `GET /api/servicios` | PASS — 10 servicios activos |
| 4 | `GET /api/buscar?q=smartphone` | PASS — 12C encontrado, capa: etiqueta |
| 5 | `GET /api/servicios/12C` | PASS — 8 etiquetas vinculadas |

## Estado de la base de datos

| Tabla | Registros |
|---|---|
| itinerarios | 5 |
| servicios | 10 |
| etiquetas | 41 |
| servicio_etiqueta | 38 |
| oficinas_sae | 5 |
| entidades | 5 |
| contactos | 5 |
| recursos | 5 |

## Comandos clave

```powershell
# Desarrollo local
cd worker
npx wrangler dev

# Desplegar cambios al Worker
npx wrangler deploy

# Recargar datos en local
npx wrangler d1 execute ssr-sevilla-db --local --file=..\seed\seed-data.sql

# Recargar datos en remoto
npx wrangler d1 execute ssr-sevilla-db --remote --file=..\seed\seed-data.sql

# Actualizar frontend en GitHub Pages
git add .
git commit -m "descripcion del cambio"
git push
```

## Sprint 2 — Que viene

- CRUD completo de entidades: crear, editar, dar de baja
- CRUD completo de recursos: crear, editar, vincular a servicios
- CRUD de contactos por entidad
- Endpoints: POST/PUT/DELETE /api/entidades, /api/recursos, /api/contactos
- Validacion de estado de entidad en cada operacion
- Paginacion en GET /api/servicios y GET /api/etiquetas
