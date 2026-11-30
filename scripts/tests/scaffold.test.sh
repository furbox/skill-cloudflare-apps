#!/usr/bin/env bash
# Tests for scripts/scaffold.sh with temporary roots created with mktemp -d.
# Usage: bash scripts/tests/scaffold.test.sh from any directory.
# Writes nothing inside the repo: each case uses its own temporary --root,
# except the default-root case, which enters a temporary directory.

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
SCAFFOLD="$TEST_DIR/../scaffold.sh"

passed=0
failed=0

pass() { passed=$((passed + 1)); printf 'pass: %s\n' "$1"; }
fail() { failed=$((failed + 1)); printf 'FAIL: %s\n' "$1"; }

# Verifies that every relative path exists under the given base.
assert_all_exist() {
  base="$1"; shift
  missing=0
  for rel in "$@"; do
    if [ ! -e "$base/$rel" ]; then
      fail "missing file $base/$rel"
      missing=1
    fi
  done
  return "$missing"
}

test_valid_web() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" web web-tienda --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "valid web exits with code $code: $output"
  elif assert_all_exist "$root/web-tienda" TAREAS.md README.md wrangler.jsonc public/index.html public/css/styles.css public/js/.gitkeep public/img/.gitkeep; then
    pass "valid web creates the expected tree"
  fi
  rm -rf "$root"
}

test_valid_app() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" app app-taller --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "valid app exits with code $code: $output"
  elif assert_all_exist "$root/app-taller" TAREAS.md README.md wrangler.jsonc package.json src/index.js src/config.js src/routes.js migrations/0001_inicial.sql test/index.test.js public/css/.gitkeep public/js/.gitkeep public/img/.gitkeep src/controllers/.gitkeep src/models/.gitkeep src/views/layouts/.gitkeep src/middleware/.gitkeep src/services/.gitkeep; then
    pass "valid app creates the expected tree"
  fi
  rm -rf "$root"
}

test_valid_webapp() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" web-app web-app-contable --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "valid web-app exits with code $code: $output"
  elif assert_all_exist "$root/web-app-contable" TAREAS.md README.md web/wrangler.jsonc web/public/index.html web/public/css/styles.css web/public/js/.gitkeep app/wrangler.jsonc app/package.json app/src/index.js app/src/config.js app/src/routes.js app/migrations/0001_inicial.sql app/test/index.test.js; then
    pass "valid web-app creates the combined expected tree"
  fi
  rm -rf "$root"
}

test_invalid_names() {
  for nombre in tienda web-Tienda "web-clínica-dental"; do
    root=$(mktemp -d)
    output=$(bash "$SCAFFOLD" web "$nombre" --root "$root" 2>&1)
    code=$?
    if [ "$code" -ne 2 ]; then
      fail "invalid name '$nombre' sale con code $code (expected 2)"
    elif [ -e "$root/$nombre" ]; then
      fail "invalid name '$nombre' created the folder"
    else
      pass "invalid name '$nombre' rejected without creating anything"
    fi
    rm -rf "$root"
  done
}

test_prefix_mismatch() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" app web-tienda --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 2 ]; then
    fail "mismatched type prefix sale con code $code (expected 2)"
  elif [ -e "$root/web-tienda" ]; then
    fail "mismatched type prefix created the folder"
  else
    pass "mismatched type prefix rejected without creating anything"
  fi
  rm -rf "$root"
}

test_existing_folder() {
  root=$(mktemp -d)
  mkdir -p "$root/web-tienda"
  printf 'intacto\n' > "$root/web-tienda/marca.txt"
  output=$(bash "$SCAFFOLD" web web-tienda --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 3 ]; then
    fail "existing folder exits with code $code (expected 3)"
  elif [ ! -e "$root/web-tienda/TAREAS.md" ] && [ "$(cat "$root/web-tienda/marca.txt")" = "intacto" ]; then
    pass "existing folder untouched"
  else
    fail "existing folder was modified"
  fi
  rm -rf "$root"
}

test_placeholders_replaced() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" web web-tienda --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "scaffold for placeholders exits with code $code: $output"
    rm -rf "$root"
    return
  fi
  if grep -q "web-tienda" "$root/web-tienda/TAREAS.md" && grep -q "web-tienda" "$root/web-tienda/README.md" && grep -q "web-tienda" "$root/web-tienda/wrangler.jsonc"; then
    pass "the name replaces the placeholders en TAREAS, README y wrangler"
  else
    fail "the name is missing from the generated files"
  fi
  if grep -rq '<nombre-del-proyecto>' "$root/web-tienda" || grep -rq '&lt;nombre' "$root/web-tienda"; then
    fail "unreplaced <nombre> placeholders remain"
  else
    pass "no <nombre> placeholders remain"
  fi
  rm -rf "$root"
}

