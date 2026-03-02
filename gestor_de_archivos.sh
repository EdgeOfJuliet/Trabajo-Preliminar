#!/usr/bin/env bash
# archivos_alt.sh - Gestor de archivos (versión alternativa)

set -euo pipefail

ROOT="./lab_files"
mkdir -p "$ROOT"

usage() {
  cat <<EOF
Uso:
  $0 mk <nombre>                Crea archivo vacío en $ROOT
  $0 write <nombre> <texto>     Escribe texto (sobrescribe)
  $0 cp <nombre> <nuevo_nombre> Copia dentro de $ROOT
  $0 chmod <nombre> <modo>      Cambia permisos (ej: 640, 755)
  $0 purge <dias>               Elimina archivos > N días en $ROOT

Ejemplos:
  $0 mk a.txt
  $0 write a.txt "hola"
  $0 cp a.txt b.txt
  $0 chmod a.txt 600
  $0 purge 7
EOF
}

must_exist() {
  [[ -e "$1" ]] || { echo "❌ No existe: $1"; exit 2; }
}

is_number() {
  [[ "$1" =~ ^[0-9]+$ ]]
}

cmd="${1:-}"
shift || true

case "$cmd" in
  mk)
    [[ $# -eq 1 ]] || { usage; exit 1; }
    touch "$ROOT/$1"
    echo "✅ Creado: $ROOT/$1"
    ;;

  write)
    [[ $# -ge 2 ]] || { usage; exit 1; }
    file="$ROOT/$1"; shift
    printf '%s\n' "$*" > "$file"
    echo "✅ Escrito: $file"
    ;;

  cp)
    [[ $# -eq 2 ]] || { usage; exit 1; }
    src="$ROOT/$1"; dst="$ROOT/$2"
    must_exist "$src"
    cp -v "$src" "$dst"
    ;;

  chmod)
    [[ $# -eq 2 ]] || { usage; exit 1; }
    file="$ROOT/$1"; mode="$2"
    must_exist "$file"
    chmod "$mode" "$file"
    echo "✅ Permisos: $(ls -l "$file")"
    ;;

  purge)
    [[ $# -eq 1 ]] || { usage; exit 1; }
    days="$1"
    is_number "$days" || { echo "❌ Días inválidos"; exit 1; }

    echo "Archivos en $ROOT con más de $days días:"
    find "$ROOT" -type f -mtime +"$days" -print

    echo "Eliminando..."
    find "$ROOT" -type f -mtime +"$days" -delete
    echo "✅ Purga completada."
    ;;

  *)
    usage
    exit 1
    ;;
esac
