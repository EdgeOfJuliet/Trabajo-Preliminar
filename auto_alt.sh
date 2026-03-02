#!/usr/bin/env bash
# auto_alt.sh - Automatización (versión alternativa)

set -euo pipefail

OUT="./salidas"
mkdir -p "$OUT"
ts="$(date '+%Y%m%d-%H%M%S')"
rep="$OUT/auto_${ts}.txt"

log(){ echo "$*" | tee -a "$rep"; }

ask_temp_dir() {
  local def="/tmp/ti_temp_alt"
  local tries=0
  local max=3
  local dir=""

  while (( tries < max )); do
    read -r -p "Temp dir (Enter=$def): " dir
    dir="${dir:-$def}"

    if [[ -d "$dir" ]]; then
      echo "$dir"
      return 0
    fi
    log "⚠️ No existe: $dir (intento $((tries+1))/$max)"
    ((tries++))
  done

  mkdir -p "$def"
  log "Se creó: $def"
  echo "$def"
}

clean_old() {
  local dir="$1"
  local days="$2"
  log "== Limpieza: $dir (>$days días) =="

  # muestra candidatos y cuenta
  candidates="$(find "$dir" -type f -mtime +"$days" -print 2>>"$rep" || true)"
  if [[ -z "$candidates" ]]; then
    log "No hay archivos antiguos."
    return 0
  fi

  log "Candidatos:"
  echo "$candidates" | tee -a "$rep"

  echo "$candidates" | while read -r f; do
    rm -f "$f"
  done

  log "Eliminación finalizada."
}

disk_report_awk() {
  log ""
  log "== Reporte DISCO (awk) =="
  df -h | awk '
    NR==1 {next}
    {printf "MONTADO:%-12s USO:%-5s DISP:%-7s FS:%s\n", $6, $5, $4, $1}
  ' | tee -a "$rep"
}

sed_replace() {
  local file="./lab_files/demo_sed.txt"
  mkdir -p ./lab_files

  if [[ ! -f "$file" ]]; then
    printf "Servicio TEMP activo\nTEMP debe ser reemplazado\n" > "$file"
  fi

  log ""
  log "== sed replace =="
  read -r -p "Buscar (Enter=TEMP): " a
  a="${a:-TEMP}"
  read -r -p "Reemplazar por (Enter=PROD): " b
  b="${b:-PROD}"

  log "-- Antes --"
  cat "$file" | tee -a "$rep"

  # sed -i con backup
  sed -i.bak "s/${a}/${b}/g" "$file"

  log "-- Después --"
  cat "$file" | tee -a "$rep"
  log "Backup: ${file}.bak"
}

cron_add() {
  log ""
  log "== Cron =="

  local script_path
  script_path="$(pwd)/bin/entorno_alt.sh"
  local cron_line="15 8 * * * bash \"$script_path\" 85 >> \"$HOME/entorno_alt_cron.log\" 2>&1"

  if [[ ! -f "$script_path" ]]; then
    log "❌ No se encontró: $script_path (ejecuta desde la raíz del proyecto)"
    return 0
  fi

  # evita duplicar: si ya existe, no lo vuelve a poner
  if crontab -l 2>/dev/null | grep -Fq "$script_path"; then
    log "Ya existe un cron para entorno_alt.sh"
  else
    (crontab -l 2>/dev/null; echo "$cron_line") | crontab -
    log "Cron agregado:"
    log "$cron_line"
  fi

  log "Verifica con: crontab -l"
}

main() {
  : > "$rep"
  log "===== REPORTE AUTOMATIZACIÓN (ALT) ====="
  log "Fecha: $(date)"
  log "Host : $(hostname)"
  log "User : $(id -un)"
  log ""

  dir="$(ask_temp_dir)"
  read -r -p "Días para limpiar (Enter=2): " days
  days="${days:-2}"
  [[ "$days" =~ ^[0-9]+$ ]] || { log "Días inválidos, usando 2"; days=2; }

  clean_old "$dir" "$days"
  disk_report_awk
  sed_replace
  cron_add

  log ""
  log "✅ Reporte guardado: $rep"
}

main
