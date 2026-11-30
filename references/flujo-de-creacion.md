# Project creation flow

Detailed recipe for creating a project with the `crear-proyecto-cloudflare` skill.
Read alongside the project documents before creating anything: use `references/docs/` if present inside the skill; otherwise `docs/` at the current project root (`docs/convenciones.md`, `docs/cuando-usar-cada-stack.md`, `docs/stack.md`, `docs/cloudflare-free-tier.md`).

The script generates the scaffold for the standard types; the agent
only completes `TAREAS.md` and `README.md` and creates nothing else by hand for those
types. Single rule: stand in the project root or inside its `proyectos/` folder
and run `bash <ruta-a-la-skill>/scripts/scaffold.sh <tipo> <nombre>`,
where `<ruta-a-la-skill>` is the skill directory; it creates under `$PWD/proyectos`,
or under `$PWD` if you are already inside `proyectos/`. If you are inside another
project folder, pass `--root` with the explicit path to `proyectos/`. The Astro variant (b) stays manual because it requires `bun create`.

## (a) Web with HTML + Tailwind (via script)

1. Stand in the project root or inside its `proyectos/` folder and run `bash <ruta-a-la-skill>/scripts/scaffold.sh web web-<nombre>` (creates under `$PWD/proyectos`, or under `$PWD` if already in `proyectos/`; add `--root <dir>` only in tests or from another folder).
2. The script creates `proyectos/web-<nombre>/` with `TAREAS.md`, `README.md`, `wrangler.jsonc`, `public/index.html`, `public/css/styles.css`, `public/js/.gitkeep` and `public/img/.gitkeep`, with the `<nombre>` markers already replaced.
3. If it exits non-zero, stop and report without creating anything else.
4. Complete `TAREAS.md` (Objective, Type, Stack, tasks) and `README.md`.
5. Verify with `scripts/validar-cabeceras.sh` (see checklist).

## (b) Web with Astro (no automatic scaffold, by hand)

1. Create `proyectos/web-<nombre>/` and its `TAREAS.md` first.
2. Do not copy skeletons: tell the user to run `bun create astro@latest` inside the project folder, choosing JavaScript and no TypeScript.
3. Add by hand `wrangler.jsonc` (with `assets` pointing at the `dist/` output) and the `README.md`.
4. Update `TAREAS.md` and verify.

## (c) App with Hono + D1, MVC style (via script)

1. Stand in the project root or inside its `proyectos/` folder and run `bash <ruta-a-la-skill>/scripts/scaffold.sh app app-<nombre>` (creates under `$PWD/proyectos`, or under `$PWD` if already in `proyectos/`; add `--root <dir>` only in tests or from another folder).
2. The script creates `proyectos/app-<nombre>/` with `TAREAS.md`, `README.md`, `wrangler.jsonc`, `package.json`, `src/` (`index.js`, `config.js`, `routes.js`), `migrations/0001_inicial.sql`, `test/index.test.js`, `public/` and the empty folders `src/controllers/`, `src/models/`, `src/views/layouts/`, `src/middleware/`, `src/services/` (with `.gitkeep`), with the `<nombre>` markers already replaced.
3. If it exits non-zero, stop and report without creating anything else.
4. Complete `TAREAS.md` (Objective, Type, Stack, tasks) and `README.md`.
5. Verify: bindings-vs-`c.env` grep, `scripts/validar-cabeceras.sh`, Playwright E2E against local `wrangler dev` with verified seeded + swept data and screenshots on failure (mandatory in apps with data; static webs exempt) and `bun test` (see checklist).

## (d) Combined web-app project (via script)

1. Stand in the project root or inside its `proyectos/` folder and run `bash <ruta-a-la-skill>/scripts/scaffold.sh web-app web-app-<nombre>` (creates under `$PWD/proyectos`, or under `$PWD` if already in `proyectos/`; add `--root <dir>` only in tests or from another folder).
2. The script creates `proyectos/web-app-<nombre>/` with `TAREAS.md` and `README.md` at the root, the web layout under `web/` (flow (a)) and the app layout under `app/` (flow (c)).
3. If it exits non-zero, stop and report without creating anything else.
4. Complete the root `TAREAS.md` and the root `README.md`.
5. Verify with `scripts/validar-cabeceras.sh` (see checklist).

## Verification checklist

- The project lives inside `proyectos/` and the name carries the right prefix in kebab-case.
- If you are inside another project folder (neither the root nor `proyectos/`), pass `--root` with the explicit path to `proyectos/`.
- `TAREAS.md` exists and was created first, with Objective, Type, Stack and tasks complete.
- `scripts/validar-cabeceras.sh proyectos/<nombre>` exits 0 (validate → fix → re-verify).
- `c.env.*` names used in `src/` exist as `binding` in `wrangler.jsonc` (consistency grep is green).
- Playwright E2E green against local `wrangler dev` with verified seeded + swept data and screenshots on failure (apps with data; static webs exempt).
- Scaffold `tsconfig.json` active (automatic JSX for `bun test`); vendored HTMX/Alpine in `public/js/vendor/`; component gallery at `public/galeria.html`.
- Seeds with hash-only; no keys or secrets in code, migrations or tests.
- `README.md` exists and covers the minimum of `docs/convenciones.md` (or `references/docs/convenciones.md`) section 8.
- Every marker was replaced or marked as pending (`<database-id-pendiente>` stays intact until the D1 database is created).
- No install, deploy or commit ran; no secret was created.

## Markers replaced by the script

| Marker | Where it appears | Final value |
| --- | --- | --- |
| `<nombre>` | `wrangler.jsonc` (`name`), `package.json` (`name`), `src/routes.js` (welcome text), `TAREAS.md`, `README.md`, `public/index.html` | Project name with its prefix (`web-…`, `app-…`, `web-app-…`) |
| `<nombre-del-proyecto>` | `TAREAS.md`, `README.md` (titles from the templates) | Project name with its prefix |
| `<database-id-pendiente>` | app `wrangler.jsonc` (`database_id`) | Intact: real ID after running `wrangler d1 create <nombre-db>` (done by the user) |
| Compatibility date | `wrangler.jsonc` (`compatibility_date`) | The script replaces it with the current date in YYYY-MM-DD format |
| `<nombre-db>` | app `wrangler.jsonc` (`database_name`), `db:migrate` script in `package.json` | Intact: name of the project D1 database |
