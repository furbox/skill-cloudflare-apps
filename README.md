# skill-cloudflare-apps

Current version: 1.2.0 — see [CHANGELOG.md](./CHANGELOG.md).

Pi skill that creates web and app projects on Cloudflare (Workers + Hono + HTMX) with a fixed structure: `TAREAS.md` first, MVC-like layout, English documentation and script-verified code headers.

What the skill generates:

- `web-<nombre>`: static site (HTML + Tailwind) served as assets (`public/`).
- `app-<nombre>`: Hono + D1 backend with `tenant_id`, `src/`, `migrations/`, `test/` and `public/`.
- `web-app-<nombre>`: combined, with `web/` and `app/` plus root `TAREAS.md` and `README.md`.

Every project starts with `TAREAS.md` (objective, type, stack, tasks) and `README.md` (how to run and deploy it).

## Installation

As a pi user skill (recommended):

```bash
git clone https://github.com/furbox/skill-cloudflare-apps ~/.agents/skills/crear-proyecto-cloudflare
```

The destination folder name is intentional: it must match the skill's `name` (`crear-proyecto-cloudflare`).

As a project skill (single repository only):

```bash
git clone https://github.com/furbox/skill-cloudflare-apps <proyecto>/.agents/skills/crear-proyecto-cloudflare
```

Or by copying this folder to `<proyecto>/.agents/skills/crear-proyecto-cloudflare/`.

## Requirements

- pi (to discover and activate the skill) and `bash` (for the scripts).
- The generated project uses `bun` and `wrangler`, installed by the user inside the project (`bun install`, `wrangler dev`). The skill never runs installs, deploys or commits.

## Usage

With the skill installed, just ask in pi. Three examples:

- "Create the website for the Huellitas veterinary clinic" → type `web`, name `web-veterinaria-huellitas`.
- "Create the clinic's appointment app" → type `app`, name `app-turnos-clinica`.
- "The gym's website and system are the same project" → type `web-app`, name `web-app-gimnasio`.

The skill pins down type and name (a single question if anything is missing), generates the structure with `scripts/scaffold.sh`, completes `TAREAS.md` and `README.md`, and validates headers with `scripts/validar-cabeceras.sh` until exit 0.

## Repository structure

```text
SKILL.md               # Skill contract (activation, rules, steps, output)
assets/                # Templates (TAREAS, README) and web/ and app/ skeletons
references/            # Creation flow, examples, tests, glossary
references/docs/       # Project documents (conventions, stacks, free tier)
scripts/               # scaffold.sh and validar-cabeceras.sh + tests
```

The repository root is the skill itself, ready to be cloned as a pi skill.

## Included documentation

`references/docs/` ships translated mirrors of the private `cloudflare-apps` project docs, which remain the source of truth:

- `convenciones.md`: where projects live, names, structures, `TAREAS.md` and `README.md`.
- `cuando-usar-cada-stack.md`: checklist for choosing between `web`, `app` and `web-app`.
- `cloudflare-free-tier.md`: Cloudflare free plan limits.
- `stack.md`: neutral version of `docs/stack.md` (profile and decisions without personal quotes).

If the skill ships `references/docs/`, use those files; otherwise use `docs/` at the current project root.

## Script tests

```bash
bash scripts/tests/scaffold.test.sh
bash scripts/tests/validar-cabeceras.test.sh
bash scripts/validar-cabeceras.sh .
```

Tests use temporary roots (`mktemp -d`) and write nothing outside them. All must exit 0.

## License

Apache-2.0. See [LICENSE](./LICENSE).
