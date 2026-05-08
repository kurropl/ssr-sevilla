PRAGMA foreign_keys = ON;

-- Itinerarios
INSERT OR IGNORE INTO itinerarios (nombre, descripcion) VALUES
  ('Activacion', 'Itinerario de activacion inicial para personas en busqueda de empleo'),
  ('Joven Garantia', 'Itinerario para jovenes menores de 30 anos en el marco de la Garantia Juvenil'),
  ('Digital', 'Itinerario de mejora de competencias digitales y adaptacion tecnologica'),
  ('Emprendimiento', 'Itinerario de apoyo al autoempleo y creacion de empresas'),
  ('Mujer', 'Itinerario especifico para mujeres con especiales dificultades de insercion');

-- Servicios SILA
INSERT OR IGNORE INTO servicios (codigo_sila, nombre, tipo, definicion, cuando_mecanizar, itinerario_id) VALUES
  ('01A', 'Acogida e informacion',
   'Comun',
   'Primera atencion al usuario para identificar su situacion y orientarle hacia los recursos disponibles',
   'Al inicio de cualquier proceso de atencion, cuando el usuario acude por primera vez a la oficina',
   (SELECT id FROM itinerarios WHERE nombre = 'Activacion')),

  ('02B', 'Diagnostico de empleabilidad',
   'Comun',
   'Evaluacion del perfil profesional, competencias y situacion de empleabilidad del usuario',
   'Tras la acogida, cuando se necesita valorar el punto de partida del usuario para disenar su itinerario',
   (SELECT id FROM itinerarios WHERE nombre = 'Activacion')),

  ('03C', 'Plan personalizado de empleo',
   'Comun',
   'Elaboracion conjunta con el usuario de su plan de accion individualizado para la insercion laboral',
   'Cuando el diagnostico esta completado y se procede a establecer objetivos y acciones concretas',
   (SELECT id FROM itinerarios WHERE nombre = 'Activacion')),

  ('05A', 'Tutoria y seguimiento',
   'Comun',
   'Acompanamiento periodico al usuario durante el desarrollo de su itinerario para revisar avances',
   'En cada revision del plan personalizado o cuando el usuario solicita apoyo en su proceso',
   (SELECT id FROM itinerarios WHERE nombre = 'Activacion')),

  ('08F', 'Informacion sobre FP y formacion',
   'Comun',
   'Orientacion sobre la oferta de Formacion Profesional, certificados de profesionalidad y cursos disponibles',
   'Cuando el usuario necesita mejorar su cualificacion o conoce mal la oferta formativa existente',
   (SELECT id FROM itinerarios WHERE nombre = 'Activacion')),

  ('10D', 'Derivacion a recursos externos',
   'Comun',
   'Remision del usuario a recursos de empleo, formacion o sociales gestionados por otras entidades',
   'Cuando la necesidad del usuario no puede cubrirse desde la oficina SAE y existe un recurso externo adecuado',
   (SELECT id FROM itinerarios WHERE nombre = 'Activacion')),

  ('12C', 'Diagnostico de competencias digitales',
   'Especifico',
   'Evaluacion del nivel de competencias digitales del usuario mediante herramientas estandarizadas (DigComp) para identificar brechas y orientar hacia recursos formativos especificos',
   'Cuando el usuario manifiesta dificultades con el uso de tecnologia, smartphone, ordenador, internet o tramites online; o cuando el diagnostico de empleabilidad revela brecha digital significativa',
   (SELECT id FROM itinerarios WHERE nombre = 'Digital')),

  ('14B', 'Alfabetizacion digital basica',
   'Especifico',
   'Apoyo al usuario en el aprendizaje de uso basico de dispositivos digitales, internet y aplicaciones esenciales para la vida cotidiana y la busqueda de empleo',
   'Cuando el diagnostico digital revela nivel muy bajo (menos de 3 en escala DigComp) o el usuario nunca ha usado un smartphone u ordenador de forma autonoma',
   (SELECT id FROM itinerarios WHERE nombre = 'Digital')),

  ('15A', 'Competencias digitales avanzadas',
   'Especifico',
   'Orientacion y apoyo para el desarrollo de competencias digitales de nivel intermedio-avanzado orientadas a la empleabilidad sectorial',
   'Cuando el usuario tiene base digital suficiente pero necesita especializarse para un sector o puesto concreto que requiere competencias digitales especificas',
   (SELECT id FROM itinerarios WHERE nombre = 'Digital')),

  ('20J', 'Asesoramiento para el autoempleo',
   'Especifico',
   'Orientacion sobre viabilidad, formas juridicas, financiacion y recursos de apoyo para la creacion de una empresa o inicio de actividad por cuenta propia',
   'Cuando el usuario manifiesta interes en emprender o su perfil y circunstancias hacen del autoempleo una opcion viable',
   (SELECT id FROM itinerarios WHERE nombre = 'Emprendimiento'));

