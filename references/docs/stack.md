# Stack para webs estáticas y apps en Cloudflare (plan gratis)

Documento de decisión. Los límites citados están en [`cloudflare-free-tier.md`](./cloudflare-free-tier.md) (verificados el 30-nov-2026 contra `cloudflare/cloudflare-docs`). Lo marcado con ⚠️ no quedó confirmado en esa consulta.

## 1. Perfil y requisitos

Perfil objetivo: desarrolladores que crean sitios web para clientes, en su mayoría estáticos, con algunas aplicaciones dinámicas. Herramientas habituales: PHP, Node.js, HTML, CSS con Tailwind y Bun como entorno local. Para sitios estáticos se usa HTML o Astro; para aplicaciones, Hono en el backend con JavaScript en el frontend.

| Necesidad | Frecuencia | Impacto en el stack |
|---|---|---|
| Paneles admin con CRUD | Sí | HTML renderizado en servidor + formularios |
| Formularios con envío de email | Sí | Ver restricción de Email Service en Free (sección 7) |
| Sitios editables por el cliente | Poco | CRUD simple sobre D1; sin CMS pesado |
| Interfaces con mucha interacción | Quizás | HTMX + Alpine como base; islas solo donde haga falta |
| Login de usuarios finales | Sí | Sesiones propias en Hono + D1 |
| Todo en la cuenta del desarrollador | Sí | Cuotas Free son por cuenta: ver sección 8 |
| Tiempo real | Sí | Durable Objects + WebSockets |
| Archivos | No grandes | R2 |

## 2. Reglas de Cloudflare que definen la arquitectura

1. **El runtime es `workerd`, no Bun ni Node ni PHP.** El código corre en aislados de V8 con Web APIs estándar (`fetch`, `Request`, `Response`). Bun queda como herramienta local (`bun install`, `bun test`, scripts) y `wrangler dev` para correr en local. PHP solo correría en Containers (pago).
2. **Los assets estáticos son gratis e ilimitados.** Todo HTML, CSS, JS compilado e imagen va como asset; el Worker solo atiende rutas dinámicas.
3. **10 ms de CPU por invocación.** Hono encaja por ser mínimo y no hacer trabajo extra; los frameworks SSR pesados (Next.js) quedan fuera del presupuesto.
4. **Las cuotas del plan Free son por cuenta, no por proyecto.** Con todo en una cuenta: 100.000 req/día de Workers compartidos entre todos los proyectos, 10 bases D1, 1.000 escrituras KV/día, 5 GB de Durable Objects, 100 Workers, 50 aplicaciones custom en Access, 50 usuarios de Zero Trust Free (⚠️ según la página de planes).
5. **Email Sending en Free solo entrega a direcciones verificadas de la cuenta.** Ver sección 7.

## 3. Stack propuesto

### Webs estáticas (dos niveles)

- **Landing / 1 a 5 páginas:** HTML + Tailwind (CLI standalone o vía Bun) deployado como assets de un Worker.
- **Sitios con layout repetido, blog, i18n o colecciones:** Astro escrito en JavaScript, salida estática, mismo deploy. El adapter de Cloudflare solo si alguna página necesita SSR.

### Apps (un Worker por proyecto = backend + front)

- **Backend:** Hono en **JavaScript con JSX**. Wrangler compila `.jsx` con esbuild; cero tipos. Si se quiere autocompletado en `c.env`, alcanza un `@typedef` en JSDoc para `Bindings`. TypeScript con `"strict": false` es la puerta abierta si algún día hace falta; no es requisito.
- **Frontend:** HTML renderizado en el servidor con `hono/jsx` + **HTMX** (asset estático) para la interactividad + **Alpine.js** para estado de cliente (dropdowns, modales, toggles). Islas con Preact o Vue vía Vite solo en las vistas que lo exijan.
- **EJS:** funciona (`ejs.render` en memoria, sin `fs`), pero no se recomienda: templates como strings, sin componentes; `hono/jsx` y `hono/html` hacen lo mismo de forma nativa y componible.
- **Datos:** D1 para todo lo relacional; KV solo para lectura intensiva de datos que casi no cambian (1.000 escrituras/día es el cuello); R2 para archivos, con URLs firmadas; Durable Objects para tiempo real.
- **Layout por proyecto:** `/public` (Tailwind compilado, `htmx.min.js`, Alpine) + `src/index.js` (Hono) + `wrangler.jsonc`. Deploy con `wrangler deploy`.
- **Adopción progresiva:** arrancar con páginas y formularios con recarga completa (Post → Redirect → Get) y sumar atributos `hx-*` a medida que haga falta, sin reescribir nada.

## 4. HTMX: qué es y por qué encaja

