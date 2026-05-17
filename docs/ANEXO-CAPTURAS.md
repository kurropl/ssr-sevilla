# ANEXO I — EVIDENCIA VISUAL DEL PROTOTIPO FUNCIONAL

**Informe Ejecutivo y Propuesta de Integración**
**Sistema Satélite de Recursos (SSR) en SILA**

---

## Nota preliminar

El presente anexo recoge una **selección de capturas del prototipo funcional** desarrollado del **Sistema Satélite de Recursos (SSR)**. La herramienta se encuentra desplegada y operativa en infraestructura cloud productiva, accesible públicamente en las siguientes direcciones a efectos de demostración:

- **API (Cloudflare Workers):** https://ssr-sevilla-api.saesevilla.workers.dev
- **Frontend (GitHub Pages):** https://kurropl.github.io/ssr-sevilla/
- **Código fuente (abierto, licencia MIT):** https://github.com/kurropl/ssr-sevilla

El prototipo carga datos reales de la **Cartera de Servicios del SAE** (10 servicios reales con su código SILA), un diccionario de **41 etiquetas** con sus sinónimos en lenguaje natural y **5 entidades colaboradoras** de prueba con sus recursos formativos asociados.

Las capturas se organizan en tres bloques correspondientes a los tres perfiles de usuario del sistema: **personal técnico orientador**, **entidades colaboradoras** y **personal coordinador**.

---

## 1. INTERFAZ DEL PERSONAL TÉCNICO ORIENTADOR

Esta interfaz constituye la herramienta principal de trabajo del orientador laboral en su atención diaria al demandante de empleo. Su objetivo es resolver, en menos de cinco segundos, la pregunta operativa central del puesto: *"¿Qué código de la Cartera de Servicios del SAE debo aplicar en esta atención, y qué recursos tengo disponibles para derivar al usuario?"*.

### 1.1. Pantalla de inicio del buscador

![Pantalla de inicio del buscador de servicios](screenshots/01-tecnicos-inicio.png)

La pantalla de entrada presenta un **buscador único y prominente** que invita al orientador a introducir directamente palabras clave del lenguaje natural utilizado por el demandante durante la entrevista de atención. La cabecera muestra en tiempo real las **métricas globales del sistema** (10 servicios y 41 etiquetas cargadas) y los **filtros por itinerario** (Activación, Digital, Emprendimiento, Joven Garantía y Mujer) permiten acotar resultados según el contexto de la intervención. Las sugerencias de búsquedas frecuentes facilitan la familiarización inicial con la herramienta.

### 1.2. Resultados de búsqueda — Caso de uso "smartphone"

![Resultados de la búsqueda por palabra clave smartphone](screenshots/02-tecnicos-resultados.png)

Al introducir el término **"smartphone"** —situación habitual en la atención a personas con brecha digital—, el sistema identifica automáticamente y en menos de un segundo los servicios pertinentes de la **Cartera del SAE**:

- **Servicio 12C — Diagnóstico de competencias digitales** (Itinerario Digital, Específico)
- **Servicio 14B — Alfabetización digital básica** (Itinerario Digital, Específico)

El indicador *"vía etiqueta"* informa de que la resolución se ha realizado en la **primera capa** del motor de búsqueda (coincidencia con etiquetas y sinónimos previamente definidos), evitando la necesidad de procesamiento semántico más costoso. Esta información es valiosa para el área de gobernanza del sistema, ya que permite identificar qué proporción de las búsquedas requiere mecanismos más sofisticados.

### 1.3. Detalle de un servicio con recursos asociados

![Detalle expandido del servicio 12C con etiquetas y recursos](screenshots/03-tecnicos-detalle.png)

Al pulsar sobre el servicio, la tarjeta se expande mostrando la información completa necesaria para la mecanización en **SILA** y la derivación efectiva del demandante:

- La **definición oficial** del servicio según la Cartera del SAE.
- El criterio **"Cuándo mecanizar"**, que orienta al técnico sobre los supuestos en los que procede aplicar este código.
- Las **etiquetas asociadas** clasificadas por categorías (Tecnología, Necesidad, Habilidad, etc.) con codificación cromática diferenciada.
- El **catálogo de recursos formativos vinculados** a este servicio, con su modalidad (presencial / online / mixta), duración, gratuidad y entidad responsable.

El orientador dispone, en una sola pantalla, de toda la información necesaria para completar la atención: el código SILA correcto, su justificación normativa y la oferta de recursos disponibles para derivar al usuario.

---

## 2. PORTAL DE ENTIDADES COLABORADORAS

Esta interfaz permite a las entidades del ecosistema local de empleo —ayuntamientos, academias, asociaciones, ONGs— **mantener actualizado autónomamente** el catálogo de sus recursos formativos sin necesidad de intervención del personal del SAE. El acceso se realiza mediante un **token de seguridad UUID** emitido por el SAE en el momento del alta, evitando la complejidad de un sistema de cuentas y contraseñas.

### 2.1. Pantalla de acceso por token

![Pantalla de acceso al portal de entidades](screenshots/04-entidad-login.png)

La pantalla de acceso presenta una interfaz minimalista en línea con los estándares de usabilidad de las administraciones públicas modernas. La entidad introduce el token que recibió del SAE y accede directamente a su panel de gestión. Este modelo de autenticación reduce drásticamente la fricción de uso por parte de entidades con escasa capacidad tecnológica, garantizando al tiempo la trazabilidad de cada modificación realizada en el sistema.

