#!/usr/bin/env bash
# Crea el scaffold de un proyecto web, app o web-app desde los esqueletos de assets/.
# Uso: bash scripts/scaffold.sh <tipo> <nombre> [--root <dir>]; no instala dependencias.
# Sin --root crea bajo $PWD/proyectos; si el cwd ya es una carpeta proyectos, crea ahí sin anidar. Si falta, la crea.
# Los marcadores <nombre> se reemplazan por el proyecto; <database-id-pendiente> queda intacto.
# La versión de la skill (frontmatter de SKILL.md) se estampa en TAREAS.md; si no se lee, usa dev.

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
SKILL_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
today=$(date +%F)
skversion=$(grep -m1 '^  version:' "$SKILL_DIR/SKILL.md" | sed -e 's/.*version: *//' -e 's/[" ]//g')
[ -n "$skversion" ] || skversion="dev"

error() { printf 'Error: %s\n' "$1" >&2; }

if [ "$#" -lt 2 ]; then
  error "faltan argumentos. Uso: bash scaffold.sh <tipo> <nombre> [--root <dir>]"
  exit 2
fi

tipo="$1"
nombre="$2"
shift 2
if [ "$(basename "$PWD")" = "proyectos" ]; then
  root="$PWD"
else
  root="$PWD/proyectos"
fi

while [ "$#" -gt 0 ]; do
  case "$1" in
    --root)
      if [ "$#" -lt 2 ]; then
        error "la opción --root necesita un directorio. Uso: bash scaffold.sh <tipo> <nombre> [--root <dir>]"
        exit 2
      fi
      root="$2"
      shift 2
      ;;
    *)
      error "opción desconocida '$1'. Uso: bash scaffold.sh <tipo> <nombre> [--root <dir>]"
      exit 2
      ;;
  esac
done

case "$tipo" in
  web | app | web-app) ;;
  *) error "tipo inválido '$tipo'. Usa web, app o web-app."; exit 2 ;;
esac

case "$nombre" in
  web-* | app-* | web-app-*) ;;
  *) error "nombre inválido '$nombre'. Debe empezar con web-, app- o web-app- y usar kebab-case sin acentos ni espacios."; exit 2 ;;
esac

if printf '%s' "$nombre" | grep -Eq '^(web|app|web-app)-[a-z0-9]+(-[a-z0-9]+)*$'; then
  :
else
  error "nombre inválido '$nombre'. Usa kebab-case en minúsculas, sin acentos, espacios ni guiones bajos."
  exit 2
fi

case "$nombre" in
  "$tipo"-*) ;;
  *) error "el nombre '$nombre' no empieza con el prefijo del tipo '$tipo-'. Usa '$tipo-<nombre>'."; exit 2 ;;
esac

dest="$root/$nombre"
if [ -e "$dest" ]; then
  error "la carpeta '$dest' ya existe. No se modificó nada."
  exit 3
fi
if [ ! -d "$root" ]; then
  mkdir -p "$root" || { error "no se pudo crear la carpeta '$root'."; exit 2; }
fi

# Reemplaza <nombre> por el proyecto sin tocar <nombre-db> ni <database-id-pendiente>.
reemplazar_marcadores() {
  archivo="$1"
  tmp=$(mktemp)
  sed -e "s|<nombre-del-proyecto>|$nombre|g" \
      -e 's|&lt;nombre-del-proyecto&gt;|'"$nombre"'|g' \
      -e 's|<nombre-db>|__NOMBRE_DB_RESERVADO__|g' \
      -e "s|<nombre>|$nombre|g" \
      -e 's|&lt;nombre&gt;|'"$nombre"'|g' \
      -e "s|<fecha-compatibilidad>|$today|g" \
      -e "s|<VERSION>|$skversion|g" \
      -e 's|__NOMBRE_DB_RESERVADO__|<nombre-db>|g' \
      "$archivo" > "$tmp" || { rm -f "$tmp"; return 1; }
  cat "$tmp" > "$archivo"
  rm -f "$tmp"
}