**Qué es.** Una librería JavaScript pequeña (~14 kB minificada), licencia Zero-Clause BSD, versión 2.0.11 (verificada el 30-nov-2026). Se carga como un `<script>` y no tiene build. En lugar de escribir JavaScript que llama a una API JSON y manipula el DOM, se ponen atributos `hx-*` en el HTML y **el servidor responde con HTML**, que HTMX intercambia en la página.

Atributos principales:

- `hx-get`, `hx-post`, `hx-put`, `hx-patch`, `hx-delete`: la petición que se hace y a qué URL.
- `hx-trigger`: qué la dispara (`click`, `submit`, `change`, `keyup changed`, `every 5s`, etc.).
- `hx-target`: qué elemento recibe la respuesta.
- `hx-swap`: cómo se inserta (`innerHTML`, `outerHTML`, `beforeend`, `none`).
- `hx-vals`, `hx-headers`, `hx-params`: datos extra o filtrados.
- Extensiones oficiales en `htmx.org/extensions/`: `ws` (WebSocket), `sse` (Server-Sent Events), `head-support`, `loading-states`, `response-targets`, `alpine-morph`, `morphdom-swap`, `path-params`, `client-side-templates`, `class-tools`, `invalidate`, `multi-swap`.

**Flujo típico con Hono.** `GET /clientes` devuelve la página completa. El botón "Guardar" del formulario lleva `hx-post="/clientes"` y `hx-target="#tabla"`; Hono valida, inserta en D1 y devuelve el fragmento de la tabla actualizada; HTMX lo swappea. Un borrado es `hx-delete="/clientes/42"` con `hx-target="closest tr"` y `hx-swap="delete"`.

**Por qué encaja en este proyecto.** Es el modelo petición → HTML, no hay SPA ni build de frontend, el HTML que viaja es chico y el CPU por request se mantiene lejos de los 10 ms. La lógica vive en el servidor.

**Cuándo no alcanza.** Interfaces muy ricas (drag and drop complejo, edición en canvas, grillas con miles de celdas). Ahí se agrega una isla (Preact/Vue) para esa vista, y HTMX sigue manejando el resto. Por eso la base es HTMX + Alpine y las islas son la excepción.

### 4.1 Alternativas consideradas

| Opción | Cómo funciona | Interactividad | Trabajo | CPU en Free | Veredicto |
|---|---|---|---|---|---|
| **A. HTMX + Alpine** | Servidor devuelve fragmentos de HTML; atributos `hx-*` | Alta (parcial, sin recargar) | Bajo | Mínimo | **Elegida** |
| **B. Hotwire Turbo + Stimulus** | HTML over the wire de Rails: navegación que se siente SPA, Turbo Frames y Turbo Streams | Alta | Bajo-medio (más convenciones y headers) | Mínimo | Alternativa válida, más opinionated |
| **C. SSR clásico con recarga completa** | Solo `hono/jsx`; Post → Redirect → Get | Baja (recarga en cada acción) | El más bajo | Mínimo | Forma de arrancar; HTMX se agrega encima |
| **D. SPA + API** | Vite + Preact/Vue como assets; Hono responde JSON | Muy alta | Alto (dos apps, estado, rutas, auth) | Mínimo (assets gratis) | Solo si casi todo es interfaz rica; se usa como isla por vista |
| **E. Astro + islas + Hono API** | Sitio de contenido con widgets interactivos | Media | Medio | Bajo | Para sitios de contenido, no para paneles |
| **F. Meta-frameworks SSR** (SvelteKit, Nuxt, React Router) | Framework full-stack sobre Workers | Alta | Medio-alto | ⚠️ SSR suele pasar los 10 ms en páginas no triviales | Descartada para Free |

Si la sintaxis JSX no encaja: `hono/html` (template literals) o `eta` (sintaxis tipo EJS, corre en Workers).

## 5. Tiempo real

- **Durable Objects con WebSockets.** El Worker recibe el upgrade y lo delega al Durable Object; HTMX conecta con la extensión `ws` (`hx-ws`). Para notificaciones unidireccionales, la extensión `sse`.
- Cuotas Free por cuenta: 100.000 req/día (cada mensaje cuenta), 13.000 GB-s/día, 5 GB de storage. Alcanza para paneles y notificaciones de volumen bajo; dimensionar si el tiempo real es masivo.

## 6. Login de usuarios finales

- Sesiones con cookie firmada (`hono/cookie`, `setSignedCookie`, HMAC de Web Crypto) + tablas `users` y `sessions` en D1. Hash de contraseñas con PBKDF2 de Web Crypto (nativo; bcrypt y argon2 en Workers requieren WASM).
- El rol de administración usa el mismo mecanismo con rol `admin`. Cloudflare Access queda reservado para acceso interno: por el límite de 50 aplicaciones custom y 50 usuarios de Zero Trust Free, no escala para dar Access a cada cliente.

