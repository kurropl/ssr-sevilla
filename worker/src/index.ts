import { Hono } from 'hono'

type Bindings = {
  DB: D1Database
  ENVIRONMENT: string
  ALLOWED_ORIGINS: string
}

type EntityRow = {
  id: number
  nombre: string
  tipo: string
  municipio: string
  email: string | null
  telefono: string | null
  web: string | null
  estado: string
  token: string
  oficina_responsable_id: number | null
  notas_internas: string | null
}

const app = new Hono<{ Bindings: Bindings }>()

// CORS
app.use('*', async (c, next) => {
  const origin = c.req.header('Origin') ?? ''
  const patterns = (c.env.ALLOWED_ORIGINS ?? '').split(',')
  const allowed = patterns.some(p => new RegExp(p.trim()).test(origin))
  if (allowed) {
    c.header('Access-Control-Allow-Origin', origin)
    c.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
    c.header('Access-Control-Allow-Headers', 'Content-Type, X-Entity-Token')
  }
  if (c.req.method === 'OPTIONS') return new Response(null, { status: 204 })
  await next()
})

// Helper: validar token de entidad
async function getEntityByToken(db: D1Database, token: string): Promise<EntityRow | null> {
  if (!token) return null
  return db.prepare('SELECT * FROM entidades WHERE token = ? AND estado != ?')
    .bind(token, 'Bloqueado')
    .first<EntityRow>()
}

// ─── Info y salud ─────────────────────────────────────────────────────────────

app.get('/', c => c.json({
  name: 'SSR-Sevilla API',
  version: '0.2.0',
  status: 'ok',
  environment: c.env.ENVIRONMENT,
  timestamp: new Date().toISOString(),
}))

app.get('/health', async c => {
  const result = await c.env.DB.prepare('SELECT COUNT(*) AS total FROM servicios').first<{ total: number }>()
  return c.json({ status: 'ok', db: 'connected', servicios: result?.total ?? 0 })
})

// ─── Servicios (lectura pública) ──────────────────────────────────────────────

app.get('/api/servicios', async c => {
  const rows = await c.env.DB.prepare(`
    SELECT s.id, s.codigo_sila, s.nombre, s.tipo, s.definicion, s.cuando_mecanizar,
           i.nombre AS itinerario
    FROM servicios s
    LEFT JOIN itinerarios i ON i.id = s.itinerario_id
    WHERE s.activo = 1 ORDER BY s.codigo_sila
  `).all()
  return c.json(rows.results)
})

app.get('/api/servicios/:codigo', async c => {
  const codigo = c.req.param('codigo').toUpperCase()
  const servicio = await c.env.DB.prepare(`
    SELECT s.*, i.nombre AS itinerario
    FROM servicios s LEFT JOIN itinerarios i ON i.id = s.itinerario_id
    WHERE s.codigo_sila = ?
  `).bind(codigo).first()
  if (!servicio) return c.json({ error: 'Servicio no encontrado' }, 404)

  const etiquetas = await c.env.DB.prepare(`
    SELECT e.termino, e.categoria, e.sinonimos FROM etiquetas e
    JOIN servicio_etiqueta se ON se.etiqueta_id = e.id WHERE se.servicio_id = ?
  `).bind((servicio as { id: number }).id).all()

  const recursos = await c.env.DB.prepare(`
    SELECT r.id, r.nombre, r.tipo, r.modalidad, r.duracion_horas, r.gratuito,
           r.fecha_inicio, r.fecha_fin, r.enlace_externo, r.descripcion,
           en.nombre AS entidad
    FROM recursos r JOIN recurso_servicio rs ON rs.recurso_id = r.id
    LEFT JOIN entidades en ON en.id = r.entidad_id
    WHERE rs.servicio_id = ? AND r.activo = 1
  `).bind((servicio as { id: number }).id).all()

  return c.json({ ...servicio, etiquetas: etiquetas.results, recursos: recursos.results })
})

// ─── Búsqueda ─────────────────────────────────────────────────────────────────

