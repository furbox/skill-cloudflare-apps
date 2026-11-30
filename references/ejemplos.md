# Examples for the crear-proyecto-cloudflare skill

Good and bad cases for pinning type, name and report. If a real case does not fit here, it goes to `pruebas.md` as a new scenario.

`<ruta-a-la-skill>` is the directory where the skill lives (the `crear-proyecto-cloudflare` folder, as project or user skill).

## Valid and invalid names

| Name | Valid | Why |
| --- | --- | --- |
| `web-clinica-dental` | Yes | `web-` prefix + kebab-case, no accents or spaces. |
| `app-taller-mecanico` | Yes | `app-` prefix + project name in kebab-case. |
| `web-app-sistema-contable` | Yes | `web-app-` prefix: web and app are the same project. |
| `clinica-dental` | No | Missing the `web-`, `app-` or `web-app-` prefix. |
| `web-Clinica Dental` | No | Has capitals and spaces; use `web-clinica-dental`. |
| `web-clínica-dental` | No | Has an accent; names go without accents. |
| `app_sistema_contable` | No | Uses underscores; use hyphens (kebab-case). |
| `web-tienda` with type `app` | No | The prefix does not match the type; `scaffold.sh` exits 2. |

## Types with checklist outcome

- "I want a website for the clinic, just informational" → type `web`; tree with `public/index.html`, `public/css/styles.css`, `wrangler.jsonc`.
- "I need an app with shifts and users" → type `app`; tree with `src/`, `migrations/`, `test/`, `public/` and D1 with `tenant_id`.
- "The gym website and system are the same project" → type `web-app`; `TAREAS.md` and `README.md` at the root, web layout under `web/` and app layout under `app/`.
- "Do it with Astro" → still type `web`, but with the manual variant from `flujo-de-creacion.md` (no automatic scaffold).

## Combined example

Request: "Create the website for the Los Trigales bakery".

1. Type `web`, name `web-panaderia-los-trigales` (no accents).
2. Stand in the project root (or inside its `proyectos/`) and run `bash <ruta-a-la-skill>/scripts/scaffold.sh web web-panaderia-los-trigales` → exits 0 and prints the tree.
3. Complete `TAREAS.md` (Objective, Type, Stack) and `README.md`.
4. `bash <ruta-a-la-skill>/scripts/validar-cabeceras.sh proyectos/web-panaderia-los-trigales` (or `web-panaderia-los-trigales` if already inside `proyectos/`) → `Cabeceras OK (N archivos)`.
5. Report: created tree, both exit codes 0, next steps (`bun install`, `wrangler dev`).

## Counterexamples: do NOT activate the skill

- "Deploy the taller app to production" → it is a deploy, not a creation; the skill does not activate.
- "Add email login to app-taller-mecanico" → it is a feature on an existing project; the skill does not activate.
