#!/usr/bin/env bash
# Tests for scripts/validar-cabeceras.sh with temporary directories.
# Usage: bash scripts/tests/validar-cabeceras.test.sh from any directory.
# Writes nothing inside the repo: each case uses a mktemp -d directory.

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
VALIDAR="$TEST_DIR/../validar-cabeceras.sh"

passed=0
failed=0

pass() { passed=$((passed + 1)); printf 'pass: %s\n' "$1"; }
fail() { failed=$((failed + 1)); printf 'FAIL: %s\n' "$1"; }

test_detects_missing() {
  dir=$(mktemp -d)
  printf '// Test header: line one.\n// Used by this test as a valid file.\n// Depends on nothing.\nconsole.log(1);\n' > "$dir/with-header.js"
  printf 'console.log(1);\n' > "$dir/missing-header.js"
  output=$(bash "$VALIDAR" "$dir" 2>&1)
  code=$?
  if [ "$code" -ne 1 ]; then
    fail "file without header exits with code $code (expected 1): $output"
  elif printf '%s' "$output" | grep -q "missing-header.js" && ! printf '%s' "$output" | grep -q "with-header.js"; then
    pass "names only the file without header"
  else
    fail "unexpected output: $output"
  fi
  rm -rf "$dir"
}

test_all_headers_ok() {
  dir=$(mktemp -d)
  printf '// Test header: line one.\n// Test header: line two.\nconsole.log(1);\n' > "$dir/a.js"
  printf '/* Test header: line one. */\n/* Test header: line two. */\nbody {}\n' > "$dir/b.css"
  printf '<!-- Test header: line one. -->\n<!-- Test header: line two. -->\n<p>Hello</p>\n' > "$dir/c.html"
  printf -- '-- Test header: line one.\n-- Test header: line two.\nSELECT 1;\n' > "$dir/d.sql"
  printf '# Test header: line one.\n# Test header: line two.\necho hello\n' > "$dir/e.sh"
  mkdir -p "$dir/node_modules"
  printf 'no header\n' > "$dir/node_modules/ignored.js"
  output=$(bash "$VALIDAR" "$dir" 2>&1)
  code=$?
  if [ "$code" -ne 0 ]; then
    fail "all with headers exits with code $code (expected 0): $output"
  elif printf '%s' "$output" | grep -q "Headers OK (5 files)"; then
    pass "all with headers reports Headers OK (5 files)"
  else
    fail "unexpected output: $output"
  fi
  rm -rf "$dir"
}

test_detects_missing
test_all_headers_ok

printf 'summary: %s passed, %s failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