## 7. Email

- **Formularios que envían a una casilla propia o del cliente:** Email Service en Free alcanza, porque el destino es una dirección verificada de la cuenta. Cuota diaria dinámica.
- **Emails a usuarios arbitrarios (registro, reset de clave):** Free no lo permite. Opciones: (a) Workers Paid, US$5/mes en la cuenta, 3.000 emails/mes incluidos y luego US$0.35/1.000; (b) un proveedor externo con free tier llamado por HTTP desde el Worker (por ejemplo Resend: 3.000/mes y 100/día).

**Decisión (2026-11-30): proveedor externo.** Valores verificados en las páginas de precios ese día:

| Proveedor | Free tier | Notas |
|---|---|---|
| **Resend** | 3.000 emails/mes, 100/día | Elegido. API HTTP simple; requiere dominio propio (DKIM) |
| Brevo | Plan free permanente, sin tarjeta | ⚠️ Número diario no capturado (histórico: 300/día) |
| MailerSend / Postmark | Tienen plan free | ⚠️ Números no capturados |

La llamada HTTP se hace desde el Worker; la espera de red no cuenta como CPU (Workers factura CPU time y la duración es libre en Free). Al pasar a Workers Paid (US$5/mes), los 3.000 emails/mes incluidos reemplazan al proveedor externo.

## 8. Todo en una cuenta: implicancias y opciones

- **Webs estáticas:** sin problema. Assets ilimitados y hasta 100 Workers.
- **Apps dinámicas:** las cuotas son compartidas. Un pico de un cliente puede provocar `Error 1027` en todas, y hay un máximo de 10 bases D1 por cuenta.
- Opciones:
  - **A. Todo en tu cuenta.** Válido para estáticas y para pocas apps chicas; separar clientes en una misma base con prefijos solo si se pasa de 10 bases.
  - **B. Una cuenta por cliente** con el desarrollador como administrador/miembro. Cada app tiene sus cuotas gratis propias, un pico no afecta a los demás y el cliente paga su dominio. Es lo recomendado para apps dinámicas con clientes.
  - **C. Workers Paid en tu cuenta** cuando el volumen de alguna app lo justifique.
- **Decisión: operar solo con la cuenta del desarrollador.** Consecuencia: diseño multi-tenant desde el día uno, con `tenant_id` en todas las tablas (hay un máximo de 10 bases D1 por cuenta), un Worker por cliente compartiendo una base (o un Worker compartido), y seguimiento del consumo diario de requests en el dashboard.

## 9. Sitios editables por el cliente (poco frecuentes)

Contenido en D1 + un admin Hono/HTMX con CRUD. El sitio estático lee un JSON del Worker en build time, o ese sitio puntual se renderiza en el Worker (SSR) con las mismas rutas.

## 10. Decisiones

| Decisión | Estado |
|---|---|
| Lenguaje: JavaScript, sin TypeScript | Cerrada |
| Cuenta: solo la del desarrollador; se pagará cuando el volumen lo pida | Cerrada |
| Email a usuarios finales: proveedor externo con free tier (Resend) | Cerrada |
| Frontend: HTMX + Alpine, islas por excepción, adopción progresiva | Cerrada |
| Plantilla base de los proyectos: la crea el skill `crear-proyecto-cloudflare` ([GitHub](https://github.com/furbox/skill-cloudflare-apps)) siguiendo `convenciones.md` | Cerrada |

## 11. Fuentes

- Límites de Cloudflare: [`cloudflare-free-tier.md`](./cloudflare-free-tier.md).
- HTMX: <https://htmx.org/>, <https://htmx.org/extensions/>, <https://htmx.org/extensions/ws/>, <https://htmx.org/extensions/sse/>, <https://github.com/bigskysoftware/htmx> (LICENSE: Zero-Clause BSD; `package.json` de htmx en GitHub: 2.0.11; verificados el 30-nov-2026).
- Hono: <https://hono.dev/>.
- Resend: <https://resend.com/pricing> (3.000/mes, 100/día; verificado el 30-nov-2026). Brevo: <https://www.brevo.com/pricing/> (plan free permanente; número diario no capturado).
- Opciones de frontend: evaluación propia sobre los límites de `cloudflare-free-tier.md`; Hotwire: <https://turbo.hotwired.dev/>.
- Convenciones de proyectos: [convenciones.md](./convenciones.md) y [cuando-usar-cada-stack.md](./cuando-usar-cada-stack.md).
- Skill: `SKILL.md` (raíz de este repositorio) ([GitHub](https://github.com/furbox/skill-cloudflare-apps)).
