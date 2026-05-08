import { Hono } from 'hono'

type Bindings = {
  DB: D1Database
  ENVIRONMENT: string
  ALLOWED_ORIGINS: string
}

const app = new Hono<{ Bindings: Bindings }>()

// CORS: solo permite origenes que coincidan con las regex configuradas
app.use('*', async (c, next) => {
  const origin = c.req.header('Origin') ?? ''
  const patterns = (c.env.ALLOWED_ORIGINS ?? '').split(',')
  const allowed = patterns.some(p => new RegExp(p.trim()).test(origin))

  if (allowed) {
    c.header('Access-Control-Allow-Origin', origin)
    c.header('Access-Control-Allow-Methods', 'GET, OPTIONS')
    c.header('Access-Control-Allow-Headers', 'Content-Type')
  }

  if (c.req.method === 'OPTIONS') {
    return new Response(null, { status: 204 })
  }

  await next()
})

// GET / — info del servicio
app.get('/', c => {
  return c.json({
    name: 'SSR-Sevilla API',
    version: '0.1.0',
    status: 'ok',
    environment: c.env.ENVIRONMENT,
    timestamp: new Date().toISOString(),
  })
})

// GET /health — comprueba conexion a D1
app.get('/health', async c => {
  const result = await c.env.DB.prepare(
    'SELECT COUNT(*) AS total FROM servicios'
  ).first<{ total: number }>()

  return c.json({
    status: 'ok',
    db: 'connected',
    servicios: result?.total ?? 0,
  })
})

// GET /api/servicios — listado de servicios activos con su itinerario
app.get('/api/servicios', async c => {
  const rows = await c.env.DB.prepare(`
    SELECT s.id, s.codigo_sila, s.nombre, s.tipo, s.definicion, s.cuando_mecanizar,
           i.nombre AS itinerario
    FROM servicios s
    LEFT JOIN itinerarios i ON i.id = s.itinerario_id
    WHERE s.activo = 1
    ORDER BY s.codigo_sila
  `).all()

  return c.json(rows.results)
})

// GET /api/servicios/:codigo — detalle con etiquetas y recursos
app.get('/api/servicios/:codigo', async c => {
  const codigo = c.req.param('codigo').toUpperCase()

  const servicio = await c.env.DB.prepare(`
    SELECT s.*, i.nombre AS itinerario
    FROM servicios s
    LEFT JOIN itinerarios i ON i.id = s.itinerario_id
    WHERE s.codigo_sila = ?
  `).bind(codigo).first()

  if (!servicio) {
    return c.json({ error: 'Servicio no encontrado' }, 404)
  }

  const etiquetas = await c.env.DB.prepare(`
    SELECT e.termino, e.categoria, e.sinonimos
    FROM etiquetas e
    JOIN servicio_etiqueta se ON se.etiqueta_id = e.id
    WHERE se.servicio_id = ?
  `).bind((servicio as { id: number }).id).all()

  const recursos = await c.env.DB.prepare(`
    SELECT r.id, r.nombre, r.tipo, r.modalidad, r.duracion_horas,
           r.gratuito, r.fecha_inicio, r.fecha_fin, r.enlace_externo,
           en.nombre AS entidad
    FROM recursos r
    JOIN recurso_servicio rs ON rs.recurso_id = r.id
    LEFT JOIN entidades en ON en.id = r.entidad_id
    WHERE rs.servicio_id = ? AND r.activo = 1
  `).bind((servicio as { id: number }).id).all()

  return c.json({
    ...servicio,
    etiquetas: etiquetas.results,
    recursos: recursos.results,
  })
})