-- Etiquetas (41 en total, distribuidas en 6 categorias)
-- Categoria: Tecnologia (10)
INSERT OR IGNORE INTO etiquetas (termino, sinonimos, categoria) VALUES
  ('smartphone',      'movil, telefono movil, celular, dispositivo movil, telefono inteligente',   'Tecnologia'),
  ('whatsapp',        'mensajeria instantanea, chat, telegram, mensajes de texto, whasap',         'Tecnologia'),
  ('email',           'correo electronico, correo, gmail, outlook, hotmail, e-mail',               'Tecnologia'),
  ('internet',        'navegacion web, wifi, conexion, buscar en google, buscador',                'Tecnologia'),
  ('ordenador',       'computadora, pc, portatil, laptop, sobremesa, tablet',                      'Tecnologia'),
  ('redes sociales',  'facebook, instagram, linkedin, twitter, tiktok, perfil digital',            'Tecnologia'),
  ('ofimatica',       'word, excel, powerpoint, documentos, hojas de calculo, microsoft office',   'Tecnologia'),
  ('firma digital',   'certificado digital, dni electronico, firma electronica, clave pin',        'Tecnologia'),
  ('tramites online', 'sede electronica, administracion digital, cita previa online, gestiones web', 'Tecnologia'),
  ('busqueda empleo digital', 'infojobs, linkedin empleo, indeed, portal empleo, cv online',       'Tecnologia');

-- Categoria: Colectivo (8)
INSERT OR IGNORE INTO etiquetas (termino, sinonimos, categoria) VALUES
  ('mayor 45',        'mayor de 45 anos, trabajador senior, experiencia larga',                    'Colectivo'),
  ('joven',           'menor de 30, garantia juvenil, primer empleo, recien titulado',             'Colectivo'),
  ('mujer',           'desempleada, feminizacion, conciliacion, brecha de genero',                 'Colectivo'),
  ('discapacidad',    'diversidad funcional, minusvalia, certificado discapacidad, adaptacion puesto', 'Colectivo'),
  ('inmigrante',      'extranjero, permiso de trabajo, barrera idiomatica, reagrupacion familiar', 'Colectivo'),
  ('larga duracion',  'mas de 12 meses en paro, desempleo prolongado, riesgo exclusion',          'Colectivo'),
  ('baja cualificacion', 'sin estudios, ESO incompleta, analfabetismo funcional',                  'Colectivo'),
  ('victima violencia', 'violencia de genero, orden de proteccion, riesgo especial',               'Colectivo');

-- Categoria: Sector (5)
INSERT OR IGNORE INTO etiquetas (termino, sinonimos, categoria) VALUES
  ('hosteleria',      'cocina, camarero, restaurante, hotel, turismo',                             'Sector'),
  ('construccion',    'albanileria, obra, reformas, sector inmobiliario',                          'Sector'),
  ('comercio',        'dependiente, tienda, retail, atencion al cliente, ventas',                  'Sector'),
  ('logistica',       'almacen, carretillero, reparto, transporte, operario',                      'Sector'),
  ('sanidad',         'auxiliar enfermeria, cuidados, residencia, geriatria, sociosanitario',      'Sector');

