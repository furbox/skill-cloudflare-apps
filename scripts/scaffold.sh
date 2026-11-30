#!/usr/bin/env bash
# Creates the scaffold of a web, app or web-app project from the assets/ skeletons.
# Usage: bash scripts/scaffold.sh <tipo> <nombre> [--root <dir>]; installs nothing.
# Without --root it creates under $PWD/proyectos; if the cwd is already a proyectos folder, it creates there without nesting. Creates it if missing.
# <nombre> markers are replaced with the project; <database-id-pendiente> stays intact.
# The skill version (SKILL.md frontmatter) is stamped into TAREAS.md; falls back to dev if unreadable.

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
SKILL_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
today=$(date +%F)
skversion=$(grep -m1 '^  version:' "$SKILL_DIR/SKILL.md" | sed -e 's/.*version: *//' -e 's/[" ]//g')
[ -n "$skversion" ] || skversion="dev"

error() { printf 'Error: %s\n' "$1" >&2; }

if [ "$#" -lt 2 ]; then
  error "missing arguments. Usage: bash scaffold.sh <tipo> <nombre> [--root <dir>]"
  exit 2
fi

type="$1"
name="$2"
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
        error "the --root option needs a directory. Usage: bash scaffold.sh <tipo> <nombre> [--root <dir>]"
        exit 2
      fi
      root="$2"
      shift 2
      ;;
    *)
      error "unknown option '$1'. Usage: bash scaffold.sh <tipo> <nombre> [--root <dir>]"
      exit 2
      ;;
  esac
done

case "$type" in
  web | app | web-app) ;;
  *) error "invalid type '$type'. Use web, app or web-app."; exit 2 ;;
esac

case "$name" in
  web-* | app-* | web-app-*) ;;
  *) error "invalid name '$name'. Must start with web-, app- or web-app- and use kebab-case without accents or spaces."; exit 2 ;;
esac

if printf '%s' "$name" | grep -Eq '^(web|app|web-app)-[a-z0-9]+(-[a-z0-9]+)*$'; then
  :
else
  error "invalid name '$name'. Use lowercase kebab-case, no accents, spaces or underscores."
  exit 2
fi

case "$name" in
  "$type"-*) ;;
  *) error "name '$name' does not start with the type prefix '$type-'. Use '$type-<nombre>'."; exit 2 ;;
esac

dest="$root/$name"
if [ -e "$dest" ]; then
  error "folder '$dest' already exists. Nothing was modified."
  exit 3
fi
if [ ! -d "$root" ]; then
  mkdir -p "$root" || { error "could not create folder '$root'."; exit 2; }
fi

# Replaces <nombre> with the project without touching <nombre-db> or <database-id-pendiente>.
replace_markers() {
  file="$1"
  tmp=$(mktemp)
  sed -e "s|<nombre-del-proyecto>|$name|g" \
      -e 's|&lt;nombre-del-proyecto&gt;|'"$name"'|g' \
      -e 's|<nombre-db>|__NOMBRE_DB_RESERVADO__|g' \
      -e "s|<nombre>|$name|g" \
      -e 's|&lt;nombre&gt;|'"$name"'|g' \
      -e "s|<fecha-compatibilidad>|$today|g" \
      -e "s|<VERSION>|$skversion|g" \
      -e 's|__NOMBRE_DB_RESERVADO__|<nombre-db>|g' \
      "$file" > "$tmp" || { rm -f "$tmp"; return 1; }
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

copy_templates() {
  mkdir -p "$1"
  cp "$SKILL_DIR/assets/tareas-template.md" "$1/TAREAS.md"
  cp "$SKILL_DIR/assets/readme-template.md" "$1/README.md"
  replace_markers "$1/TAREAS.md"
  replace_markers "$1/README.md"
}

install_web() {
  base="$1"
  mkdir -p "$base/public/css" "$base/public/js" "$base/public/img"
  cp "$SKILL_DIR/assets/web/wrangler.jsonc" "$base/wrangler.jsonc"
  cp "$SKILL_DIR/assets/web/index.html" "$base/public/index.html"
  cp "$SKILL_DIR/assets/web/css/styles.css" "$base/public/css/styles.css"
  : > "$base/public/js/.gitkeep"
  : > "$base/public/img/.gitkeep"
  replace_markers "$base/wrangler.jsonc"
  replace_markers "$base/public/index.html"
  replace_markers "$base/public/css/styles.css"
}

# Vendored htmx 2.0.11 and Alpine 3.17.5 (MIT, versions verified on 2026-11-30 against registry.npmjs.org); the scaffold copies them untouched.
install_app() {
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
  replace_markers "$base/wrangler.jsonc"
  replace_markers "$base/package.json"
  replace_markers "$base/src/index.js"
  replace_markers "$base/src/config.js"
  replace_markers "$base/src/routes.js"
  replace_markers "$base/migrations/0001_inicial.sql"
  replace_markers "$base/test/index.test.js"
}

case "$type" in
  web)
    copy_templates "$dest"
    install_web "$dest"
    ;;
  app)
    copy_templates "$dest"
    install_app "$dest"
    ;;
  web-app)
    copy_templates "$dest"
    install_web "$dest/web"
    install_app "$dest/app"
    ;;
esac

(cd "$dest" && find . -type f | sed 's|^\./||' | LC_ALL=C sort)
