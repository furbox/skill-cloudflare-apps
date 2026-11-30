# Project conventions

_Last review: 2026-11-30._

## 1. Where projects live

Every project lives inside `proyectos/` at the repo root. No projects outside it: no loose folders at the root, no project inside another project.

```text
proyectos/
  web-clinica-dental/
  app-taller-mecanico/
  web-app-sistema-contable/
```

## 2. Names

Every project uses a mandatory prefix stating its type: `web-` for a website, `app-` for an app, or `web-app-` for both when they are the same project. The rest of the name goes in kebab-case, with the client or project name, no accents or spaces.

| Example | Correct | Why |
|---|---|---|
| `web-clinica-dental` | Yes | `web-` prefix + kebab-case, no accents or spaces. |
| `app-taller-mecanico` | Yes | `app-` prefix + project name in kebab-case. |
| `web-app-sistema-contable` | Yes | `web-app-` prefix: web and app are the same project. |
| `clinica-dental` | No | Missing the `web-`, `app-` or `web-app-` prefix. |
| `web-Clinica Dental` | No | Has capitals and spaces; use kebab-case: `web-clinica-dental`. |
| `web-clínica-dental` | No | Has an accent; names go without accents. |
| `app_sistema_contable` | No | Uses underscores; use hyphens (kebab-case). |

A combined project looks like this. Inside `web/` and `app/` the prefix is not repeated:

```text
proyectos/web-app-sistema-contable/
  web/
  app/
```

Rule: if the project splits into two distinct projects, separate into `web-…` and `app-…` as two independent folders inside `proyectos/`.

## 3. Structure of a web

### 3a. Web with HTML + Tailwind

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

| File | What it does |
|---|---|
| `index.html` | Homepage and entry point of the web. |
| `css/` | Own styles and compiled Tailwind output. |
| `js/` | Client scripts (menus, forms, Alpine if needed). |
| `img/` | Web images and graphic assets. |
| `wrangler.jsonc` | Deploy config with `assets` pointing at the published folder. |
| `README.md` | Minimum project documentation (see section 8). |
| `TAREAS.md` | Project task list; created first (see section 7). |

### 3b. Web with Astro in JavaScript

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

| File/folder | What it does |
|---|---|
| `src/pages/` | Site pages and routes. |
| `src/components/` | Reusable components. |
| `src/layouts/` | Templates wrapping the pages. |
| `src/styles/` | Global and Tailwind styles. |
| `public/` | Static files copied as is to the deploy. |
| `astro.config.mjs` | Astro configuration. |
| `wrangler.jsonc` | Deploy config with `assets` pointing at the output (`dist/`). |
| `README.md` | Minimum project documentation (see section 8). |
| `TAREAS.md` | Project task list; created first (see section 7). |

## 4. Structure of an app (MVC style)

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

| File/folder | What it does | PHP/MVC equivalent |
|---|---|---|
| `src/index.js` | Entry: creates the Hono app and mounts middlewares and routes. | `public/index.php` / front controller. |
| `src/config.js` | Constants and `env` reading (D1, R2, keys, environment). | `config/` in Laravel/Symfony. |
| `src/routes.js` | Maps URLs to controllers. | `routes/web.php`. |
| `src/controllers/` | Receive the request, call models/services and pick the view. | Controllers. |
| `src/models/` | D1 access: queries and data validation; always filtering by `tenant_id`. | Models. |
| `src/views/` | JSX views: `layouts/` with the common frame and one folder per entity. | Views / Blade / Twig. |
| `src/middleware/` | Session, tenant and route protection. | Middleware. |
| `src/services/` | What is neither model nor view: email with Resend, PDFs, calculations. | Services / libraries. |
| `public/` | Compiled Tailwind, `htmx.min.js`, Alpine and images. | `public/` with assets. |
| `migrations/` | D1 SQL, one migration per schema change. | Migrations. |
| `test/` | Project tests. | `tests/`. |
| `wrangler.jsonc` | Worker, assets and bindings config (D1, R2, KV). | Server configuration. |
| `package.json` | Dependencies and scripts. | `composer.json`. |

