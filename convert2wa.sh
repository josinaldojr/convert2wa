#!/bin/sh
# convert2wa_sh_compat_v2.sh — Converte .webm (ou um arquivo único) para .mp4
# Uso:
#   sh convert2wa_sh_compat_v2.sh <pasta-ou-arquivo> [--status] [--maxdur SEG] [--start HH:MM:SS] [--crf N] [--width W] [--fps N] [--out DIR]
# Requisito: ffmpeg
set -eu

usage() {
  echo "Uso: $0 <pasta-ou-arquivo> [opções]"
  echo ""
  echo "Opções:"
  echo "  --status            Atalho para cortar para 30s (Status/Stories)."
  echo "  --maxdur SEG        Define duração máxima em segundos (ex.: 60)."
  echo "  --start HH:MM:SS    Inicia a partir desse tempo (ex.: 00:00:10)."
  echo "  --crf N             Qualidade H.264 (padrão: 23; maior = arquivo menor)."
  echo "  --width W           Largura máx. (padrão: 1280; mantém proporção)."
  echo "  --fps N             Frames por segundo (padrão: 30)."
  echo "  --out DIR           Diretório de saída (padrão: mesmo do arquivo)."
  echo "  -h, --help          Ajuda."
  exit 1
}

# Defaults
CRF=23
WIDTH=1280
FPS=30
AUDIO_BR="128k"
PRESET="veryfast"
CUT_STATUS=0
MAXDUR=""
START_TIME=""
OUT_DIR=""
PATH_IN=""

# Parse args
while [ $# -gt 0 ]; do
  case "${1:-}" in
    -h|--help) usage ;;
    --crf) CRF="${2:-}"; shift 2 ;;
    --width) WIDTH="${2:-}"; shift 2 ;;
    --fps) FPS="${2:-}"; shift 2 ;;
    --start) START_TIME="${2:-}"; shift 2 ;;
    --status) CUT_STATUS=1; shift ;;
    --maxdur) MAXDUR="${2:-}"; shift 2 ;;
    --out) OUT_DIR="${2:-}"; shift 2 ;;
    *)
      if [ -z "${PATH_IN:-}" ]; then PATH_IN="$1"; shift
      else echo "Argumento desconhecido: $1" >&2; usage; fi
    ;;
  esac
done

[ -z "${PATH_IN:-}" ] && usage

# ffmpeg presente?
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Erro: ffmpeg não encontrado. Instale com: sudo apt update && sudo apt install -y ffmpeg" >&2
  exit 1
fi

# Helpers POSIX
dirname_p() { case "$1" in */*) echo "${1%/*}" ;; *) echo "." ;; esac; }
basename_p() { case "$1" in */*) echo "${1##*/}" ;; *) echo "$1" ;; esac; }
change_ext_to_mp4() { case "$1" in *.*) echo "${1%.*}.mp4" ;; *) echo "$1.mp4" ;; esac; }

convert_one() {
  in="$1"
  dir=$(dirname_p "$in")
  base=$(basename_p "$in")
  outbase=$(change_ext_to_mp4 "$base")

  if [ -n "$OUT_DIR" ]; then
    mkdir -p "$OUT_DIR"
    out="$OUT_DIR/$outbase"
    name_no_ext=$(basename_p "${out%.*}")
    outdir="$OUT_DIR"
  else
    out="$dir/$outbase"
    name_no_ext=$(basename_p "${out%.*}")
    outdir="$dir"
  fi

  # Evita sobrescrever
  if [ -e "$out" ]; then
    i=1
    while [ -e "$outdir/${name_no_ext}_$i.mp4" ]; do i=$((i+1)); done
    out="$outdir/${name_no_ext}_$i.mp4"
  fi

  VF="scale='if(gt(iw,$WIDTH),$WIDTH,iw)':'-2',fps=$FPS"

  # Duração: --status seta MAXDUR=30 se nada foi definido
  if [ "$CUT_STATUS" -eq 1 ] && [ -z "$MAXDUR" ]; then
    MAXDUR="30"
  fi

  echo "Convertendo: $in -> $out"
  if [ -n "$START_TIME" ] && [ -n "$MAXDUR" ]; then
    ffmpeg -y -hide_banner -loglevel error -stats \
      -i "$in" -ss "$START_TIME" -t "$MAXDUR" \
      -c:v libx264 -profile:v main -pix_fmt yuv420p -crf "$CRF" -preset "$PRESET" \
      -vf "$VF" -r "$FPS" \
      -c:a aac -b:a "$AUDIO_BR" -ac 2 \
      -movflags +faststart \
      "$out"
  elif [ -n "$START_TIME" ]; then
    ffmpeg -y -hide_banner -loglevel error -stats \
      -i "$in" -ss "$START_TIME" \
      -c:v libx264 -profile:v main -pix_fmt yuv420p -crf "$CRF" -preset "$PRESET" \
      -vf "$VF" -r "$FPS" \
      -c:a aac -b:a "$AUDIO_BR" -ac 2 \
      -movflags +faststart \
      "$out"
  elif [ -n "$MAXDUR" ]; then
    ffmpeg -y -hide_banner -loglevel error -stats \
      -i "$in" -t "$MAXDUR" \
      -c:v libx264 -profile:v main -pix_fmt yuv420p -crf "$CRF" -preset "$PRESET" \
      -vf "$VF" -r "$FPS" \
      -c:a aac -b:a "$AUDIO_BR" -ac 2 \
      -movflags +faststart \
      "$out"
  else
    ffmpeg -y -hide_banner -loglevel error -stats \
      -i "$in" \
      -c:v libx264 -profile:v main -pix_fmt yuv420p -crf "$CRF" -preset "$PRESET" \
      -vf "$VF" -r "$FPS" \
      -c:a aac -b:a "$AUDIO_BR" -ac 2 \
      -movflags +faststart \
      "$out"
  fi

  echo "OK: $out"
}

# Execução
if [ -d "$PATH_IN" ]; then
  found=0
  for f in "$PATH_IN"/*.webm "$PATH_IN"/*.WEBM "$PATH_IN"/*.WebM; do
    [ -e "$f" ] || continue
    found=1
    convert_one "$f"
  done
  if [ "$found" -eq 0 ]; then
    echo "Nenhum arquivo .webm encontrado em: $PATH_IN" >&2
    exit 1
  fi
elif [ -f "$PATH_IN" ]; then
  convert_one "$PATH_IN"
else
  echo "Caminho não existe: $PATH_IN" >&2
  exit 1
fi
