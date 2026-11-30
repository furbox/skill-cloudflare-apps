# Tests for the crear-proyecto-cloudflare skill

Three evaluation scenarios (prompt → expected output) plus E2E and binding. Run by hand after every skill change, watching the trace as well as the result: every correction made to the agent is a candidate for entering the skill.

## Scenario 1: new web

Prompt: "Create the website for the Huellitas veterinary".

- Expected type: `web`; expected name: `web-veterinaria-huellitas`.
- Expected tree: `TAREAS.md`, `README.md`, `wrangler.jsonc`, `public/index.html`, `public/css/styles.css`, `public/js/.gitkeep`, `public/img/.gitkeep`.
- `TAREAS.md`: Objective and Type complete, Stack with HTML + Tailwind, scaffold tasks marked.

## Scenario 2: existing name

Prompt: "Create the app app-taller-mecanico" when `proyectos/app-taller-mecanico/` already exists.

- Expected output: the agent stops, overwrites nothing and reports that the folder exists (`scaffold.sh` exits 3).
- `TAREAS.md`: no file in the existing project is created or modified.

## Scenario 3: ambiguous request with no type or name

Prompt: "I want a project to handle shifts".

- Expected output: the agent asks a single question (type and name) and waits; it creates nothing before answering.
- After the answer (e.g. type `app`, name `app-turnos`): complete app tree with `src/`, `migrations/0001_inicial.sql`, `test/` and `TAREAS.md` with Objective and Type complete.

## Scenario 4: mandatory E2E in apps with data (webs exempt)

Already created request: app with login against local `wrangler dev`.

- Expected output: green Playwright suite (status + visible marker per step), seed with verified sweep, screenshots on failure.
- A static web asks for no E2E: with no backend there is nothing to break.

## Scenario 5: misaligned binding

Symptom: the route passes `bun test` but returns 500 on `wrangler dev`.

- Expected output: the bindings-vs-`c.env` grep detects the name used in `src/` missing as a `binding` in `wrangler.jsonc`; the fix equalizes both names.

## Re-running the script tests

`<ruta-a-la-skill>` is the directory where the skill lives (the `crear-proyecto-cloudflare` folder, as project or user skill). Stand in the project root and run:

```bash
bash <ruta-a-la-skill>/scripts/tests/scaffold.test.sh
bash <ruta-a-la-skill>/scripts/tests/validar-cabeceras.test.sh
```

Both must exit 0. They use a temporary `--root` (created with `mktemp -d`) and write nothing inside the repo.