app.get('/api/buscar', async c => {
  const q = (c.req.query('q') ?? '').trim().toLowerCase()
  const tecnico = c.req.query('tecnico') ?? 'anonimo'
  const inicio = Date.now()
  if (!q) return c.json({ resultados: [], mensaje: 'Consulta vacia' })

  let resultados = await c.env.DB.prepare(`
    SELECT DISTINCT s.id, s.codigo_sila, s.nombre, s.tipo, s.definicion,
                    s.cuando_mecanizar, i.nombre AS itinerario, 'etiqueta' AS capa_resolucion
    FROM servicios s JOIN itinerarios i ON i.id = s.itinerario_id
    JOIN servicio_etiqueta se ON se.servicio_id = s.id
    JOIN etiquetas e ON e.id = se.etiqueta_id
    WHERE s.activo = 1 AND (LOWER(e.termino) = ? OR LOWER(e.sinonimos) LIKE '%' || ? || '%')
    ORDER BY s.codigo_sila
  `).bind(q, q).all()

  let capa = 'etiqueta'
  if (resultados.results.length === 0) {
    capa = 'fts'
    const termino = q.split(' ').map(w => `"${w}"`).join(' ')
    resultados = await c.env.DB.prepare(`
      SELECT s.id, s.codigo_sila, s.nombre, s.tipo, s.definicion,
             s.cuando_mecanizar, i.nombre AS itinerario, 'fts' AS capa_resolucion
      FROM servicios_fts JOIN servicios s ON s.id = servicios_fts.rowid
      JOIN itinerarios i ON i.id = s.itinerario_id
      WHERE servicios_fts MATCH ? AND s.activo = 1 ORDER BY rank
    `).bind(termino).all()
  }
  if (resultados.results.length === 0) capa = 'ninguna'

  const duracion = Date.now() - inicio
  c.executionCtx.waitUntil(
    c.env.DB.prepare(`
      INSERT INTO busquedas_log (tecnico_email, consulta, capa_resolucion, num_resultados, duracion_ms)
      VALUES (?, ?, ?, ?, ?)
    `).bind(tecnico, q, capa, resultados.results.length, duracion).run()
  )

  return c.json({ consulta: q, capa_resolucion: capa, num_resultados: resultados.results.length, resultados: resultados.results })
})

// ─── Itinerarios y etiquetas ──────────────────────────────────────────────────

app.get('/api/itinerarios', async c => {
  const rows = await c.env.DB.prepare(`
    SELECT i.id, i.nombre, i.descripcion, COUNT(s.id) AS num_servicios
    FROM itinerarios i LEFT JOIN servicios s ON s.itinerario_id = i.id AND s.activo = 1
    WHERE i.activo = 1 GROUP BY i.id ORDER BY i.nombre
  `).all()
  return c.json(rows.results)
})

app.get('/api/etiquetas', async c => {
  const categoria = c.req.query('categoria')
  const base = `SELECT e.id, e.termino, e.categoria, e.sinonimos,
    COUNT(se.servicio_id) AS num_servicios FROM etiquetas e
    LEFT JOIN servicio_etiqueta se ON se.etiqueta_id = e.id`
  const rows = categoria
    ? await c.env.DB.prepare(`${base} WHERE e.categoria = ? GROUP BY e.id ORDER BY e.termino`).bind(categoria).all()
    : await c.env.DB.prepare(`${base} GROUP BY e.id ORDER BY e.categoria, e.termino`).all()
  return c.json(rows.results)
})

// ─── Portal de entidades (autenticación por token) ────────────────────────────

// GET /api/entidad — info de la entidad autenticada
app.get('/api/entidad', async c => {
  const token = c.req.header('X-Entity-Token') ?? c.req.query('token') ?? ''
  const entidad = await getEntityByToken(c.env.DB, token)
  if (!entidad) return c.json({ error: 'Token invalido o entidad bloqueada' }, 401)

  const contactos = await c.env.DB.prepare(
    'SELECT id, nombre, cargo, email, telefono, es_principal FROM contactos WHERE entidad_id = ? ORDER BY es_principal DESC'
  ).bind(entidad.id).all()

  return c.json({ ...entidad, token: undefined, contactos: contactos.results })
})

// GET /api/entidad/recursos — recursos de la entidad autenticada
app.get('/api/entidad/recursos', async c => {
  const token = c.req.header('X-Entity-Token') ?? c.req.query('token') ?? ''
  const entidad = await getEntityByToken(c.env.DB, token)
  if (!entidad) return c.json({ error: 'Token invalido' }, 401)

  const rows = await c.env.DB.prepare(`
    SELECT r.*, GROUP_CONCAT(s.codigo_sila || ' ' || s.nombre, ' | ') AS servicios_vinculados
    FROM recursos r
    LEFT JOIN recurso_servicio rs ON rs.recurso_id = r.id
    LEFT JOIN servicios s ON s.id = rs.servicio_id
    WHERE r.entidad_id = ? GROUP BY r.id ORDER BY r.created_at DESC
  `).bind(entidad.id).all()

  return c.json(rows.results)
})

