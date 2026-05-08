# SSR-Sevilla — Sistema Satelite de Recursos

Sistema web open-source y zero-cost para la oficina provincial de empleo de Sevilla del Servicio Andaluz de Empleo (SAE).

## Para que sirve

Complementa al sistema troncal SILA ayudando a los tecnicos de orientacion laboral a:

1. **Buscar el codigo SILA correcto** a partir de palabras clave de la atencion (ej: "smartphone" → Servicio 12C "Diagnostico de competencias digitales")
2. **Gestionar recursos formativos** de entidades externas (ayuntamientos, academias, asociaciones) sin pasar por Word/Excel

## Stack tecnologico

| Componente | Tecnologia | Coste |
|---|---|---|
| Frontend | GitHub Pages | 0 € |
| API | Cloudflare Workers | 0 € (100k req/dia gratis) |
| Base de datos | Cloudflare D1 (SQLite) | 0 € (5 GB gratis) |
| CI/CD | GitHub Actions | 0 € |
| Email | Resend | 0 € (3k emails/mes gratis) |
| **Total** | | **0 €/mes** |

## Estructura del repositorio

```
ssr-sevilla/
├── worker/          # API Cloudflare Workers (TypeScript + Hono.js)
│   ├── src/index.ts
│   ├── wrangler.toml
│   └── package.json
├── frontend/
│   ├── tecnicos/    # App de busqueda para tecnicos SAE
│   ├── entidad/     # Portal de actualizacion para entidades externas
│   └── coordinador/ # Panel de coordinacion y validacion
├── seed/
│   ├── schema.sql   # Esquema completo de la base de datos
│   └── seed-data.sql # Datos iniciales (servicios, etiquetas, entidades)
├── docs/
│   ├── SPRINT-1-SETUP.md  # Guia de despliegue inicial
│   └── ADR.md             # Architecture Decision Records
└── .github/workflows/     # Automatizaciones (Sprint 3+)
```

## Estado actual

**Sprint 1 — Setup inicial** (completo)
- Esquema de base de datos completo
- API basica con busqueda FTS5
- Pagina de healthcheck para validacion
- Guia de despliegue paso a paso

**Proximos sprints:**
- Sprint 2: CRUD completo de entidades y recursos
- Sprint 3: Portal de entidades con token UUID
- Sprint 4: Sistema de avisos y notificaciones por email

## Desarrollo local

```bash
# Requisitos: Node 20+, npm, wrangler

cd worker
npm install
npm run dev
# API disponible en http://localhost:8787
```

## Despliegue

```bash
cd worker
npm run deploy
```

## Licencia

MIT — libre uso, modificacion y distribucion.