-- Categoria: Necesidad (8)
INSERT OR IGNORE INTO etiquetas (termino, sinonimos, categoria) VALUES
  ('brecha digital',  'analfabetismo digital, exclusion tecnologica, no sabe usar el movil',      'Necesidad'),
  ('actualizar cv',   'curriculum, carta de presentacion, perfil profesional, hacer el cv',       'Necesidad'),
  ('entrevista',      'preparacion entrevista, como vestirse, preguntas entrevista, prueba seleccion', 'Necesidad'),
  ('autoestima',      'motivacion, confianza, bloqueo emocional, miedos laborales',               'Necesidad'),
  ('conciliacion',    'horario flexible, guardia, ninos, cuidado de dependientes',                'Necesidad'),
  ('orientacion formativa', 'que estudiar, formacion para el empleo, cursos gratis, certificados', 'Necesidad'),
  ('emprender',       'montar negocio, autonomo, freelance, idea de negocio',                     'Necesidad'),
  ('idiomas',         'ingles, aleman, necesito idiomas, nivel idioma exigido',                   'Necesidad');

-- Categoria: Habilidad (5)
INSERT OR IGNORE INTO etiquetas (termino, sinonimos, categoria) VALUES
  ('competencias digitales', 'habilidades digitales, alfabetizacion digital, digcomp',            'Habilidad'),
  ('competencias transversales', 'trabajo en equipo, comunicacion, resolucion problemas',         'Habilidad'),
  ('idioma extranjero', 'hablar ingles, nivel b2, certificado idioma, first certificate',         'Habilidad'),
  ('carnet de conducir', 'vehiculo propio, coche, moto, carnet b, movilidad',                    'Habilidad'),
  ('experiencia laboral', 'experiencia previa, primer trabajo, sin experiencia, referencias',     'Habilidad');

-- Categoria: General (5)
INSERT OR IGNORE INTO etiquetas (termino, sinonimos, categoria) VALUES
  ('diagnostico digital',  'evaluar nivel digital, test digital, DigComp, nivel competencia digital', 'General'),
  ('prestacion desempleo', 'paro, subsidio, SEPE, ayuda desempleo, baja voluntaria',             'General'),
  ('certificado profesionalidad', 'certificado, acreditacion, reconocimiento competencias',       'General'),
  ('contrato practicas',  'beca, contrato formativo, primer contrato, contrato en practicas',    'General'),
  ('reconocimiento experiencia', 'acreditar experiencia, evaluacion competencias, portfolio',     'General');

-- Relaciones servicio_etiqueta (30 en total)
-- Servicio 12C tiene las 6 etiquetas criticas + extra
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '12C'
  AND e.termino IN (
    'smartphone', 'whatsapp', 'email', 'internet', 'ordenador', 'diagnostico digital',
    'brecha digital', 'competencias digitales'
  );

-- Servicio 14B — alfabetizacion digital basica
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '14B'
  AND e.termino IN (
    'smartphone', 'internet', 'brecha digital', 'mayor 45', 'baja cualificacion',
    'competencias digitales'
  );

-- Servicio 15A — competencias digitales avanzadas
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '15A'
  AND e.termino IN (
    'ofimatica', 'redes sociales', 'busqueda empleo digital', 'firma digital',
    'tramites online', 'competencias digitales'
  );

-- Servicio 02B — diagnostico de empleabilidad
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '02B'
  AND e.termino IN (
    'actualizar cv', 'competencias transversales', 'experiencia laboral'
  );

-- Servicio 03C — plan personalizado
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '03C'
  AND e.termino IN (
    'orientacion formativa', 'autoestima', 'conciliacion'
  );

-- Servicio 08F — informacion FP
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '08F'
  AND e.termino IN (
    'orientacion formativa', 'certificado profesionalidad', 'idiomas'
  );

-- Servicio 20J — autoempleo
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '20J'
  AND e.termino IN (
    'emprender', 'autonomo', 'competencias transversales'
  );

-- Servicio 01A — acogida
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '01A'
  AND e.termino IN (
    'prestacion desempleo', 'inmigrante'
  );

-- Servicio 10D — derivacion
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '10D'
  AND e.termino IN (
    'discapacidad', 'victima violencia', 'larga duracion'
  );

-- Servicio 05A — tutoria
INSERT OR IGNORE INTO servicio_etiqueta (servicio_id, etiqueta_id)
SELECT s.id, e.id
FROM servicios s, etiquetas e
WHERE s.codigo_sila = '05A'
  AND e.termino IN (
    'autoestima', 'joven'
  );