test_database_id_untouched() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" app app-taller --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "scaffold for database-id exits with code $code: $output"
  elif grep -q '<database-id-pendiente>' "$root/app-taller/wrangler.jsonc"; then
    pass "<database-id-pendiente> stays intact"
  else
    fail "<database-id-pendiente> was modified"
  fi
  rm -rf "$root"
}

test_default_root() {
  # Without --root the scaffold uses $PWD/proyectos of the project where it runs.
  workdir=$(mktemp -d)
  output=$(cd "$workdir" && bash "$SCAFFOLD" web web-falsa 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "default root exits with code $code: $output"
  elif [ -e "$workdir/proyectos/web-falsa/TAREAS.md" ]; then
    pass "without --root creates under \$PWD/proyectos"
  else
    fail "without --root did not create under \$PWD/proyectos"
  fi
  rm -rf "$workdir"
}

test_compat_date() {
  root=$(mktemp -d)
  hoy=$(date +%F)
  bash "$SCAFFOLD" web web-tienda --root "$root" >/dev/null 2>&1
  bash "$SCAFFOLD" app app-taller --root "$root" >/dev/null 2>&1
  falla=0
  for f in "$root/web-tienda/wrangler.jsonc" "$root/app-taller/wrangler.jsonc"; do
    if grep -q '<fecha-compatibilidad>' "$f"; then
      fail "<fecha-compatibilidad> left unreplaced in $f"
      falla=1
    elif ! grep -Eq "\"compatibility_date\": \"$hoy\"" "$f"; then
      fail "compatibility_date lacks the current date in $f"
      falla=1
    fi
  done
  if [ "$falla" -eq 0 ]; then
    pass "compatibility_date carries the current date in web and app"
  fi
  rm -rf "$root"
}

test_default_root_in_projects() {
  # If the cwd is already a proyectos folder, the scaffold creates there without nesting.
  workdir=$(mktemp -d)
  mkdir -p "$workdir/proyectos"
  output=$(cd "$workdir/proyectos" && bash "$SCAFFOLD" web web-falsa 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "root inside proyectos sale con code $code: $output"
  elif [ ! -e "$workdir/proyectos/web-falsa/TAREAS.md" ]; then
    fail "inside proyectos did not create $workdir/proyectos/web-falsa"
  elif [ -e "$workdir/proyectos/proyectos" ]; then
    fail "nested proyectos/proyectos inside proyectos"
  else
    pass "creates inside proyectos without nesting"
  fi
  rm -rf "$workdir"
}

test_valid_web
test_valid_app
test_valid_webapp
test_invalid_names
test_prefix_mismatch
test_existing_folder
test_placeholders_replaced
test_compat_date
test_database_id_untouched
test_default_root
test_default_root_in_projects

test_app_skeleton() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" app app-taller --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "scaffold app for skeleton exits with code $code: $output"
    rm -rf "$root"
    return
  fi
  base="$root/app-taller"
  for f in tsconfig.json public/js/vendor/htmx.min.js public/js/vendor/alpine.min.js public/galeria.html public/css/styles.css; do
    if [ -e "$base/$f" ]; then
      pass "exists $f"
    else
      fail "missing $base/$f"
    fi
  done
  if grep -q '"jsxImportSource": "hono/jsx"' "$base/tsconfig.json"; then
    pass "tsconfig carries jsxImportSource"
  else
    fail "tsconfig lacks jsxImportSource"
  fi
  if grep -q 'css/styles.css' "$base/public/galeria.html" && ! grep -q 'http' "$base/public/galeria.html"; then
    pass "galeria links only local css"
  else
    fail "galeria has non-local links"
  fi
  if grep -q '"hono": "4.13.23"' "$base/package.json" && grep -q '"wrangler": "4.169.1"' "$base/package.json"; then
    pass "package.json keeps hono/wrangler pinned"
  else
    fail "package.json lost the pins"
  fi
  rm -rf "$root"
}

test_app_skeleton

test_version_stamp() {
  root=$(mktemp -d)
  output=$(bash "$SCAFFOLD" web web-docu --root "$root" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "scaffold for version exits with code $code: $output"
    rm -rf "$root"
    return
  fi
  if grep -Eq 'crear-proyecto-cloudflare v[0-9]+\.[0-9]+\.[0-9]+' "$root/web-docu/TAREAS.md"; then
    pass "TAREAS carries the stamped version"
  else
    fail "TAREAS lacks the stamped version"
  fi
  rm -rf "$root"
}

test_version_stamp

printf 'summary: %s passed, %s failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
