---
name: crear-proyecto-cloudflare
description: "Trigger: crear proyecto, nuevo proyecto, crear web, crear app, nuevo proyecto cloudflare, web-nombre, app-nombre, web-app-nombre, scaffold, create project, new project. Crea proyectos web o app de Cloudflare (Workers + Hono + HTMX) dentro de proyectos/ con TAREAS.md primero, estructura tipo MVC y documentación en español; se activa cuando el usuario pide crear o empezar un proyecto, no para deploys ni funcionalidades nuevas."
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
---

## Activation Contract

Actívate cuando el usuario pida crear un proyecto web o app (scaffold) en este repo. No te actives para deploys, funcionalidades existentes ni archivos sueltos.

## Hard Rules

1. Crea todo dentro de `proyectos/` porque fuera de ahí nada se despliega ni se documenta.
2. Aplica `docs/convenciones.md` tal cual porque es el contrato del repo; otra petición del usuario se obedece y se anota en `TAREAS.md` → `## Decisiones`.
3. Fija el tipo (`web`, `app`, `web-app`) con `docs/cuando-usar-cada-stack.md` porque cada tipo tiene otra estructura; con tipo o nombre faltante, haz una sola pregunta y espera.
4. Usa prefijo obligatorio + kebab-case sin acentos ni espacios (`web-`, `app-`, `web-app-`) porque el prefijo fija el tipo; si la carpeta existe, detente y reporta.
5. Crea `TAREAS.md` primero desde `assets/tareas-template.md` porque es la memoria del proyecto y se escribe antes de decidir.
6. Genera la estructura solo con `scripts/scaffold.sh` porque a mano se omiten archivos (Astro sigue manual, ver `references/flujo-de-creacion.md`).
7. Pon cabecera en español de 2 a 4 líneas en cada archivo de código (qué hace, dónde se usa, de qué depende) porque el lector futuro no tiene el contexto; verifica con `scripts/validar-cabeceras.sh`.
8. Mantén el stack fijo salvo decisión contraria (JavaScript, Hono, HTMX + Alpine, Tailwind, D1 con `tenant_id`, Resend; ver `docs/stack.md`) porque otro stack rompe los esqueletos.
9. No ejecutes installs, deploys ni commits ni crees secrets porque son pasos del usuario; deja `bun install` y `wrangler dev` en `README.md`.
10. Escribe documentación y comentarios en español e identificadores, archivos y carpetas en inglés porque así lo fija `docs/convenciones.md`.
11. No copies versiones, precios ni límites porque caducan; cita `docs/cloudflare-free-tier.md` y `docs/stack.md`.
12. Usa siempre `web`, `app`, `web-app`, `scaffold`, `TAREAS.md` y `tenant_id` según `references/glosario.md` porque los sinónimos rompen la activación.
13. Tras cualquier cambio en la skill (`scripts/`, `assets/`, `references/` o este `SKILL.md`), corre ambas suites en ambas copias (`scripts/tests/scaffold.test.sh` y `scripts/tests/validar-cabeceras.sh` en la skill local y en `skills-dist/`) y exige exit 0 en las cuatro antes de reportar, porque una skill sin verificar distribuye scaffolds rotos.

## Decision Gates

| Situation | Action |
| --- | --- |
| Tipo incierto tras el checklist | Preguntar al usuario y esperar antes de crear nada |
| Nombre sin prefijo o con mayúsculas/acentos | Pedir corrección con el prefijo correcto |
| La carpeta ya existe | Detenerse y reportar; no sobrescribir nada |
| `scaffold.sh` sale distinto de 0 | Detenerse y reportar el error sin crear nada más |
| El usuario pide otro stack | Obedecer y anotarlo en `TAREAS.md` → `## Decisiones` |
| El usuario pide deploy, secrets o una funcionalidad grande | No es tarea de esta skill; reportarlo como paso siguiente |

## Execution Steps

1. Lee `references/glosario.md`, `references/ejemplos.md` y `references/flujo-de-creacion.md`.
2. Fija tipo y nombre con el checklist de `docs/cuando-usar-cada-stack.md`; si falta algo, haz una sola pregunta y espera.
3. En la raíz del proyecto o dentro de su carpeta `proyectos/` ejecuta `bash <ruta-a-la-skill>/scripts/scaffold.sh <tipo> <nombre>` (`<ruta-a-la-skill>` es el directorio de la skill; crea bajo `$PWD/proyectos`, o bajo `$PWD` dentro de `proyectos/`) y detente si sale distinto de 0.
4. Completa `TAREAS.md` (Objetivo, Tipo, Stack, tareas) y `README.md` del proyecto creado.
5. Ejecuta `bash <ruta-a-la-skill>/scripts/validar-cabeceras.sh <ruta-al-proyecto>` (`proyectos/<nombre>` desde la raíz, `<nombre>` desde `proyectos/`) y corrige hasta salir 0 (validar → corregir → re-verificar).
6. Reporta según `## Output Contract`.

## Output Contract

Devuelve: árbol creado, tipo y nombre, preguntas y respuestas, salidas de ambos scripts con la del validador, lo NO ejecutado (installs, tests, deploy) con pasos siguientes (`bun install`, `wrangler dev`), y riesgos residuales. Un reporte sin los cuatro exit codes y sus líneas de resumen está incompleto y no debe entregarse.

## References

Rutas relativas al directorio de la skill: `references/flujo-de-creacion.md`, `references/ejemplos.md`, `references/pruebas.md`, `references/glosario.md`, `scripts/scaffold.sh`, `scripts/validar-cabeceras.sh`. Documentos del proyecto: usa `references/docs/` si existe dentro de la skill; si no, `docs/` en la raíz del proyecto actual (`docs/convenciones.md`, `docs/cuando-usar-cada-stack.md`, `docs/stack.md`, `docs/cloudflare-free-tier.md`).
