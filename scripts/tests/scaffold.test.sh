#!/usr/bin/env bash
# Pruebas de scripts/scaffold.sh con raices temporales creadas con mktemp -d.
# Uso: bash scripts/tests/scaffold.test.sh desde cualquier directorio.
# No escribe nada dentro del repo: cada caso usa su propio --root temporal,
# salvo el caso de raiz por defecto, que entra a un directorio temporal.

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
SCAFFOLD="$TEST_DIR/../scaffold.sh"

pasadas=0
fallidas=0

pass() { pasadas=$((pasadas + 1)); printf 'ok: %s\n' "$1"; }
fail() { fallidas=$((fallidas + 1)); printf 'FALLA: %s\n' "$1"; }

# Verifica que existan todas las rutas relativas bajo la base dada.
existen_todas() {
  base="$1"; shift
  falta=0
  for rel in "$@"; do
    if [ ! -e "$base/$rel" ]; then
      fail "falta el archivo $base/$rel"
      falta=1
    fi
  done
  return "$falta"
}

test_valid_web() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" web web-tienda --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "web valida sale con codigo $codigo: $salida"
  elif existen_todas "$root/web-tienda" TAREAS.md README.md wrangler.jsonc public/index.html public/css/styles.css public/js/.gitkeep public/img/.gitkeep; then
    pass "web valida crea el arbol esperado"
  fi
  rm -rf "$root"
}

test_valid_app() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" app app-taller --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "app valida sale con codigo $codigo: $salida"
  elif existen_todas "$root/app-taller" TAREAS.md README.md wrangler.jsonc package.json src/index.js src/config.js src/routes.js migrations/0001_inicial.sql test/index.test.js public/css/.gitkeep public/js/.gitkeep public/img/.gitkeep src/controllers/.gitkeep src/models/.gitkeep src/views/layouts/.gitkeep src/middleware/.gitkeep src/services/.gitkeep; then
    pass "app valida crea el arbol esperado"
  fi
  rm -rf "$root"
}

test_valid_webapp() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" web-app web-app-contable --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "web-app valida sale con codigo $codigo: $salida"
  elif existen_todas "$root/web-app-contable" TAREAS.md README.md web/wrangler.jsonc web/public/index.html web/public/css/styles.css web/public/js/.gitkeep app/wrangler.jsonc app/package.json app/src/index.js app/src/config.js app/src/routes.js app/migrations/0001_inicial.sql app/test/index.test.js; then
    pass "web-app valida crea el arbol combinado esperado"
  fi
  rm -rf "$root"
}

test_invalid_names() {
  for nombre in tienda web-Tienda "web-clínica-dental"; do
    root=$(mktemp -d)
    salida=$(bash "$SCAFFOLD" web "$nombre" --root "$root" 2>&1)
    codigo=$?
    if [ "$codigo" -ne 2 ]; then
      fail "nombre invalido '$nombre' sale con codigo $codigo (esperado 2)"
    elif [ -e "$root/$nombre" ]; then
      fail "nombre invalido '$nombre' creo la carpeta"
    else
      pass "nombre invalido '$nombre' se rechaza sin crear nada"
    fi
    rm -rf "$root"
  done
}

test_prefix_mismatch() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" app web-tienda --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 2 ]; then
    fail "prefijo distinto del tipo sale con codigo $codigo (esperado 2)"
  elif [ -e "$root/web-tienda" ]; then
    fail "prefijo distinto del tipo creo la carpeta"
  else
    pass "prefijo distinto del tipo se rechaza sin crear nada"
  fi
  rm -rf "$root"
}

test_existing_folder() {
  root=$(mktemp -d)
  mkdir -p "$root/web-tienda"
  printf 'intacto\n' > "$root/web-tienda/marca.txt"
  salida=$(bash "$SCAFFOLD" web web-tienda --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 3 ]; then
    fail "carpeta existente sale con codigo $codigo (esperado 3)"
  elif [ ! -e "$root/web-tienda/TAREAS.md" ] && [ "$(cat "$root/web-tienda/marca.txt")" = "intacto" ]; then
    pass "carpeta existente no se toca"
  else
    fail "carpeta existente fue modificada"
  fi
  rm -rf "$root"
}

test_placeholders_replaced() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" web web-tienda --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "scaffold para marcadores sale con codigo $codigo: $salida"
    rm -rf "$root"
    return
  fi
  if grep -q "web-tienda" "$root/web-tienda/TAREAS.md" && grep -q "web-tienda" "$root/web-tienda/README.md" && grep -q "web-tienda" "$root/web-tienda/wrangler.jsonc"; then
    pass "el nombre reemplaza los marcadores en TAREAS, README y wrangler"
  else
    fail "el nombre no aparece en los archivos generados"
  fi
  if grep -rq '<nombre-del-proyecto>' "$root/web-tienda" || grep -rq '&lt;nombre' "$root/web-tienda"; then
    fail "quedan marcadores <nombre> sin reemplazar"
  else
    pass "no quedan marcadores <nombre> sin reemplazar"
  fi
  rm -rf "$root"
}