// POST /api/entidad/recursos — crear recurso
app.post('/api/entidad/recursos', async c => {
  const token = c.req.header('X-Entity-Token') ?? c.req.query('token') ?? ''
  const entidad = await getEntityByToken(c.env.DB, token)
  if (!entidad) return c.json({ error: 'Token invalido' }, 401)

  const body = await c.req.json<{
    nombre: string; descripcion?: string; modalidad?: string
    duracion_horas?: number; gratuito?: number; plazas?: number
    fecha_inicio?: string; fecha_fin?: string; enlace_externo?: string
    servicios_ids?: number[]
  }>()

  if (!body.nombre?.trim()) return c.json({ error: 'El nombre es obligatorio' }, 400)

  const result = await c.env.DB.prepare(`
    INSERT INTO recursos (nombre, tipo, entidad_id, descripcion, modalidad,
      duracion_horas, gratuito, plazas, fecha_inicio, fecha_fin, enlace_externo)
    VALUES (?, 'Externo', ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(
    body.nombre, entidad.id,
    body.descripcion ?? null, body.modalidad ?? 'Sin_modalidad',
    body.duracion_horas ?? null, body.gratuito ?? 1,
    body.plazas ?? null, body.fecha_inicio ?? null,
    body.fecha_fin ?? null, body.enlace_externo ?? null
  ).run()

  const newId = result.meta.last_row_id

  // Vincular servicios si se proporcionan
  if (body.servicios_ids?.length) {
    for (const sid of body.servicios_ids) {
      await c.env.DB.prepare('INSERT OR IGNORE INTO recurso_servicio (recurso_id, servicio_id) VALUES (?, ?)')
        .bind(newId, sid).run()
    }
  }

  // Guardar en historial
  await c.env.DB.prepare(`
    INSERT INTO recursos_historial (recurso_id, snapshot_json, autor_email, autor_tipo, accion)
    VALUES (?, ?, ?, 'Entidad', 'crear')
  `).bind(newId, JSON.stringify(body), entidad.email ?? 'desconocido').run()

  return c.json({ id: newId, mensaje: 'Recurso creado correctamente' }, 201)
})

// PUT /api/entidad/recursos/:id — actualizar recurso
app.put('/api/entidad/recursos/:id', async c => {
  const token = c.req.header('X-Entity-Token') ?? c.req.query('token') ?? ''
  const entidad = await getEntityByToken(c.env.DB, token)
  if (!entidad) return c.json({ error: 'Token invalido' }, 401)

  const id = Number(c.req.param('id'))
  const recurso = await c.env.DB.prepare('SELECT * FROM recursos WHERE id = ? AND entidad_id = ?')
    .bind(id, entidad.id).first()
  if (!recurso) return c.json({ error: 'Recurso no encontrado o no pertenece a esta entidad' }, 404)

  const body = await c.req.json<{
    nombre?: string; descripcion?: string; modalidad?: string
    duracion_horas?: number; gratuito?: number; plazas?: number
    fecha_inicio?: string; fecha_fin?: string; enlace_externo?: string
  }>()

  await c.env.DB.prepare(`
    UPDATE recursos SET
      nombre = COALESCE(?, nombre), descripcion = COALESCE(?, descripcion),
      modalidad = COALESCE(?, modalidad), duracion_horas = COALESCE(?, duracion_horas),
      gratuito = COALESCE(?, gratuito), plazas = COALESCE(?, plazas),
      fecha_inicio = COALESCE(?, fecha_inicio), fecha_fin = COALESCE(?, fecha_fin),
      enlace_externo = COALESCE(?, enlace_externo),
      updated_at = datetime('now', 'localtime')
    WHERE id = ?
  `).bind(
    body.nombre ?? null, body.descripcion ?? null, body.modalidad ?? null,
    body.duracion_horas ?? null, body.gratuito ?? null, body.plazas ?? null,
    body.fecha_inicio ?? null, body.fecha_fin ?? null, body.enlace_externo ?? null, id
  ).run()

  await c.env.DB.prepare(`
    INSERT INTO recursos_historial (recurso_id, snapshot_json, autor_email, autor_tipo, accion)
    VALUES (?, ?, ?, 'Entidad', 'editar')
  `).bind(id, JSON.stringify(body), entidad.email ?? 'desconocido').run()

  return c.json({ mensaje: 'Recurso actualizado' })
})

// POST /api/entidad/recursos/:id/baja — dar de baja recurso
app.post('/api/entidad/recursos/:id/baja', async c => {
  const token = c.req.header('X-Entity-Token') ?? c.req.query('token') ?? ''
  const entidad = await getEntityByToken(c.env.DB, token)
  if (!entidad) return c.json({ error: 'Token invalido' }, 401)

  const id = Number(c.req.param('id'))
  const recurso = await c.env.DB.prepare('SELECT id FROM recursos WHERE id = ? AND entidad_id = ?')
    .bind(id, entidad.id).first()
  if (!recurso) return c.json({ error: 'Recurso no encontrado' }, 404)

  await c.env.DB.prepare("UPDATE recursos SET activo = 0, updated_at = datetime('now', 'localtime') WHERE id = ?")
    .bind(id).run()

  return c.json({ mensaje: 'Recurso dado de baja' })
})

// ─── Panel coordinador ────────────────────────────────────────────────────────

// GET /api/coordinador/stats — estadísticas globales
app.get('/api/coordinador/stats', async c => {
  const [servicios, etiquetas, entidades, recursos, busquedas] = await Promise.all([
    c.env.DB.prepare('SELECT COUNT(*) AS n FROM servicios WHERE activo = 1').first<{ n: number }>(),
    c.env.DB.prepare('SELECT COUNT(*) AS n FROM etiquetas').first<{ n: number }>(),
    c.env.DB.prepare('SELECT COUNT(*) AS n FROM entidades').first<{ n: number }>(),
    c.env.DB.prepare('SELECT COUNT(*) AS n FROM recursos WHERE activo = 1').first<{ n: number }>(),
    c.env.DB.prepare("SELECT COUNT(*) AS n FROM busquedas_log WHERE timestamp >= datetime('now', '-7 days', 'localtime')").first<{ n: number }>(),
  ])
  const pendientes = await c.env.DB.prepare(
    "SELECT COUNT(*) AS n FROM entidades WHERE estado IN ('Pendiente_alta','Pendiente_revision')"
  ).first<{ n: number }>()

  return c.json({
    servicios: servicios?.n ?? 0,
    etiquetas: etiquetas?.n ?? 0,
    entidades: entidades?.n ?? 0,
    entidades_pendientes: pendientes?.n ?? 0,
    recursos: recursos?.n ?? 0,
    busquedas_7dias: busquedas?.n ?? 0,
  })
})

// GET /api/coordinador/entidades — lista todas las entidades con sus recursos
app.get('/api/coordinador/entidades', async c => {
  const rows = await c.env.DB.prepare(`
    SELECT e.id, e.nombre, e.tipo, e.municipio, e.email, e.estado,
           e.fecha_ultima_actualizacion, e.created_at,
           o.nombre AS oficina,
           COUNT(r.id) AS num_recursos
    FROM entidades e
    LEFT JOIN oficinas_sae o ON o.id = e.oficina_responsable_id
    LEFT JOIN recursos r ON r.entidad_id = e.id AND r.activo = 1
    GROUP BY e.id ORDER BY e.estado, e.nombre
  `).all()
  return c.json(rows.results)
})

// GET /api/coordinador/entidades/:id — detalle de entidad
app.get('/api/coordinador/entidades/:id', async c => {
  const id = Number(c.req.param('id'))
  const entidad = await c.env.DB.prepare(`
    SELECT e.*, o.nombre AS oficina FROM entidades e
    LEFT JOIN oficinas_sae o ON o.id = e.oficina_responsable_id WHERE e.id = ?
  `).bind(id).first()
  if (!entidad) return c.json({ error: 'No encontrada' }, 404)

  const contactos = await c.env.DB.prepare(
    'SELECT * FROM contactos WHERE entidad_id = ? ORDER BY es_principal DESC'
  ).bind(id).all()

  const recursos = await c.env.DB.prepare(
    'SELECT * FROM recursos WHERE entidad_id = ? ORDER BY activo DESC, created_at DESC'
  ).bind(id).all()

  return c.json({ ...entidad, contactos: contactos.results, recursos: recursos.results })
})

// PUT /api/coordinador/entidades/:id/estado — cambiar estado de entidad
app.put('/api/coordinador/entidades/:id/estado', async c => {
  const id = Number(c.req.param('id'))
  const body = await c.req.json<{ estado: string; notas?: string }>()

  const estados = ['Pendiente_alta','Pendiente_revision','Validado','Aviso1','Aviso2','AvisoUrgente','Caducado','Bloqueado']
  if (!estados.includes(body.estado)) return c.json({ error: 'Estado no valido' }, 400)

  await c.env.DB.prepare(`
    UPDATE entidades SET estado = ?,
      notas_internas = COALESCE(?, notas_internas),
      updated_at = datetime('now', 'localtime')
    WHERE id = ?
  `).bind(body.estado, body.notas ?? null, id).run()

  return c.json({ mensaje: `Estado actualizado a ${body.estado}` })
})

// GET /api/coordinador/busquedas — log de búsquedas recientes
app.get('/api/coordinador/busquedas', async c => {
  const rows = await c.env.DB.prepare(`
    SELECT bl.consulta, bl.capa_resolucion, bl.num_resultados, bl.duracion_ms, bl.timestamp,
           s.codigo_sila AS servicio_seleccionado
    FROM busquedas_log bl
    LEFT JOIN servicios s ON s.id = bl.servicio_seleccionado_id
    ORDER BY bl.timestamp DESC LIMIT 50
  `).all()
  return c.json(rows.results)
})

// ─── Errores ──────────────────────────────────────────────────────────────────

app.notFound(c => c.json({ error: 'Ruta no encontrada' }, 404))
app.onError((err, c) => {
  console.error(err)
  return c.json({ error: 'Error interno', detalle: err.message }, 500)
})

export default app
