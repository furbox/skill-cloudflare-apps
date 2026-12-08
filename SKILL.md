---
name: crear-proyecto-cloudflare
description: "Trigger: crear proyecto, new project, scaffold web app. Scaffolds Cloudflare Workers+Hono+HTMX in proyectos/ with TAREAS.md first."
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.3.0"
---

## Activation Contract

Activate when the user asks to create, start or scaffold a web or app project in this repo. Do not activate for deploys, features in existing projects, or single throwaway files.

## Hard Rules

1. Create everything inside `proyectos/`.
2. Apply the repo contract (`convenciones.md`, `cuando-usar-cada-stack.md`, `stack.md`, `cloudflare-free-tier.md`); use `references/docs/` if present inside the skill, otherwise `docs/` at the project root. Record any override in `TAREAS.md` → `## Decisiones`.
3. Fix the type (`web`, `app`, `web-app`) with the checklist; with missing type or name, ask one question and wait.
4. Use mandatory prefix + kebab-case with no accents or spaces (`web-`, `app-`, `web-app-`); if the folder exists, stop and report.
5. Create `TAREAS.md` first from `assets/tareas-template.md`.
6. Generate the structure only with `bash <ruta-a-la-skill>/scripts/scaffold.sh <tipo> <nombre>` (see `references/flujo-de-creacion.md`); the Astro web variant is the only exception and goes via CLI (`bun create astro@latest` run by the user).
7. Put a 2 to 4 line header in English on every code file; verify with `bash <ruta-a-la-skill>/scripts/validar-cabeceras.sh` until exit 0.
8. Keep the stack fixed unless decided otherwise; versions live only in `stack.md`.
9. Never run installs, deploys or commits nor create secrets; leave `bun install` and `wrangler dev` to the user in `README.md`.
10. Code, identifiers, files, folders, `README.md` and headers in English. `TAREAS.md` is operational memory and may stay in Spanish.
11. Never copy versions, prices or limits; cite `cloudflare-free-tier.md` and `stack.md`.
12. Always use `web`, `app`, `web-app`, `scaffold`, `TAREAS.md` and `tenant_id` per `references/glosario.md`.
13. After any change to the skill (`scripts/`, `assets/`, `references/` or this `SKILL.md`), run both skill suites in `<ruta-a-la-skill>/scripts/tests/` (`scaffold.test.sh`, `validar-cabeceras.test.sh`) and require exit 0 before reporting.
14. In data apps require the full pyramid via CLIs (`bun test` + bindings-vs-`c.env` grep + Playwright E2E via `playwright-cli` against local `wrangler dev` with seeded + swept data and screenshots); static webs are exempt. See `references/pruebas.md`.
15. Every route touching D1 is covered by at least one test with real D1 (path coverage, not percentage); no D1 fakes, no HTML snapshots.
16. Name the visual direction first per `frontend-design` (tokens plan) and pass the anti-default check before building.
17. Verify every visual change in a real browser via `playwright-cli` with screenshots and parent review before reporting.
18. Install, test and improve only on local/dev via CLIs, never secrets or production, record every install in `TAREAS.md` and leave `rm -rf` to the parent.
19. Seeds hash-only in migrations; credentials only in dev `TAREAS.md`+`README.md`, deleted before exposing.
20. Use CLIs for every action: `bash` for `scripts/`, `bun` for install/test, `wrangler` for dev/D1, `playwright-cli` for browser verification. Do not hand-replicate what a CLI generates.

## Decision Gates

| Situation | Action |
| --- | --- |
| Uncertain type after the checklist | Ask the user and wait before creating anything |
| Name without prefix or with uppercase/accents | Ask for a correction with the right prefix |
| The folder already exists | Stop and report; do not overwrite anything |
| `scaffold.sh` exits non-zero | Stop and report the error without creating anything else |
| Astro requested | Do not run `scaffold.sh`; Astro variant via CLI run by the user (`bun create astro@latest` inside `proyectos/<nombre>`), then add `wrangler.jsonc` + `README.md` by hand per `flujo-de-creacion.md` (b) |
| The user asks for another stack | Obey and record it in `TAREAS.md` → `## Decisiones` |
| The user asks for deploy, secrets or a big feature | Not this skill's job; report it as a next step |

## Execution Steps

1. Read `references/glosario.md`, `references/ejemplos.md` and `references/flujo-de-creacion.md`. Load `frontend-design` if UI changes, `playwright-cli` if `app`/`web-app` with data, `cognitive-doc-design` for `TAREAS.md`/`README.md`.
2. Fix type and name with the checklist in `cuando-usar-cada-stack.md`; if anything is missing, ask one question and wait.
3. In the project root or its `proyectos/` run `bash <ruta-a-la-skill>/scripts/scaffold.sh <tipo> <nombre>` (`<ruta-a-la-skill>` = skill directory; creates under `$PWD/proyectos`, or under `$PWD` inside `proyectos/`) and stop on non-zero exit; for Astro do not run it, tell the user the exact CLI to run (`bun create astro@latest`) per the Decision Gate.
4. Complete `TAREAS.md` (Objetivo, Tipo, Stack, tasks) and the created project's `README.md`.
5. Verify the created project via CLIs: `bash <ruta-a-la-skill>/scripts/validar-cabeceras.sh <ruta-al-proyecto>` until exit 0 (validate → fix → re-verify); for `app`/`web-app` add `bun test` and Playwright E2E against local `wrangler dev` per `references/pruebas.md` until green.
6. Report per `## Output Contract`.

## Output Contract

Return: created tree, type and name, questions asked and answers received, exit codes of project verification (`scaffold.sh`, `validar-cabeceras.sh` with its output, plus for apps `bun test` and Playwright E2E), what was NOT run (installs, deploy) with next steps for the user (`bun install`, `wrangler dev`), and residual risks. A report without project verification exit codes is incomplete and must not be delivered. Skill maintenance (rule 13) is reported separately with its two suite exit codes.

## References

Paths relative to the skill directory: `references/flujo-de-creacion.md`, `references/ejemplos.md`, `references/pruebas.md`, `references/contratos-de-capas.md`, `references/glosario.md`, `scripts/scaffold.sh`, `scripts/validar-cabeceras.sh`. Project documents resolved by rule 2.