// GET /api/buscar?q= — busqueda en cascada: etiquetas/sinonimos → FTS5
app.get('/api/buscar', async c => {
  const q = (c.req.query('q') ?? '').trim().toLowerCase()
  const tecnico = c.req.query('tecnico') ?? 'anonimo'
  const inicio = Date.now()

  if (!q) {
    return c.json({ resultados: [], mensaje: 'Consulta vacia' })
  }

  // Capa 1: busqueda por etiquetas y sus sinonimos
  let resultados = await c.env.DB.prepare(`
    SELECT DISTINCT s.id, s.codigo_sila, s.nombre, s.tipo, s.definicion,
                    i.nombre AS itinerario,
                    'etiqueta' AS capa_resolucion
    FROM servicios s
    JOIN itinerarios i ON i.id = s.itinerario_id
    JOIN servicio_etiqueta se ON se.servicio_id = s.id
    JOIN etiquetas e ON e.id = se.etiqueta_id
    WHERE s.activo = 1
      AND (
        LOWER(e.termino) = ?
        OR LOWER(e.sinonimos) LIKE '%' || ? || '%'
      )
    ORDER BY s.codigo_sila
  `).bind(q, q).all()

  let capa = 'etiqueta'

  // Capa 2: FTS5 si no hay match por etiqueta
  if (resultados.results.length === 0) {
    capa = 'fts'
    // FTS5 requiere que el termino sea una palabra completa o prefijo con *
    const termino = q.split(' ').map(w => `"${w}"`).join(' ')
    resultados = await c.env.DB.prepare(`
      SELECT s.id, s.codigo_sila, s.nombre, s.tipo, s.definicion,
             i.nombre AS itinerario,
             'fts' AS capa_resolucion
      FROM servicios_fts
      JOIN servicios s ON s.id = servicios_fts.rowid
      JOIN itinerarios i ON i.id = s.itinerario_id
      WHERE servicios_fts MATCH ?
        AND s.activo = 1
      ORDER BY rank
    `).bind(termino).all()
  }

  if (resultados.results.length === 0) {
    capa = 'ninguna'
  }

  const duracion = Date.now() - inicio

  // Log asincrono — no bloquea la respuesta
  c.executionCtx.waitUntil(
    c.env.DB.prepare(`
      INSERT INTO busquedas_log (tecnico_email, consulta, capa_resolucion, num_resultados, duracion_ms)
      VALUES (?, ?, ?, ?, ?)
    `).bind(tecnico, q, capa, resultados.results.length, duracion).run()
  )

  return c.json({
    consulta: q,
    capa_resolucion: capa,
    num_resultados: resultados.results.length,
    resultados: resultados.results,
  })
})

// GET /api/itinerarios — listado con conteo de servicios
app.get('/api/itinerarios', async c => {
  const rows = await c.env.DB.prepare(`
    SELECT i.id, i.nombre, i.descripcion,
           COUNT(s.id) AS num_servicios
    FROM itinerarios i
    LEFT JOIN servicios s ON s.itinerario_id = i.id AND s.activo = 1
    WHERE i.activo = 1
    GROUP BY i.id
    ORDER BY i.nombre
  `).all()

  return c.json(rows.results)
})

// GET /api/etiquetas?categoria= — listado con conteo de servicios
app.get('/api/etiquetas', async c => {
  const categoria = c.req.query('categoria')

  const query = categoria
    ? `SELECT e.id, e.termino, e.categoria, e.sinonimos,
              COUNT(se.servicio_id) AS num_servicios
       FROM etiquetas e
       LEFT JOIN servicio_etiqueta se ON se.etiqueta_id = e.id
       WHERE e.categoria = ?
       GROUP BY e.id
       ORDER BY e.termino`
    : `SELECT e.id, e.termino, e.categoria, e.sinonimos,
              COUNT(se.servicio_id) AS num_servicios
       FROM etiquetas e
       LEFT JOIN servicio_etiqueta se ON se.etiqueta_id = e.id
       GROUP BY e.id
       ORDER BY e.categoria, e.termino`

  const rows = categoria
    ? await c.env.DB.prepare(query).bind(categoria).all()
    : await c.env.DB.prepare(query).all()

  return c.json(rows.results)
})

app.notFound(c => c.json({ error: 'Ruta no encontrada' }, 404))

app.onError((err, c) => {
  console.error(err)
  return c.json({ error: 'Error interno del servidor', detalle: err.message }, 500)
})

export default app