### 2.2. Dashboard de gestión de recursos

![Dashboard de la entidad con listado de recursos formativos](screenshots/05-entidad-dashboard.png)

Una vez autenticada, la entidad accede a su **dashboard personalizado** donde se muestra:

- Su **identificación institucional** (nombre, tipo de entidad, municipio).
- El **estado administrativo** ante el SAE: **Validado** (color verde), Pendiente de revisión, Aviso 1, Aviso 2, Aviso urgente, Caducado o Bloqueado.
- El **listado completo de sus recursos formativos** activos, con información sintética sobre modalidad, duración y servicios SAE a los que están vinculados.
- La acción principal **"Nuevo recurso"** para incorporar nueva oferta al catálogo.

### 2.3. Formulario de alta y edición de recursos

![Formulario modal para crear o editar un recurso formativo](screenshots/06-entidad-formulario.png)

El formulario de alta y edición de recursos recoge la información mínima necesaria para que el recurso sea correctamente categorizado por el sistema y resulte de utilidad al técnico orientador: **denominación del recurso, descripción, modalidad, duración, número de plazas, gratuidad, fechas de impartición y enlace externo** para inscripción del demandante. Toda modificación queda registrada en un **historial de auditoría** que permite al coordinador del SAE revisar cambios y trazar responsabilidades.

---

## 3. PANEL DE COORDINACIÓN

Esta interfaz está destinada al **personal coordinador de oficina del SAE** y proporciona herramientas de **supervisión, validación y explotación analítica** sobre la totalidad de la información del sistema.

### 3.1. Dashboard ejecutivo con indicadores clave

![Dashboard del panel de coordinación con métricas](screenshots/07-coordinador-dashboard.png)

El dashboard de entrada muestra los **indicadores principales del sistema en tiempo real**: número de servicios de la Cartera del SAE incorporados, etiquetas configuradas, entidades registradas, **entidades pendientes de revisión** (señalizadas en color naranja cuando existen casos pendientes), recursos activos y volumen de búsquedas en los últimos siete días. La tabla inferior centraliza las **entidades que requieren actuación inmediata del coordinador**, facilitando una gestión por excepción eficiente.

### 3.2. Gestión integral de entidades colaboradoras

![Listado de entidades con sus estados administrativos](screenshots/08-coordinador-entidades.png)

Esta vista presenta el **registro completo de entidades colaboradoras**, con filtros por estado administrativo. Para cada entidad se muestra su denominación, tipo, municipio, estado actual y número de recursos activos. El coordinador puede acceder al detalle de cualquier entidad pulsando sobre su registro, así como aplicar filtros para obtener vistas focalizadas según necesidad.

### 3.3. Detalle de entidad y cambio de estado administrativo

![Detalle de una entidad con panel lateral de gestión del estado](screenshots/09-coordinador-detalle.png)

Al seleccionar una entidad, el sistema despliega un **panel lateral** con su información completa: datos institucionales, contacto principal, oficina del SAE responsable, listado de recursos asociados y, en la parte inferior, los **controles para modificar su estado administrativo**, incluyendo un campo de notas internas que registra el motivo del cambio. Esta funcionalidad permite formalizar el flujo de validación, revisión y comunicación de avisos a entidades de forma sistemática y trazable.

### 3.4. Histórico de búsquedas y analítica de resolución

![Historial de búsquedas con porcentajes por capa de resolución](screenshots/10-coordinador-busquedas.png)

La vista de **histórico de búsquedas** proporciona al coordinador información estratégica sobre cómo se está utilizando la herramienta y, lo que es más relevante, sobre **dónde están los huecos del catálogo de etiquetas**. Las métricas superiores muestran el porcentaje de búsquedas resueltas en cada una de las tres capas del motor (etiqueta, búsqueda de texto completo o sin resolución), permitiendo identificar términos no contemplados que requieren actualización del diccionario. El log detallado registra cada consulta, su tiempo de resolución y el resultado obtenido.

---

## 4. CONSIDERACIONES TÉCNICAS RELEVANTES

**Coste de infraestructura.** El sistema desplegado opera íntegramente sobre niveles gratuitos permanentes de las plataformas utilizadas. El coste mensual de operación, dentro de los umbrales previstos para la fase piloto, es de **0 €**.

**Tiempos de respuesta.** En las pruebas realizadas sobre el entorno productivo, las consultas se resuelven en una mediana inferior a **300 milisegundos** desde el momento en que el orientador termina de escribir el término hasta la presentación de resultados.

**Seguridad y protección de datos.** El sistema no almacena datos personales de demandantes de empleo. Las únicas categorías de datos personales tratadas corresponden a los contactos de las entidades colaboradoras, registrados con su consentimiento expreso en el marco de su colaboración formal con el SAE.

**Apertura y auditabilidad.** El código fuente íntegro del sistema se encuentra publicado bajo licencia MIT, lo que permite su revisión técnica completa por los servicios competentes de la Junta de Andalucía y elimina cualquier riesgo de dependencia tecnológica frente a un único proveedor.

**Escalabilidad.** La arquitectura serverless utilizada permite escalar automáticamente la herramienta hasta cubrir la totalidad de oficinas del SAE en Andalucía sin necesidad de provisión adicional de infraestructura.

---

*El presente anexo forma parte integrante del Informe Ejecutivo de Integración del Sistema Satélite de Recursos en SILA y se aporta con carácter ilustrativo a efectos de demostrar el grado de madurez funcional del prototipo desarrollado.*

*Mayo de 2026.*
