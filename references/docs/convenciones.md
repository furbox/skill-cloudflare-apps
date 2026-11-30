# Convenciones de proyectos

_Última revisión: 2026-11-30._

## 1. Dónde viven los proyectos

Todo proyecto vive dentro de `proyectos/` en la raíz del repo. Nada de proyectos fuera de ahí: ni carpetas sueltas en la raíz, ni un proyecto dentro de otro proyecto.

```text
proyectos/
  web-clinica-dental/
  app-taller-mecanico/
  web-app-sistema-contable/
```

## 2. Nombres

Todo proyecto usa un prefijo obligatorio que indica su tipo: `web-` para una web, `app-` para una app, o `web-app-` para los dos cuando son el mismo proyecto. El resto del nombre va en kebab-case, con el nombre del cliente o del proyecto, sin acentos ni espacios.

| Ejemplo | Correcto | Por qué |
|---|---|---|
| `web-clinica-dental` | Sí | Prefijo `web-` + kebab-case, sin acentos ni espacios. |
| `app-taller-mecanico` | Sí | Prefijo `app-` + nombre del proyecto en kebab-case. |
| `web-app-sistema-contable` | Sí | Prefijo `web-app-`: web y app son el mismo proyecto. |
| `clinica-dental` | No | Le falta el prefijo `web-`, `app-` o `web-app-`. |
| `web-Clinica Dental` | No | Tiene mayúsculas y espacios; usá kebab-case: `web-clinica-dental`. |
| `web-clínica-dental` | No | Tiene acento; los nombres van sin acentos. |
| `app_sistema_contable` | No | Usa guiones bajos; usá guiones medios (kebab-case). |

Un proyecto combinado se ve así. Dentro de `web/` y `app/` ya no se repite el prefijo:

```text
proyectos/web-app-sistema-contable/
  web/
  app/
```

Regla: si el proyecto se divide en dos proyectos distintos, se separa en `web-…` y `app-…` como dos carpetas independientes dentro de `proyectos/`.

## 3. Estructura de una web

### 3a. Web con HTML + Tailwind

```text
proyectos/web-clinica-dental/
  index.html
  css/
  js/
  img/
  wrangler.jsonc
  README.md
  TAREAS.md
```

| Archivo | Qué hace |
|---|---|
| `index.html` | Página principal y punto de entrada de la web. |
| `css/` | Estilos propios y salida compilada de Tailwind. |
| `js/` | Scripts de cliente (menús, formularios, Alpine si hace falta). |
| `img/` | Imágenes y recursos gráficos de la web. |
| `wrangler.jsonc` | Configuración del deploy con `assets` apuntando a la carpeta publicada. |
| `README.md` | Documentación mínima del proyecto (ver sección 8). |
| `TAREAS.md` | Lista de tareas del proyecto; se crea primero (ver sección 7). |

### 3b. Web con Astro en JavaScript

```text
proyectos/web-clinica-dental/
  src/
    pages/
    components/
    layouts/
    styles/
  public/
  astro.config.mjs
  wrangler.jsonc
  README.md
  TAREAS.md
```

| Archivo/carpeta | Qué hace |
|---|---|
| `src/pages/` | Páginas y rutas del sitio. |
| `src/components/` | Componentes reutilizables. |
| `src/layouts/` | Plantillas que envuelven las páginas. |
| `src/styles/` | Estilos globales y de Tailwind. |
| `public/` | Archivos estáticos que se copian tal cual al deploy. |
| `astro.config.mjs` | Configuración de Astro. |
| `wrangler.jsonc` | Configuración del deploy con `assets` apuntando a la salida (`dist/`). |
| `README.md` | Documentación mínima del proyecto (ver sección 8). |
| `TAREAS.md` | Lista de tareas del proyecto; se crea primero (ver sección 7). |

## 4. Estructura de una app (tipo MVC)

```text
proyectos/app-taller-mecanico/
  wrangler.jsonc
  package.json
  README.md
  TAREAS.md
  public/
  migrations/
  test/
  src/
    index.js
    config.js
    routes.js
    controllers/
    models/
    views/
      layouts/
      clientes/
    middleware/
    services/
```

| Archivo/carpeta | Qué hace | Equivalente en PHP/MVC |
|---|---|---|
| `src/index.js` | Entrada: crea la app Hono y monta middlewares y rutas. | `public/index.php` / front controller. |
| `src/config.js` | Constantes y lectura de `env` (D1, R2, claves, entorno). | `config/` de Laravel/Symfony. |
| `src/routes.js` | Mapea URLs a controladores. | `routes/web.php`. |
| `src/controllers/` | Reciben el request, llaman a modelos/servicios y eligen la vista. | Controladores. |
| `src/models/` | Acceso a D1: consultas y validación de datos; siempre filtrando por `tenant_id`. | Modelos. |
| `src/views/` | Vistas JSX: `layouts/` con el marco común y una carpeta por entidad. | Vistas / Blade / Twig. |
| `src/middleware/` | Sesión, tenant y protección de rutas. | Middleware. |
| `src/services/` | Lo que no es ni modelo ni vista: email con Resend, PDFs, cálculos. | Servicios / librerías. |
| `public/` | Tailwind compilado, `htmx.min.js`, Alpine e imágenes. | `public/` con assets. |
| `migrations/` | SQL de D1, una migración por cambio de esquema. | Migraciones. |
| `test/` | Pruebas del proyecto. | `tests/`. |
| `wrangler.jsonc` | Configuración del Worker, assets y bindings (D1, R2, KV). | Configuración del servidor. |
| `package.json` | Dependencias y scripts. | `composer.json`. |