copiar_plantillas() {
  mkdir -p "$1"
  cp "$SKILL_DIR/assets/tareas-template.md" "$1/TAREAS.md"
  cp "$SKILL_DIR/assets/readme-template.md" "$1/README.md"
  reemplazar_marcadores "$1/TAREAS.md"
  reemplazar_marcadores "$1/README.md"
}

instalar_web() {
  base="$1"
  mkdir -p "$base/public/css" "$base/public/js" "$base/public/img"
  cp "$SKILL_DIR/assets/web/wrangler.jsonc" "$base/wrangler.jsonc"
  cp "$SKILL_DIR/assets/web/index.html" "$base/public/index.html"
  cp "$SKILL_DIR/assets/web/css/styles.css" "$base/public/css/styles.css"
  : > "$base/public/js/.gitkeep"
  : > "$base/public/img/.gitkeep"
  reemplazar_marcadores "$base/wrangler.jsonc"
  reemplazar_marcadores "$base/public/index.html"
  reemplazar_marcadores "$base/public/css/styles.css"
}

# Alpine 3.17.5 e htmx 2.0.11 vendoreados (MIT, versiones verificadas el 2026-11-30 contra registry.npmjs.org); el scaffold los copia sin tocarlos.
instalar_app() {
  base="$1"
  mkdir -p "$base/src/controllers" "$base/src/models" "$base/src/views/layouts" "$base/src/middleware" "$base/src/services" "$base/public/css" "$base/public/js/vendor" "$base/public/img" "$base/migrations" "$base/test"
  cp "$SKILL_DIR/assets/app/wrangler.jsonc" "$base/wrangler.jsonc"
  cp "$SKILL_DIR/assets/app/package.json" "$base/package.json"
  cp "$SKILL_DIR/assets/app/tsconfig.json" "$base/tsconfig.json"
  cp "$SKILL_DIR/assets/app/public/css/styles.css" "$base/public/css/styles.css"
  cp "$SKILL_DIR/assets/app/public/galeria.html" "$base/public/galeria.html"
  cp "$SKILL_DIR/assets/app/public/js/vendor/htmx.min.js" "$base/public/js/vendor/htmx.min.js"
  cp "$SKILL_DIR/assets/app/public/js/vendor/alpine.min.js" "$base/public/js/vendor/alpine.min.js"
  cp "$SKILL_DIR/assets/app/src/index.js" "$base/src/index.js"
  cp "$SKILL_DIR/assets/app/src/config.js" "$base/src/config.js"
  cp "$SKILL_DIR/assets/app/src/routes.js" "$base/src/routes.js"
  cp "$SKILL_DIR/assets/app/migrations/0001_inicial.sql" "$base/migrations/0001_inicial.sql"
  cp "$SKILL_DIR/assets/app/test/index.test.js" "$base/test/index.test.js"
  : > "$base/public/css/.gitkeep"
  : > "$base/public/js/.gitkeep"
  : > "$base/public/img/.gitkeep"
  : > "$base/src/controllers/.gitkeep"
  : > "$base/src/models/.gitkeep"
  : > "$base/src/views/layouts/.gitkeep"
  : > "$base/src/middleware/.gitkeep"
  : > "$base/src/services/.gitkeep"
  reemplazar_marcadores "$base/wrangler.jsonc"
  reemplazar_marcadores "$base/package.json"
  reemplazar_marcadores "$base/src/index.js"
  reemplazar_marcadores "$base/src/config.js"
  reemplazar_marcadores "$base/src/routes.js"
  reemplazar_marcadores "$base/migrations/0001_inicial.sql"
  reemplazar_marcadores "$base/test/index.test.js"
}

case "$tipo" in
  web)
    copiar_plantillas "$dest"
    instalar_web "$dest"
    ;;
  app)
    copiar_plantillas "$dest"
    instalar_app "$dest"
    ;;
  web-app)
    copiar_plantillas "$dest"
    instalar_web "$dest/web"
    instalar_app "$dest/app"
    ;;
esac

(cd "$dest" && find . -type f | sed 's|^\./||' | LC_ALL=C sort)
