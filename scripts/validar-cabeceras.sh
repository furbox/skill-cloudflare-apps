#!/usr/bin/env bash
# Verifica que cada archivo de código bajo un directorio lleve cabecera en español.
# Uso: bash validar-cabeceras.sh <dir>; sale 0 con "Cabeceras OK (N archivos)" o 1 listando faltantes.
# Se omiten node_modules y .git; cuentan las líneas que empiezan con //, /*, *, <!--, -- o #.

if [ "$#" -ne 1 ]; then
  printf 'Error: falta el directorio. Uso: bash validar-cabeceras.sh <dir>\n' >&2
  exit 2
fi

dir="$1"
if [ ! -d "$dir" ]; then
  printf 'Error: no existe el directorio %s.\n' "$dir" >&2
  exit 2
fi

total=0
faltantes=0
while IFS= read -r archivo; do
  total=$((total + 1))
  lineas=$(head -n 5 "$archivo" | grep -Ec '^[[:space:]]*(//|/\*|\*|<!--|--|#)' || true)
  if [ "$lineas" -ge 2 ]; then
    continue
  fi
  printf 'Falta cabecera en español (2 lineas de comentario en las 5 primeras): %s\n' "$archivo"
  faltantes=$((faltantes + 1))
done <<EOF
$(find "$dir" -type d \( -name node_modules -o -name .git \) -prune -o -type f \( -name '*.js' -o -name '*.css' -o -name '*.html' -o -name '*.sql' -o -name '*.sh' \) -print | LC_ALL=C sort)
EOF

if [ "$faltantes" -gt 0 ]; then
  exit 1
fi
printf 'Cabeceras OK (%s archivos)\n' "$total"