-- Oficinas SAE de Sevilla y provincia
INSERT OR IGNORE INTO oficinas_sae (nombre, municipio, direccion, telefono, email, coordinador_email) VALUES
  ('SAE Sevilla-Macarena',
   'Sevilla',
   'C/ Luis Montoto, 25, 41018 Sevilla',
   '955 06 22 00',
   'sae.sevilla.macarena@juntadeandalucia.es',
   'coord.macarena@juntadeandalucia.es'),

  ('SAE Sevilla-Triana',
   'Sevilla',
   'C/ Betis, 30, 41010 Sevilla',
   '955 06 23 00',
   'sae.sevilla.triana@juntadeandalucia.es',
   'coord.triana@juntadeandalucia.es'),

  ('SAE Dos Hermanas',
   'Dos Hermanas',
   'Av. de la Industria, 12, 41700 Dos Hermanas',
   '955 06 24 00',
   'sae.doshermanas@juntadeandalucia.es',
   'coord.doshermanas@juntadeandalucia.es'),

  ('SAE Utrera',
   'Utrera',
   'C/ Real, 45, 41710 Utrera',
   '955 06 25 00',
   'sae.utrera@juntadeandalucia.es',
   'coord.utrera@juntadeandalucia.es'),

  ('SAE Ecija',
   'Ecija',
   'C/ Castellar, 7, 41400 Ecija',
   '955 06 26 00',
   'sae.ecija@juntadeandalucia.es',
   'coord.ecija@juntadeandalucia.es');

-- Entidades externas de ejemplo
INSERT OR IGNORE INTO entidades (nombre, tipo, cif, municipio, direccion, email, telefono, web, token, estado, oficina_responsable_id) VALUES
  ('Ayuntamiento de Utrera',
   'Ayuntamiento',
   'P4102200E',
   'Utrera',
   'Plaza del Altozano, 1, 41710 Utrera',
   'empleo@utrera.org',
   '955 86 00 00',
   'https://www.utrera.org',
   '550e8400-e29b-41d4-a716-446655440001',
   'Validado',
   (SELECT id FROM oficinas_sae WHERE municipio = 'Utrera')),

  ('Academia Forma+ Sevilla',
   'Academia',
   'B41234567',
   'Sevilla',
   'C/ Sierpes, 12, 41004 Sevilla',
   'info@formasevilla.es',
   '954 22 11 00',
   'https://www.formasevilla.es',
   '550e8400-e29b-41d4-a716-446655440002',
   'Validado',
   (SELECT id FROM oficinas_sae WHERE nombre = 'SAE Sevilla-Macarena')),

  ('Asociacion Sevilla Acoge',
   'Asociacion',
   'G41345678',
   'Sevilla',
   'C/ Fray Diego de Cadiz, 13, 41003 Sevilla',
   'contacto@sevillaacoge.org',
   '954 90 01 90',
   'https://www.sevillaacoge.org',
   '550e8400-e29b-41d4-a716-446655440003',
   'Validado',
   (SELECT id FROM oficinas_sae WHERE nombre = 'SAE Sevilla-Triana')),

  ('Centro de Formacion Dos Hermanas',
   'Academia',
   'B41456789',
   'Dos Hermanas',
   'Av. de la Industria, 34, 41700 Dos Hermanas',
   'formacion@cfdoshermanas.es',
   '954 72 33 00',
   'https://www.cfdoshermanas.es',
   '550e8400-e29b-41d4-a716-446655440004',
   'Pendiente_revision',
   (SELECT id FROM oficinas_sae WHERE municipio = 'Dos Hermanas')),

  ('Ayuntamiento de Ecija',
   'Ayuntamiento',
   'P4103400B',
   'Ecija',
   'Plaza de Espana, 1, 41400 Ecija',
   'servicios.sociales@ecija.es',
   '955 90 29 00',
   'https://www.ecija.es',
   '550e8400-e29b-41d4-a716-446655440005',
   'Validado',
   (SELECT id FROM oficinas_sae WHERE municipio = 'Ecija'));

