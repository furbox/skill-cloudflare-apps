# skill-cloudflare-apps

Versión actual: 1.1.0 — ver [CHANGELOG.md](./CHANGELOG.md).

Skill de pi que crea proyectos web y app sobre Cloudflare (Workers + Hono + HTMX) con una estructura fija: `TAREAS.md` primero, layout tipo MVC, documentación en español y cabeceras de código verificadas por script.

Qué genera la skill:

- `web-<nombre>`: sitio estático (HTML + Tailwind) servido como assets (`public/`).
- `app-<nombre>`: backend Hono + D1 con `tenant_id`, `src/`, `migrations/`, `test/` y `public/`.
- `web-app-<nombre>`: combinado, con `web/` y `app/` y `TAREAS.md` + `README.md` en la raíz.

Cada proyecto nace con `TAREAS.md` (objetivo, tipo, stack, tareas) y `README.md` (cómo correrlo y deployarlo).

## Instalación

Como skill de usuario en pi (recomendado):

```bash
git clone https://github.com/furbox/skill-cloudflare-apps ~/.agents/skills/crear-proyecto-cloudflare
```

El nombre de la carpeta destino es intencional: debe coincidir con el `name` de la skill (`crear-proyecto-cloudflare`).

Como skill de proyecto (solo para un repositorio):

```bash
git clone https://github.com/furbox/skill-cloudflare-apps <proyecto>/.agents/skills/crear-proyecto-cloudflare
```

O copiando esta carpeta a `<proyecto>/.agents/skills/crear-proyecto-cloudflare/`.

## Requisitos

- pi (para descubrir y activar la skill) y `bash` (para los scripts).
- El proyecto generado usa `bun` y `wrangler`, que instala el usuario dentro del proyecto (`bun install`, `wrangler dev`). La skill nunca ejecuta installs, deploys ni commits.

## Uso

Con la skill instalada, basta pedirlo en pi. Tres ejemplos:

- "Creá la web de la veterinaria Huellitas" → tipo `web`, nombre `web-veterinaria-huellitas`.
- "Creá la app de turnos de la clínica" → tipo `app`, nombre `app-turnos-clinica`.
- "La web y el sistema del gimnasio son el mismo proyecto" → tipo `web-app`, nombre `web-app-gimnasio`.

La skill fija tipo y nombre (una sola pregunta si falta algo), genera la estructura con `scripts/scaffold.sh`, completa `TAREAS.md` y `README.md`, y valida las cabeceras con `scripts/validar-cabeceras.sh` hasta salir 0.

## Estructura del repositorio

```text
SKILL.md               # Contrato de la skill (activación, reglas, pasos, salida)
assets/                # Plantillas (TAREAS, README) y esqueletos web/ y app/
references/            # Flujo de creación, ejemplos, pruebas, glosario
references/docs/       # Documentos del proyecto (convenciones, stacks, plan gratis)
scripts/               # scaffold.sh y validar-cabeceras.sh + tests
```

La raíz del repositorio es la skill misma, lista para clonarse como skill de pi.

## Documentación incluida

`references/docs/` trae copias de los documentos del proyecto privado `cloudflare-apps`, que es la fuente de verdad:

- `convenciones.md`: dónde viven los proyectos, nombres, estructuras, `TAREAS.md` y `README.md`.
- `cuando-usar-cada-stack.md`: checklist para elegir entre `web`, `app` y `web-app`.
- `cloudflare-free-tier.md`: límites del plan gratis de Cloudflare.
- `stack.md`: versión neutral de `docs/stack.md` (perfil y decisiones sin citas personales).

Si la skill trae `references/docs/`, usa esos archivos; si no, usa `docs/` en la raíz del proyecto actual.

## Tests de los scripts

```bash
bash scripts/tests/scaffold.test.sh
bash scripts/tests/validar-cabeceras.test.sh
bash scripts/validar-cabeceras.sh .
```

Los tests usan raíces temporales (`mktemp -d`) y no escriben nada fuera de ellas. Ambos deben salir 0.

## Licencia

Apache-2.0. Ver [LICENSE](./LICENSE).
