# Architecture Decision Records — SSR-Sevilla

---

## ADR-001: Stack tecnologico inicial

**Estado**: Aceptado  
**Fecha**: 2025-01

### Contexto

El sistema necesita coste cero recurrente, mantenimiento por una sola persona tecnica sin equipo de soporte, y debe funcionar en el entorno de una administracion publica donde instalar infraestructura propia es lento y costoso.

### Decision

**GitHub Pages** (frontend) + **Cloudflare Workers** (API) + **Cloudflare D1** (base de datos SQLite serverless).

### Alternativas descartadas

| Alternativa | Razon del descarte |
|---|---|
| VPS propio (DigitalOcean, Linode) | Coste mensual minimo ~5€, requiere administracion del servidor |
| Supabase | Free tier tiene limites agresivos de pausa por inactividad; base de datos pausada tras 7 dias sin uso |
| Firebase | Vendor lock-in fuerte, modelo de datos NoSQL no adecuado para relacional |
| Vercel + PlanetScale | PlanetScale elimino su free tier en 2024 |
| Netlify Functions | Menos maduro que Cloudflare Workers para Workers con D1 |
| Railway | Coste desde 5$/mes tras free tier limitado |

### Consecuencias

- El Worker tiene un limite de 10ms de CPU por request en el plan gratuito (no de tiempo de pared). Para queries simples no es problema.
- D1 en free tier: 5 GB almacenamiento, 5M lecturas/dia, 100k escrituras/dia. Suficiente para este caso de uso.
- GitHub Pages solo sirve archivos estaticos: toda la logica va al Worker.

---

## ADR-002: Modelo de datos relacional con FTS5 y tabla etiquetas separada

**Estado**: Aceptado  
**Fecha**: 2025-01

### Contexto

El caso de uso central es: el tecnico escribe "smartphone" y el sistema devuelve el servicio SILA correcto. Hay dos aproximaciones principales: embeddings semanticos o busqueda por palabras clave + sinonimos + FTS5.

### Decision

Tabla `etiquetas` separada con campo `sinonimos` (texto libre, separado por comas) + tabla virtual FTS5 `servicios_fts` como segunda capa de busqueda.

La busqueda funciona en cascada:
1. Busqueda exacta en `etiquetas.termino` y `etiquetas.sinonimos`
2. Si no hay match: FTS5 sobre nombre, definicion y etiquetas concatenadas
3. (Sprint futuro) Si no hay match: embeddings semanticos via Workers AI

### Alternativas descartadas

| Alternativa | Razon del descarte |
|---|---|
| Solo FTS5 | FTS5 no maneja bien terminos cortos ("cv", "dni") ni variaciones morfologicas sin stemmer en castellano |
| Embeddings desde el inicio | Requiere Workers AI (coste en escala) y complejidad innecesaria en Sprint 1 |
| Sinonimos en columna JSON | Mas dificil de consultar con LIKE en SQLite; texto libre con separador es suficiente para este volumen |
| Etiquetas como columna de texto en servicios | Imposible reutilizar etiquetas entre servicios ni filtrar por categoria |

### Consecuencias

- La tabla `recursos_historial` guarda snapshots JSON de cada cambio, lo que permite auditar sin esquema adicional y rollback manual si es necesario.
- El campo `sinonimos` es texto libre: un tecnico puede anadirlos sin interfaz especial editando directamente la BD o via la futura interfaz de coordinador.

---

## ADR-003: Tokens UUID en lugar de login para entidades externas

**Estado**: Aceptado  
**Fecha**: 2025-01

### Contexto

Las entidades externas (ayuntamientos, academias) necesitan actualizar sus recursos sin crear cuentas de usuario. El flujo de registro + contrasena es costoso de mantener (recuperacion de contrasena, 2FA, expiracion).

### Decision

Cada entidad tiene un `token` UUID v4 unico generado al darla de alta. La URL de acceso es:

```
https://SSR_USUARIO.github.io/ssr-sevilla/frontend/entidad/?token=UUID
```

El Worker valida el token contra la tabla `entidades` en cada request. No hay sesion ni cookie.

### Alternativas descartadas

| Alternativa | Razon del descarte |
|---|---|
| OAuth (Google, Microsoft) | Requiere que las entidades tengan cuenta en esos proveedores; complejo de implementar |
| Login con contrasena | Requiere gestion de recuperacion, hashing, expiracion. Sobrecarga para mantenedor unico |
| Magic link por email | Buena opcion pero requiere Resend configurado; se implementara en Sprint 3 como complemento |
| Sin autenticacion | Inaceptable; cualquiera podria modificar recursos de cualquier entidad |

### Consecuencias

- Si el token se filtra, hay que regenerarlo (operacion de coordinador). El riesgo es bajo porque la URL solo se comparte con el contacto principal de la entidad.
- Los tokens no caducan por diseno (simplifica el flujo). En Sprint 3 se podra anadir expiracion opcional via `auth_tokens`.
- El estado de la entidad (`Bloqueado`) inhabilita el token sin necesidad de borrarlo, manteniendo el historial.
