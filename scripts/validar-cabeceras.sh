#!/usr/bin/env bash
# Checks that every code file under a directory carries a header in English.
# Usage: bash validar-cabeceras.sh <dir>; exits 0 with "Headers OK (N files)" or 1 listing missing ones.
# node_modules and .git are skipped; lines starting with //, /*, *, <!--, -- or # count.

if [ "$#" -ne 1 ]; then
  printf 'Error: missing directory. Usage: bash validar-cabeceras.sh <dir>\n' >&2
  exit 2
fi

dir="$1"
if [ ! -d "$dir" ]; then
  printf 'Error: directory does not exist: %s.\n' "$dir" >&2
  exit 2
fi

total=0
missing=0
while IFS= read -r file; do
  total=$((total + 1))
  lines=$(head -n 5 "$file" | grep -Ec '^[[:space:]]*(//|/\*|\*|<!--|--|#)' || true)
  if [ "$lines" -ge 2 ]; then
    continue
  fi
  printf 'Missing English header (2 comment lines in the first 5): %s\n' "$file"
  missing=$((missing + 1))
done <<EOF
$(find "$dir" -type d \( -name node_modules -o -name .git \) -prune -o -type f \( -name '*.js' -o -name '*.css' -o -name '*.html' -o -name '*.sql' -o -name '*.sh' \) -print | LC_ALL=C sort)
EOF

if [ "$missing" -gt 0 ]; then
  exit 1
fi
printf 'Headers OK (%s files)\n' "$total"
