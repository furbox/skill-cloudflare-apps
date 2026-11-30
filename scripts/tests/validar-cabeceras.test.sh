#!/usr/bin/env bash
# Pruebas de scripts/validar-cabeceras.sh con directorios temporales.
# Uso: bash scripts/tests/validar-cabeceras.test.sh desde cualquier directorio.
# No escribe nada dentro del repo: cada caso usa un directorio de mktemp -d.

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
VALIDAR="$TEST_DIR/../validar-cabeceras.sh"

pasadas=0
fallidas=0

pass() { pasadas=$((pasadas + 1)); printf 'ok: %s\n' "$1"; }
fail() { fallidas=$((fallidas + 1)); printf 'FALLA: %s\n' "$1"; }

test_detects_missing() {
  dir=$(mktemp -d)
  printf '// Cabecera de prueba: linea uno.\n// La usa este test como archivo valido.\n// Depende de nada.\nconsole.log(1);\n' > "$dir/con-cabecera.js"
  printf 'console.log(1);\n' > "$dir/sin-cabecera.js"
  salida=$(bash "$VALIDAR" "$dir" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 1 ]; then
    fail "archivo sin cabecera sale con codigo $codigo (esperado 1): $salida"
  elif printf '%s' "$salida" | grep -q "sin-cabecera.js" && ! printf '%s' "$salida" | grep -q "con-cabecera.js"; then
    pass "nombra solo el archivo sin cabecera"
  else
    fail "salida inesperada: $salida"
  fi
  rm -rf "$dir"
}

test_all_headers_ok() {
  dir=$(mktemp -d)
  printf '// Cabecera de prueba: linea uno.\n// Cabecera de prueba: linea dos.\nconsole.log(1);\n' > "$dir/a.js"
  printf '/* Cabecera de prueba: linea uno. */\n/* Cabecera de prueba: linea dos. */\nbody {}\n' > "$dir/b.css"
  printf '<!-- Cabecera de prueba: linea uno. -->\n<!-- Cabecera de prueba: linea dos. -->\n<p>Hola</p>\n' > "$dir/c.html"
  printf -- '-- Cabecera de prueba: linea uno.\n-- Cabecera de prueba: linea dos.\nSELECT 1;\n' > "$dir/d.sql"
  printf '# Cabecera de prueba: linea uno.\n# Cabecera de prueba: linea dos.\necho hola\n' > "$dir/e.sh"
  mkdir -p "$dir/node_modules"
  printf 'sin cabecera\n' > "$dir/node_modules/ignorado.js"
  salida=$(bash "$VALIDAR" "$dir" 2>&1)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    fail "todo con cabecera sale con codigo $codigo (esperado 0): $salida"
  elif printf '%s' "$salida" | grep -q "Cabeceras OK (5 archivos)"; then
    pass "todo con cabecera reporta Cabeceras OK (5 archivos)"
  else
    fail "salida inesperada: $salida"
  fi
  rm -rf "$dir"
}

test_detects_missing
test_all_headers_ok

printf 'resumen: %s ok, %s fallas\n' "$pasadas" "$fallidas"
[ "$fallidas" -eq 0 ]
