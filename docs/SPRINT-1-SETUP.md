# Sprint 1 — Guia de Setup y Despliegue

## Prerequisitos

Verifica que tienes instalado:

```bash
node --version   # debe ser 20 o superior
npm --version    # cualquier version reciente
git --version
sqlite3 --version
```

Si Node es menor de 20, descarga la LTS desde https://nodejs.org

---

## Paso 1: Validar el esquema SQL en local

Antes de tocar Cloudflare, prueba que el SQL funciona en SQLite local:

```bash
# Linux/Mac
sqlite3 /tmp/ssr-test.db < seed/schema.sql
sqlite3 /tmp/ssr-test.db < seed/seed-data.sql
sqlite3 -header -column /tmp/ssr-test.db "
  SELECT 'servicios', COUNT(*) FROM servicios
  UNION ALL SELECT 'etiquetas', COUNT(*) FROM etiquetas
  UNION ALL SELECT 'entidades', COUNT(*) FROM entidades;"
```

```powershell
# Windows (PowerShell)
sqlite3 $env:TEMP\ssr-test.db < seed\schema.sql
sqlite3 $env:TEMP\ssr-test.db < seed\seed-data.sql
sqlite3 -header $env:TEMP\ssr-test.db "SELECT 'servicios', COUNT(*) FROM servicios UNION ALL SELECT 'etiquetas', COUNT(*) FROM etiquetas;"
```

Resultados esperados: servicios=10, etiquetas=41, entidades=5.

Test critico del buscador FTS5:

```bash
sqlite3 -header /tmp/ssr-test.db "
  SELECT s.codigo_sila, s.nombre
  FROM servicios_fts
  JOIN servicios s ON s.id = servicios_fts.rowid
  WHERE servicios_fts MATCH 'smartphone';"
```

Debe devolver el servicio **12C**.

---

## Paso 2: Cuenta de Cloudflare

**IMPORTANTE**: usa tu correo personal, NO el institucional @juntadeandalucia.es.
Usar el correo corporativo puede generar problemas administrativos si cambia tu puesto.

1. Ve a https://dash.cloudflare.com/sign-up
2. Crea la cuenta con correo personal
3. NO necesitas anadir tarjeta de credito
4. Verifica el email

---

## Paso 3: Login con Wrangler

```bash
cd worker
npm install
npx wrangler login
```

Esto abre el navegador. Autoriza el acceso. Verifica:

```bash
npx wrangler whoami
```

Debe mostrar tu email de Cloudflare.

---

## Paso 4: Crear la base de datos D1

```bash
npx wrangler d1 create ssr-sevilla-db
```

La salida incluye un bloque como este:

```toml
[[d1_databases]]
binding = "DB"
database_name = "ssr-sevilla-db"
database_id = "abc123-def456-..."  # <-- COPIA ESTE ID
```

Reemplaza `REPLACE_AFTER_CREATE` en `worker/wrangler.toml` con el ID real:

```bash
# Linux/Mac
sed -i 's/REPLACE_AFTER_CREATE/TU_DATABASE_ID/' wrangler.toml

# Windows (PowerShell)
(Get-Content wrangler.toml) -replace 'REPLACE_AFTER_CREATE', 'TU_DATABASE_ID' | Set-Content wrangler.toml
```

Verifica:

```bash
cat wrangler.toml | grep database_id
```

---

## Paso 5: Cargar esquema y datos

```bash
# En local (miniflare)
npm run db:schema:local
npm run db:seed:local

# Verificar
npx wrangler d1 execute ssr-sevilla-db --local --command="SELECT COUNT(*) AS n FROM servicios;"
# Debe devolver 10
```

```bash
# En remoto (Cloudflare real)
npm run db:schema:remote
npm run db:seed:remote

# Verificar
npx wrangler d1 execute ssr-sevilla-db --remote --command="SELECT COUNT(*) AS n FROM servicios;"
```

---

## Paso 6: Probar el Worker en local

```bash
npm run dev
```

En otra terminal:

```bash
curl http://localhost:8787/health
curl "http://localhost:8787/api/buscar?q=smartphone"
# El segundo debe devolver el servicio 12C
```

Detener con Ctrl+C.

---

## Paso 7: Desplegar a produccion

```bash
npm run deploy
```

Captura la URL que devuelve (ej: `https://ssr-sevilla-api.USUARIO.workers.dev`).

Valida:

```bash
curl https://ssr-sevilla-api.USUARIO.workers.dev/health
```

---

## Paso 8: Activar GitHub Pages

1. Crea repositorio `ssr-sevilla` en GitHub
2. Sube el codigo:

```bash
git init
git add .
git commit -m "Sprint 1: scaffolding inicial"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/ssr-sevilla.git
git push -u origin main
```

3. En GitHub: **Settings > Pages > Source: Deploy from branch > Branch: main > / (root)**
4. Espera 2-3 minutos. Tu frontend estara en:
   `https://TU_USUARIO.github.io/ssr-sevilla/frontend/tecnicos/`

---

## Paso 9: Validar con el healthcheck

1. Abre `https://TU_USUARIO.github.io/ssr-sevilla/frontend/tecnicos/`
2. Cambia la URL del Worker a la URL de produccion
3. Pulsa **Ejecutar tests**
4. Los 5 tests deben ponerse en verde

---

## Checklist de fin de Sprint 1

- [ ] `node --version` >= 20
- [ ] Schema SQL carga sin errores
- [ ] Seed carga: 10 servicios, 41 etiquetas, 5 entidades
- [ ] FTS5 devuelve 12C al buscar "smartphone"
- [ ] Cuenta Cloudflare creada con correo personal
- [ ] `wrangler whoami` muestra tu email
- [ ] D1 creada y database_id en wrangler.toml actualizado
- [ ] Schema y seed cargados en local Y en remoto
- [ ] `npm run dev` funciona y el healthcheck local pasa
- [ ] `npm run deploy` exitoso
- [ ] GitHub Pages activo
- [ ] 5/5 tests del healthcheck en verde (produccion)

---

## Problemas comunes

**"Wrangler couldn't find your D1 database"**
→ El `database_id` en wrangler.toml no es correcto. Ejecuta `npx wrangler d1 list` y corrige.

**"D1_ERROR: SQLITE_CONSTRAINT"**
→ El seed se ejecuto dos veces. Normal en re-ejecuciones, no es bloqueante.

**CORS error en el navegador**
→ La URL del Worker no matchea las regex de ALLOWED_ORIGINS. Verifica que la URL de GitHub Pages empieza por `https://` y termina en `.github.io`.

**"Failed to fetch" en el healthcheck**
→ La URL del Worker tiene un typo o el Worker no esta desplegado.

**El test 4 (smartphone → 12C) falla en produccion pero pasa en local**
→ La BD remota no tiene datos. Ejecuta `npm run db:seed:remote`.
