PRAGMA foreign_keys = ON;

-- Itinerarios de orientacion laboral
CREATE TABLE IF NOT EXISTS itinerarios (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre      TEXT NOT NULL UNIQUE,
  descripcion TEXT,
  activo      INTEGER NOT NULL DEFAULT 1,
  created_at  TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  updated_at  TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Servicios SILA
CREATE TABLE IF NOT EXISTS servicios (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  codigo_sila      TEXT NOT NULL UNIQUE,
  nombre           TEXT NOT NULL,
  tipo             TEXT NOT NULL CHECK (tipo IN ('Comun', 'Especifico')),
  definicion       TEXT,
  cuando_mecanizar TEXT,
  itinerario_id    INTEGER REFERENCES itinerarios(id) ON DELETE SET NULL,
  activo           INTEGER NOT NULL DEFAULT 1,
  created_at       TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  updated_at       TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE INDEX IF NOT EXISTS idx_servicios_codigo ON servicios(codigo_sila);
CREATE INDEX IF NOT EXISTS idx_servicios_itinerario ON servicios(itinerario_id);
CREATE INDEX IF NOT EXISTS idx_servicios_activo ON servicios(activo);

-- Etiquetas de busqueda con sinonimos
CREATE TABLE IF NOT EXISTS etiquetas (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  termino   TEXT NOT NULL UNIQUE COLLATE NOCASE,
  sinonimos TEXT,
  categoria TEXT NOT NULL CHECK (categoria IN (
    'Tecnologia', 'Colectivo', 'Sector', 'Necesidad', 'Habilidad', 'General'
  ))
);

CREATE INDEX IF NOT EXISTS idx_etiquetas_categoria ON etiquetas(categoria);
CREATE INDEX IF NOT EXISTS idx_etiquetas_termino ON etiquetas(termino);

-- Relacion muchos-a-muchos servicios <-> etiquetas
CREATE TABLE IF NOT EXISTS servicio_etiqueta (
  servicio_id INTEGER NOT NULL REFERENCES servicios(id) ON DELETE CASCADE,
  etiqueta_id INTEGER NOT NULL REFERENCES etiquetas(id) ON DELETE CASCADE,
  PRIMARY KEY (servicio_id, etiqueta_id)
);

-- Oficinas SAE de referencia
CREATE TABLE IF NOT EXISTS oficinas_sae (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre            TEXT NOT NULL,
  municipio         TEXT NOT NULL,
  direccion         TEXT,
  telefono          TEXT,
  email             TEXT,
  coordinador_email TEXT,
  activa            INTEGER NOT NULL DEFAULT 1
);

-- Entidades externas (ayuntamientos, academias, asociaciones, etc.)
CREATE TABLE IF NOT EXISTS entidades (
  id                       INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre                   TEXT NOT NULL,
  tipo                     TEXT NOT NULL CHECK (tipo IN (
    'Ayuntamiento', 'Academia', 'Asociacion', 'ONG', 'Empresa', 'Otro'
  )),
  cif                      TEXT,
  municipio                TEXT NOT NULL,
  direccion                TEXT,
  email                    TEXT,
  telefono                 TEXT,
  web                      TEXT,
  token                    TEXT UNIQUE,
  fecha_ultima_actualizacion TEXT,
  estado                   TEXT NOT NULL DEFAULT 'Pendiente_alta' CHECK (estado IN (
    'Pendiente_alta', 'Pendiente_revision', 'Validado',
    'Aviso1', 'Aviso2', 'AvisoUrgente', 'Caducado', 'Bloqueado'
  )),
  oficina_responsable_id   INTEGER REFERENCES oficinas_sae(id) ON DELETE SET NULL,
  notas_internas           TEXT,
  created_at               TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  updated_at               TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

CREATE INDEX IF NOT EXISTS idx_entidades_token ON entidades(token);
CREATE INDEX IF NOT EXISTS idx_entidades_estado ON entidades(estado);
CREATE INDEX IF NOT EXISTS idx_entidades_oficina ON entidades(oficina_responsable_id);

-- Contactos de cada entidad
CREATE TABLE IF NOT EXISTS contactos (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  entidad_id  INTEGER NOT NULL REFERENCES entidades(id) ON DELETE CASCADE,
  nombre      TEXT NOT NULL,
  cargo       TEXT,
  email       TEXT,
  telefono    TEXT,
  es_principal INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Recursos formativos (propios de la oficina o aportados por entidades)
CREATE TABLE IF NOT EXISTS recursos (
  id                   INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre               TEXT NOT NULL,
  tipo                 TEXT NOT NULL CHECK (tipo IN ('Interno', 'Externo')),
  entidad_id           INTEGER REFERENCES entidades(id) ON DELETE SET NULL,
  oficina_id           INTEGER REFERENCES oficinas_sae(id) ON DELETE SET NULL,
  descripcion          TEXT,
  modalidad            TEXT NOT NULL DEFAULT 'Sin_modalidad' CHECK (modalidad IN (
    'Presencial', 'Online', 'Mixta', 'Sin_modalidad'
  )),
  duracion_horas       INTEGER,
  requisitos           TEXT,
  gratuito             INTEGER NOT NULL DEFAULT 1,
  plazas               INTEGER,
  fecha_inicio         TEXT,
  fecha_fin            TEXT,
  enlace_externo       TEXT,
  fecha_ultima_revision TEXT,
  activo               INTEGER NOT NULL DEFAULT 1,
  created_at           TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  updated_at           TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  -- Si Externo: entidad_id NOT NULL y oficina_id NULL
  -- Si Interno: oficina_id NOT NULL y entidad_id NULL
  CHECK (
    (tipo = 'Externo' AND entidad_id IS NOT NULL AND oficina_id IS NULL) OR
    (tipo = 'Interno' AND oficina_id IS NOT NULL AND entidad_id IS NULL)
  )
);

-- Relacion muchos-a-muchos recursos <-> servicios
CREATE TABLE IF NOT EXISTS recurso_servicio (
  recurso_id  INTEGER NOT NULL REFERENCES recursos(id) ON DELETE CASCADE,
  servicio_id INTEGER NOT NULL REFERENCES servicios(id) ON DELETE CASCADE,
  PRIMARY KEY (recurso_id, servicio_id)
);

-- Historial de cambios en recursos (auditoria)
CREATE TABLE IF NOT EXISTS recursos_historial (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  recurso_id      INTEGER NOT NULL REFERENCES recursos(id) ON DELETE CASCADE,
  snapshot_json   TEXT NOT NULL,
  autor_email     TEXT,
  autor_tipo      TEXT NOT NULL CHECK (autor_tipo IN ('Tecnico', 'Entidad', 'Sistema', 'Coordinador')),
  accion          TEXT NOT NULL CHECK (accion IN ('crear', 'editar', 'baja', 'validar', 'rechazar')),
  fecha           TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  aprobado        INTEGER,
  aprobado_por    TEXT,
  fecha_aprobacion TEXT,
  comentarios     TEXT
);

-- Tokens de autenticacion sin sesion (magic link / passwordless)
CREATE TABLE IF NOT EXISTS auth_tokens (
  token      TEXT PRIMARY KEY,
  email      TEXT NOT NULL,
  rol        TEXT NOT NULL CHECK (rol IN ('Tecnico', 'Coordinador', 'Admin')),
  expira_at  TEXT NOT NULL,
  usado      INTEGER NOT NULL DEFAULT 0,
  ip_origen  TEXT,
  user_agent TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Log de busquedas realizadas por tecnicos
CREATE TABLE IF NOT EXISTS busquedas_log (
  id                    INTEGER PRIMARY KEY AUTOINCREMENT,
  tecnico_email         TEXT,
  consulta              TEXT NOT NULL,
  capa_resolucion       TEXT CHECK (capa_resolucion IN ('etiqueta', 'fts', 'semantica', 'ninguna')),
  num_resultados        INTEGER,
  servicio_seleccionado_id INTEGER REFERENCES servicios(id) ON DELETE SET NULL,
  duracion_ms           INTEGER,
  timestamp             TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Busquedas guardadas por tecnicos
CREATE TABLE IF NOT EXISTS busquedas_guardadas (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  tecnico_email TEXT NOT NULL,
  nombre        TEXT NOT NULL,
  consulta      TEXT NOT NULL,
  filtros_json  TEXT,
  created_at    TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Log de notificaciones enviadas a entidades
CREATE TABLE IF NOT EXISTS notificaciones_log (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  entidad_id   INTEGER REFERENCES entidades(id) ON DELETE CASCADE,
  tipo         TEXT NOT NULL CHECK (tipo IN (
    'Aviso1', 'Aviso2', 'AvisoUrgente', 'Bienvenida', 'Confirmacion'
  )),
  email_destino TEXT NOT NULL,
  asunto       TEXT NOT NULL,
  enviado_at   TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  estado_envio TEXT NOT NULL DEFAULT 'OK' CHECK (estado_envio IN ('OK', 'Error', 'Bounce')),
  error_msg    TEXT
);

-- Indice FTS5 para busqueda de texto completo en servicios
-- Modo contentless: no duplica datos, solo el indice de busqueda
CREATE VIRTUAL TABLE IF NOT EXISTS servicios_fts USING fts5(
  nombre,
  definicion,
  cuando_mecanizar,
  etiquetas_concat,
  content=''
);