-- Contactos principales de cada entidad
INSERT OR IGNORE INTO contactos (entidad_id, nombre, cargo, email, telefono, es_principal) VALUES
  ((SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440001'),
   'Maria Garcia Lopez', 'Responsable de Empleo', 'mgarcia@utrera.org', '955 86 00 12', 1),

  ((SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440002'),
   'Carlos Fernandez Ruiz', 'Director Academico', 'cfernandez@formasevilla.es', '954 22 11 01', 1),

  ((SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440003'),
   'Ana Martinez Vega', 'Coordinadora de Programas', 'amartinez@sevillaacoge.org', '954 90 01 91', 1),

  ((SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440004'),
   'Pedro Jimenez Torres', 'Jefe de Formacion', 'pjimenez@cfdoshermanas.es', '954 72 33 01', 1),

  ((SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440005'),
   'Laura Moreno Diaz', 'Tecnica de Empleo', 'lmoreno@ecija.es', '955 90 29 01', 1);

-- Recursos formativos de ejemplo
INSERT OR IGNORE INTO recursos (nombre, tipo, entidad_id, oficina_id, descripcion, modalidad, duracion_horas, gratuito, plazas, activo) VALUES
  ('Taller Smartphone para el Empleo',
   'Externo',
   (SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440002'),
   NULL,
   'Curso basico de uso del smartphone orientado a la busqueda de empleo: apps, correo, whatsapp y SEPE digital',
   'Presencial', 8, 1, 15, 1),

  ('Alfabetizacion Digital para Mayores',
   'Externo',
   (SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440003'),
   NULL,
   'Programa de inclusion digital para personas mayores de 45 sin experiencia tecnologica previa',
   'Presencial', 20, 1, 12, 1),

  ('Ofimativa Basica con LibreOffice',
   'Externo',
   (SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440001'),
   NULL,
   'Iniciacion a procesador de texto y hoja de calculo para mejorar la empleabilidad',
   'Mixta', 30, 1, 20, 1),

  ('Taller de Busqueda de Empleo Online',
   'Interno',
   NULL,
   (SELECT id FROM oficinas_sae WHERE nombre = 'SAE Sevilla-Macarena'),
   'Sesion grupal para aprender a usar portales de empleo, LinkedIn y a enviar curriculum por email',
   'Presencial', 4, 1, 10, 1),

  ('Competencias Digitales Intermedias',
   'Externo',
   (SELECT id FROM entidades WHERE token = '550e8400-e29b-41d4-a716-446655440004'),
   NULL,
   'Formacion de nivel intermedio en herramientas digitales para el empleo: Google Workspace, videollamadas, firma digital',
   'Online', 40, 1, 25, 1);

-- Vinculacion recursos <-> servicios
INSERT OR IGNORE INTO recurso_servicio (recurso_id, servicio_id)
SELECT r.id, s.id
FROM recursos r, servicios s
WHERE r.nombre = 'Taller Smartphone para el Empleo'
  AND s.codigo_sila = '12C';

INSERT OR IGNORE INTO recurso_servicio (recurso_id, servicio_id)
SELECT r.id, s.id
FROM recursos r, servicios s
WHERE r.nombre = 'Alfabetizacion Digital para Mayores'
  AND s.codigo_sila = '14B';

INSERT OR IGNORE INTO recurso_servicio (recurso_id, servicio_id)
SELECT r.id, s.id
FROM recursos r, servicios s
WHERE r.nombre = 'Ofimativa Basica con LibreOffice'
  AND s.codigo_sila = '14B';

INSERT OR IGNORE INTO recurso_servicio (recurso_id, servicio_id)
SELECT r.id, s.id
FROM recursos r, servicios s
WHERE r.nombre = 'Taller de Busqueda de Empleo Online'
  AND s.codigo_sila = '15A';

INSERT OR IGNORE INTO recurso_servicio (recurso_id, servicio_id)
SELECT r.id, s.id
FROM recursos r, servicios s
WHERE r.nombre = 'Competencias Digitales Intermedias'
  AND s.codigo_sila = '15A';

-- Carga del indice FTS5
-- Concatena las etiquetas de cada servicio para la busqueda de texto completo
INSERT OR IGNORE INTO servicios_fts (rowid, nombre, definicion, cuando_mecanizar, etiquetas_concat)
SELECT
  s.id,
  s.nombre,
  COALESCE(s.definicion, ''),
  COALESCE(s.cuando_mecanizar, ''),
  COALESCE(
    (SELECT GROUP_CONCAT(e.termino || ' ' || COALESCE(e.sinonimos, ''), ' ')
     FROM etiquetas e
     JOIN servicio_etiqueta se ON se.etiqueta_id = e.id
     WHERE se.servicio_id = s.id),
    ''
  )
FROM servicios s;
