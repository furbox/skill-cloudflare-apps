# Flujo de creación de proyectos

Receta detallada para crear un proyecto con el skill `crear-proyecto-cloudflare`.
Se lee junto a los documentos del proyecto antes de crear nada: usa `references/docs/` si existe dentro de la skill; si no, `docs/` en la raíz del proyecto actual (`docs/convenciones.md`, `docs/cuando-usar-cada-stack.md`, `docs/stack.md`, `docs/cloudflare-free-tier.md`).

El scaffold de los tipos estándar lo genera el script de la skill; el agente
solo completa `TAREAS.md` y `README.md` y no crea nada más a mano para esos
tipos. Regla única: pararse en la raíz del proyecto o dentro de su carpeta `proyectos/`
e invocar `bash <ruta-a-la-skill>/scripts/scaffold.sh <tipo> <nombre>`,
donde `<ruta-a-la-skill>` es el directorio de la skill; crea bajo `$PWD/proyectos`,
o bajo `$PWD` si ya estás dentro de `proyectos/`. Si estás dentro de otra carpeta
de proyecto, pasa `--root` con la ruta a `proyectos/` explícitamente. La variante Astro (b) sigue manual porque requiere `bun create`.

## (a) Web con HTML + Tailwind (por script)

1. Pararse en la raíz del proyecto o dentro de su carpeta `proyectos/` y ejecutar `bash <ruta-a-la-skill>/scripts/scaffold.sh web web-<nombre>` (crea bajo `$PWD/proyectos`, o bajo `$PWD` si ya estás en `proyectos/`; agregar `--root <dir>` solo en pruebas o desde otra carpeta).
2. El script crea `proyectos/web-<nombre>/` con `TAREAS.md`, `README.md`, `wrangler.jsonc`, `public/index.html`, `public/css/styles.css`, `public/js/.gitkeep` y `public/img/.gitkeep`, con los marcadores `<nombre>` ya reemplazados.
3. Si sale distinto de 0, detenerse y reportar sin crear nada más.
4. Completar `TAREAS.md` (Objetivo, Tipo, Stack, tareas) y `README.md`.
5. Verificar con `scripts/validar-cabeceras.sh` (ver checklist).

## (b) Web con Astro (sin scaffold automático, a mano)

1. Crear `proyectos/web-<nombre>/` y su `TAREAS.md` primero.
2. No copiar esqueletos: indicar al usuario que ejecute dentro de la carpeta del proyecto `bun create astro@latest`, eligiendo JavaScript y sin TypeScript.
3. Agregar a mano `wrangler.jsonc` (con `assets` apuntando a la salida `dist/`) y el `README.md`.
4. Actualizar `TAREAS.md` y verificar.

## (c) App con Hono + D1 tipo MVC (por script)

1. Pararse en la raíz del proyecto o dentro de su carpeta `proyectos/` y ejecutar `bash <ruta-a-la-skill>/scripts/scaffold.sh app app-<nombre>` (crea bajo `$PWD/proyectos`, o bajo `$PWD` si ya estás en `proyectos/`; agregar `--root <dir>` solo en pruebas o desde otra carpeta).
2. El script crea `proyectos/app-<nombre>/` con `TAREAS.md`, `README.md`, `wrangler.jsonc`, `package.json`, `src/` (`index.js`, `config.js`, `routes.js`), `migrations/0001_inicial.sql`, `test/index.test.js`, `public/` y las carpetas vacías `src/controllers/`, `src/models/`, `src/views/layouts/`, `src/middleware/`, `src/services/` (con `.gitkeep`), con los marcadores `<nombre>` ya reemplazados.
3. Si sale distinto de 0, detenerse y reportar sin crear nada más.
4. Completar `TAREAS.md` (Objetivo, Tipo, Stack, tareas) y `README.md`.
5. Verificar: grep bindings-vs-`c.env`, `scripts/validar-cabeceras.sh`, E2E Playwright contra `wrangler dev` local con seed+barrido y screenshots (obligatorio en apps con datos; webs estáticas exentas) y `bun test` (ver checklist).

## (d) Proyecto combinado web-app (por script)

1. Pararse en la raíz del proyecto o dentro de su carpeta `proyectos/` y ejecutar `bash <ruta-a-la-skill>/scripts/scaffold.sh web-app web-app-<nombre>` (crea bajo `$PWD/proyectos`, o bajo `$PWD` si ya estás en `proyectos/`; agregar `--root <dir>` solo en pruebas o desde otra carpeta).
2. El script crea `proyectos/web-app-<nombre>/` con `TAREAS.md` y `README.md` en la raíz, el layout web bajo `web/` (flujo (a)) y el layout app bajo `app/` (flujo (c)).
3. Si sale distinto de 0, detenerse y reportar sin crear nada más.
4. Completar el `TAREAS.md` raíz y el `README.md` raíz.
5. Verificar con `scripts/validar-cabeceras.sh` (ver checklist).

## Checklist de verificación

- El proyecto vive dentro de `proyectos/` y el nombre lleva el prefijo correcto en kebab-case.
- Si estás dentro de otra carpeta de proyecto (ni la raíz ni `proyectos/`), pasa `--root` con la ruta a `proyectos/` explícitamente.
- `TAREAS.md` existe y se creó primero, con Objetivo, Tipo, Stack y tareas completos.
- `scripts/validar-cabeceras.sh proyectos/<nombre>` sale 0 (validar → corregir → re-verificar).
- Nombres usados de `c.env.*` en `src/` existen como `binding` en `wrangler.jsonc` (grep de consistencia en verde).
- E2E Playwright en verde contra `wrangler dev` local con seed+barrido verificados y screenshots en fallo (apps con datos; webs estáticas exentas).
- `tsconfig.json` del scaffold activo (JSX automático para `bun test`); HTMX/Alpine vendoreados en `public/js/vendor/`; galería de componentes en `public/galeria.html`.
- Seeds con solo-hash; sin claves ni secretos en código, migraciones ni tests.
- `README.md` existe y cubre el mínimo de `docs/convenciones.md` (o `references/docs/convenciones.md`) sección 8.
- Todos los marcadores fueron reemplazados o marcados como pendientes (`<database-id-pendiente>` queda intacto hasta crear la base D1).
- No se ejecutó ningún install, deploy ni commit; no se creó ningún secret.

## Marcadores que reemplaza el script

| Marcador | Dónde aparece | Valor final |
| --- | --- | --- |
| `<nombre>` | `wrangler.jsonc` (`name`), `package.json` (`name`), `src/routes.js` (texto de bienvenida), `TAREAS.md`, `README.md`, `public/index.html` | Nombre del proyecto con su prefijo (`web-…`, `app-…`, `web-app-…`) |
| `<nombre-del-proyecto>` | `TAREAS.md`, `README.md` (títulos desde las plantillas) | Nombre del proyecto con su prefijo |
| `<database-id-pendiente>` | `wrangler.jsonc` de app (`database_id`) | Intacto: ID real tras ejecutar `wrangler d1 create <nombre-db>` (lo hace el usuario) |
| Fecha de compatibilidad | `wrangler.jsonc` (`compatibility_date`) | El script la reemplaza por la fecha actual en formato AAAA-MM-DD |
| `<nombre-db>` | `wrangler.jsonc` de app (`database_name`), script `db:migrate` en `package.json` | Intacto: nombre de la base D1 del proyecto |
