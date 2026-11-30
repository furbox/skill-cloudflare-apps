# Glosario de crear-proyecto-cloudflare

- `web`: proyecto solo de contenido estático (HTML + Tailwind o Astro), sin base de datos.
- `app`: proyecto con backend (Hono + D1) y estructura tipo MVC bajo `src/`.
- `web-app`: proyecto combinado donde web y app son el mismo proyecto; lleva `web/` y `app/` con `TAREAS.md` y `README.md` en la raíz.
- `scaffold`: estructura inicial de carpetas y archivos generada por `scripts/scaffold.sh`.
- `TAREAS.md`: memoria del proyecto; se crea primero y se actualiza en cada cambio.
- `tenant_id`: columna presente en toda tabla de datos D1 que identifica al cliente dueño del registro.
- `esqueleto`: archivos modelo bajo `assets/web/` o `assets/app/` que el scaffold copia.
- `cabecera`: comentario en español de 2 a 4 líneas al inicio de cada archivo de código (qué hace, desde dónde se usa, de qué depende).