### Contratos de capas (qué sí y qué no)

| Capa | Sí puede | No puede |
| --- | --- | --- |
| `src/routes.js` | Mapear URL → controlador (+ middlewares) | Lógica, SQL, HTML |
| `src/controllers/` | Orquestar: request → modelo/servicio → vista | SQL directo, HTML inline, lógica reusable (va en servicios) |
| `src/models/` | Acceso D1 de su entidad, siempre con `tenant_id` | HTTP, vistas, lógica de negocio compleja (va en servicios) |
| `src/services/` | Lógica reusable compartida (hash, email, cálculos, PDFs) | Request/response, SQL directo (usa modelos), HTML |
| `src/views/` | Solo presentación con datos listos | Queries, lógica de negocio, acceso a `env` |
| `src/middleware/` | Transversal: sesión, tenant, auth | Lógica de negocio |
| `src/config.js` | Leer `env` + constantes | Todo lo demás |

Reuso (DRY): si dos controladores necesitan lo mismo → un servicio; copiar bloques entre archivos está prohibido; el layout compartido va en `views/layouts/` y las clases CSS compartidas en `public/css/styles.css` (mostradas en `public/galeria.html`).

Bien (el controlador orquesta, el modelo consulta, el servicio envía):

```js
// El controlador pide datos al modelo y el envío al servicio.
const user = await usuariosModel.porEmail(db, tenantId, email);
await emailService.enviarBienvenida(user.email);
return c.html(VistaOk({ user }));
```

Mal (SQL dentro del controlador):

```js
// NO hacer: el SQL vive en el modelo, no en el controlador.
const user = await db.prepare("SELECT * FROM usuarios WHERE email = ?").bind(email).first();
```

Regla de flujo: request → middleware → ruta → controlador → modelo/servicio → vista → respuesta HTML; las capas solo se comunican con sus vecinas según estos contratos.

## 5. Estructura combinada

```text
proyectos/web-app-sistema-contable/
  README.md
  TAREAS.md
  web/
  app/
```

`README.md` y `TAREAS.md` viven en la raíz del combinado. `web/` usa la estructura 3a o 3b, y `app/` usa la estructura 4.

## 6. Documentación

Todo en español: README, TAREAS, comentarios y nombres de secciones. Nombres de archivos, carpetas, funciones y variables en inglés.

Cada archivo de código lleva al inicio una cabecera obligatoria en español, de 2 a 4 líneas: qué hace, de dónde se usa y de qué depende.

Ejemplo para `src/index.js`:

```js
// Punto de entrada de la app: crea la app Hono y monta middlewares y rutas.
// Lo usa Wrangler como entrypoint del Worker.
// Depende de config.js, routes.js y middleware/.
```

Ejemplo para `src/controllers/clientesController.js`:

```js
// Controlador de clientes: lista, crea y borra clientes del tenant actual.
// Lo usan las rutas definidas en src/routes.js.
// Depende de models/clientesModel.js y de views/clientes/.
```

## 7. TAREAS.md primero

Al crear un proyecto, lo primero es `TAREAS.md`. Se actualiza en cada cambio: cada tarea nueva o terminada queda registrada ahí antes y después del cambio.

Estructura fija, siempre en este orden:

Plantilla:

```markdown
# Tareas — <nombre-del-proyecto>

## Objetivo

Qué se quiere lograr con este proyecto, en una o dos frases.

## Tipo

web / app / web-app.

## Stack

Tecnologías usadas (por ejemplo: HTML + Tailwind, Astro, Hono + D1 + HTMX + Alpine, Resend).

## Tareas

- [ ] Primera tarea pendiente
- [x] Tarea ya terminada

## Decisiones

- Fecha + decisión tomada y por qué.

## Historial de cambios

- 2026-11-30: se creó el proyecto con su TAREAS.md inicial.
```

## 8. README.md por proyecto

Todo proyecto trae un `README.md` (en el combinado vive en la raíz, ver sección 5) con este mínimo obligatorio:

- Qué es el proyecto.
- Tipo: web, app o web-app.
- Stack usado.
- Cómo correrlo en local.
- Cómo deployar.
- Estructura de carpetas, con una línea por carpeta.
- Enlace a `TAREAS.md`.

## 9. Relación con el skill

El skill `crear-proyecto-cloudflare` (`.agents/skills/crear-proyecto-cloudflare/` ([GitHub](https://github.com/furbox/skill-cloudflare-apps))) aplica estas convenciones al crear un proyecto; criterios para elegir tipo de proyecto en [cuando-usar-cada-stack.md](./cuando-usar-cada-stack.md) y decisiones del stack en [stack.md](./stack.md).