test_database_id_untouched() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" app app-taller --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "scaffold para database-id sale con codigo $codigo: $salida"
  elif grep -q '<database-id-pendiente>' "$root/app-taller/wrangler.jsonc"; then
    pass "<database-id-pendiente> queda intacto"
  else
    fail "<database-id-pendiente> fue modificado"
  fi
  rm -rf "$root"
}

test_default_root() {
  # Sin --root el scaffold usa $PWD/proyectos del proyecto donde se ejecuta.
  trabajo=$(mktemp -d)
  salida=$(cd "$trabajo" && bash "$SCAFFOLD" web web-falsa 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "raiz por defecto sale con codigo $codigo: $salida"
  elif [ -e "$trabajo/proyectos/web-falsa/TAREAS.md" ]; then
    pass "sin --root crea bajo \$PWD/proyectos"
  else
    fail "sin --root no creo bajo \$PWD/proyectos"
  fi
  rm -rf "$trabajo"
}

test_fecha_compatibilidad() {
  root=$(mktemp -d)
  hoy=$(date +%F)
  bash "$SCAFFOLD" web web-tienda --root "$root" >/dev/null 2>&1
  bash "$SCAFFOLD" app app-taller --root "$root" >/dev/null 2>&1
  falla=0
  for f in "$root/web-tienda/wrangler.jsonc" "$root/app-taller/wrangler.jsonc"; do
    if grep -q '<fecha-compatibilidad>' "$f"; then
      fail "queda <fecha-compatibilidad> sin reemplazar en $f"
      falla=1
    elif ! grep -Eq "\"compatibility_date\": \"$hoy\"" "$f"; then
      fail "compatibility_date no trae la fecha actual en $f"
      falla=1
    fi
  done
  if [ "$falla" -eq 0 ]; then
    pass "compatibility_date trae la fecha actual en web y app"
  fi
  rm -rf "$root"
}

test_default_root_inside_proyectos() {
  # Si el cwd ya es una carpeta proyectos, el scaffold crea ahí sin anidar.
  trabajo=$(mktemp -d)
  mkdir -p "$trabajo/proyectos"
  salida=$(cd "$trabajo/proyectos" && bash "$SCAFFOLD" web web-falsa 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "raiz dentro de proyectos sale con codigo $codigo: $salida"
  elif [ ! -e "$trabajo/proyectos/web-falsa/TAREAS.md" ]; then
    fail "dentro de proyectos no creo $trabajo/proyectos/web-falsa"
  elif [ -e "$trabajo/proyectos/proyectos" ]; then
    fail "dentro de proyectos se anidó proyectos/proyectos"
  else
    pass "dentro de proyectos crea sin anidar"
  fi
  rm -rf "$trabajo"
}

test_valid_web
test_valid_app
test_valid_webapp
test_invalid_names
test_prefix_mismatch
test_existing_folder
test_placeholders_replaced
test_fecha_compatibilidad
test_database_id_untouched
test_default_root
test_default_root_inside_proyectos

test_app_esqueleto() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" app app-taller --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "scaffold app para esqueleto sale con codigo $codigo: $salida"
    rm -rf "$root"
    return
  fi
  base="$root/app-taller"
  for f in tsconfig.json public/js/vendor/htmx.min.js public/js/vendor/alpine.min.js public/galeria.html public/css/styles.css; do
    if [ -e "$base/$f" ]; then
      pass "existe $f"
    else
      fail "falta $base/$f"
    fi
  done
  if grep -q '"jsxImportSource": "hono/jsx"' "$base/tsconfig.json"; then
    pass "tsconfig trae jsxImportSource"
  else
    fail "tsconfig sin jsxImportSource"
  fi
  if grep -q 'css/styles.css' "$base/public/galeria.html" && ! grep -q 'http' "$base/public/galeria.html"; then
    pass "galeria enlaza solo css local"
  else
    fail "galeria con enlaces no locales"
  fi
  if grep -q '"hono": "4.13.23"' "$base/package.json" && grep -q '"wrangler": "4.169.1"' "$base/package.json"; then
    pass "package.json mantiene hono/wrangler pinneados"
  else
    fail "package.json perdió los pins"
  fi
  rm -rf "$root"
}

test_app_esqueleto

test_version_stamp() {
  root=$(mktemp -d)
  salida=$(bash "$SCAFFOLD" web web-docu --root "$root" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "scaffold para version sale con codigo $codigo: $salida"
    rm -rf "$root"
    return
  fi
  if grep -Eq 'crear-proyecto-cloudflare v[0-9]+\.[0-9]+\.[0-9]+' "$root/web-docu/TAREAS.md"; then
    pass "TAREAS trae la version estampada"
  else
    fail "TAREAS sin version estampada"
  fi
  rm -rf "$root"
}

test_version_stamp

printf 'resumen: %s ok, %s fallas\n' "$pasadas" "$fallidas"
[ "$fallidas" -eq 0 ]
