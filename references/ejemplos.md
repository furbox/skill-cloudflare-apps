# Ejemplos de la skill crear-proyecto-cloudflare

Casos buenos y malos para fijar tipo, nombre y reporte. Si un caso real no encaja aquí, va a `pruebas.md` como escenario nuevo.

`<ruta-a-la-skill>` es el directorio donde vive la skill (la carpeta `crear-proyecto-cloudflare`, como skill de proyecto o de usuario).

## Nombres válidos e inválidos

| Nombre | Válido | Por qué |
| --- | --- | --- |
| `web-clinica-dental` | Sí | Prefijo `web-` + kebab-case, sin acentos ni espacios. |
| `app-taller-mecanico` | Sí | Prefijo `app-` + nombre del proyecto en kebab-case. |
| `web-app-sistema-contable` | Sí | Prefijo `web-app-`: web y app son el mismo proyecto. |
| `clinica-dental` | No | Le falta el prefijo `web-`, `app-` o `web-app-`. |
| `web-Clinica Dental` | No | Tiene mayúsculas y espacios; usar `web-clinica-dental`. |
| `web-clínica-dental` | No | Tiene acento; los nombres van sin acentos. |
| `app_sistema_contable` | No | Usa guiones bajos; usar guiones medios (kebab-case). |
| `web-tienda` con tipo `app` | No | El prefijo no coincide con el tipo; `scaffold.sh` sale 2. |

## Tipos con resultado del checklist

- "Quiero una web para la clínica, solo informativa" → tipo `web`; árbol con `public/index.html`, `public/css/styles.css`, `wrangler.jsonc`.
- "Necesito una app con turnos y usuarios" → tipo `app`; árbol con `src/`, `migrations/`, `test/`, `public/` y D1 con `tenant_id`.
- "La web y el sistema del gimnasio son el mismo proyecto" → tipo `web-app`; `TAREAS.md` y `README.md` en la raíz, layout web bajo `web/` y layout app bajo `app/`.
- "Hacelo con Astro" → sigue siendo tipo `web`, pero con la variante manual de `flujo-de-creacion.md` (sin scaffold automático).

## Ejemplo combinado

Pedido: "Creá la web de la panadería Los Trigales".

1. Tipo `web`, nombre `web-panaderia-los-trigales` (sin acentos).
2. Pararse en la raíz del proyecto (o dentro de su `proyectos/`) y ejecutar `bash <ruta-a-la-skill>/scripts/scaffold.sh web web-panaderia-los-trigales` → sale 0 e imprime el árbol.
3. Se completan `TAREAS.md` (Objetivo, Tipo, Stack) y `README.md`.
4. `bash <ruta-a-la-skill>/scripts/validar-cabeceras.sh proyectos/web-panaderia-los-trigales` (o `web-panaderia-los-trigales` si ya estás dentro de `proyectos/`) → `Cabeceras OK (N archivos)`.
5. Reporte: árbol creado, códigos de salida 0 y 0, pasos siguientes (`bun install`, `wrangler dev`).

## Contrajemplos: NO activan la skill

- "Deployá la app del taller a producción" → es un deploy, no una creación; la skill no se activa.
- "Agregale login con email a app-taller-mecanico" → es una funcionalidad sobre un proyecto existente; la skill no se activa.
