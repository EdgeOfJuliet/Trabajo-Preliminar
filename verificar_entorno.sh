#!/usr/bin/env bash
# entorno_alt.sh - Reporte de sistema (versión alternativa)

set -euo pipefail

OUT_DIR="./salidas"
mkdir -p "$OUT_DIR"

ts="$(date '+%Y%m%d-%H%M%S')"
rep="$OUT_DIR/entorno_${ts}.log"

say() { printf '%s\n' "$*" | tee -a "$rep"; }

get_os() {
  if [[ -r /etc/os-release ]]; then
    awk -F= '
      $1=="PRETTY_NAME"{gsub(/"/,"",$2); print $2}
    ' /etc/os-release
  else
    echo "OS desconocido"
  fi
}

disk_root_pct() {
  df -P / | awk 'NR==2 {gsub("%","",$5); print $5}'
}

main() {
  : > "$rep"  # limpia/crea el reporte

  say "===== REPORTE ENTORNO ====="
  say "Fecha   : $(date)"
  say "Usuario : $(id -un)"
  say "Host    : $(hostname)"
  say "OS      : $(get_os)"
  say "Kernel  : $(uname -r)"
  say ""

  say "---- UPTIME ----"
  uptime | tee -a "$rep"
  say ""

  say "---- DISCO (df -h) ----"
  df -h | tee -a "$rep"
  say ""

  # Umbral configurable por argumento, default 85
  local umbral="${1:-85}"
  local uso
  uso="$(disk_root_pct)"

  say "---- CHEQUEO UMBRAL / ----"
  say "Uso / = ${uso}% | Umbral = ${umbral}%"

  if (( uso >= umbral )); then
    say "ACCION: Recomendar limpieza / expansión de almacenamiento."
  else
    say "ACCION: Sin acciones requeridas."
  fi

  say ""
  say "Reporte guardado en: $rep"
}

main "${1:-}"