### Layer contracts (what each layer can and cannot do)

| Layer | It can | It cannot |
| --- | --- | --- |
| `src/routes.js` | Map URL → controller (+ middlewares) | Logic, SQL, HTML |
| `src/controllers/` | Orchestrate: request → model/service → view | Direct SQL, inline HTML, reusable logic (goes in services) |
| `src/models/` | D1 access for its entity, always with `tenant_id` | HTTP, views, complex business logic (goes in services) |
| `src/services/` | Shared reusable logic (hash, email, calculations, PDFs) | Request/response, direct SQL (uses models), HTML |
| `src/views/` | Presentation only with ready data | Queries, business logic, `env` access |
| `src/middleware/` | Cross-cutting: session, tenant, auth | Business logic |
| `src/config.js` | Read `env` + constants | Everything else |

Reuse (DRY): if two controllers need the same thing → one service; copying blocks between files is forbidden; the shared layout goes in `views/layouts/` and shared CSS classes in `public/css/styles.css` (showcased in `public/galeria.html`).

Good (the controller orchestrates, the model queries, the service sends):

```js
// The controller asks the model for data and the service for sending.
const user = await usuariosModel.porEmail(db, tenantId, email);
await emailService.enviarBienvenida(user.email);
return c.html(VistaOk({ user }));
```

Bad (SQL inside the controller):

```js
// DON'T: SQL lives in the model, not in the controller.
const user = await db.prepare("SELECT * FROM usuarios WHERE email = ?").bind(email).first();
```

Flow rule: request → middleware → route → controller → model/service → view → HTML response; layers only talk to their neighbors under these contracts.

## 5. Combined structure

```text
proyectos/web-app-sistema-contable/
  README.md
  TAREAS.md
  web/
  app/
```

`README.md` and `TAREAS.md` live at the combined root. `web/` uses structure 3a or 3b, and `app/` uses structure 4.

## 6. Documentation

Everything in English: README, TAREAS, comments and section names. File, folder, function and variable names in English.

Every code file carries at the top a mandatory header in English, 2 to 4 lines: what it does, where it is used, what it depends on.

Example for `src/index.js`:

```js
// App entry point: creates the Hono app and mounts middlewares and routes.
// Used by Wrangler as the Worker entrypoint.
// Depends on config.js, routes.js and middleware/.
```

Example for `src/controllers/clientesController.js`:

```js
// Clients controller: lists, creates and deletes the current tenant's clients.
// Used by the routes defined in src/routes.js.
// Depends on models/clientesModel.js and views/clientes/.
```

## 7. TAREAS.md first

When creating a project, `TAREAS.md` comes first. It is updated on every change: each new or finished task is recorded there before and after the change.

Fixed structure, always in this order:

Template:

```markdown
# Tareas — <nombre-del-proyecto>

## Objetivo

What the project wants to achieve, in one or two sentences.

## Tipo

web / app / web-app.

## Stack

Technologies used (for example: HTML + Tailwind, Astro, Hono + D1 + HTMX + Alpine, Resend).

## Tareas

- [ ] First pending task
- [x] Finished task

## Decisiones

- Date + decision made and why.

## Historial de cambios

- 2026-11-30: the project was created with its initial TAREAS.md.
```

## 8. README.md per project

Every project ships a `README.md` (in the combined one it lives at the root, see section 5) with this mandatory minimum:

- What the project is.
- Type: web, app or web-app.
- Stack used.
- How to run it locally.
- How to deploy.
- Folder structure, one line per folder.
- Link to `TAREAS.md`.

## 9. Relationship with the skill

The `crear-proyecto-cloudflare` skill (`.agents/skills/crear-proyecto-cloudflare/` ([GitHub](https://github.com/furbox/skill-cloudflare-apps))) applies these conventions when creating a project; criteria for choosing a project type in [cuando-usar-cada-stack.md](./cuando-usar-cada-stack.md) and stack decisions in [stack.md](./stack.md).
