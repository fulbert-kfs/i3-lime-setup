#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out_dir="$ROOT/docs/previews"
mkdir -p "$out_dir"

for d in "$ROOT"/themes/*/theme.env; do
  [ -f "$d" ] || continue
  # shellcheck disable=SC1090
  source "$d"
  name="${THEME_NAME:-$(basename "$(dirname "$d")")}"
  label="${THEME_LABEL:-$name}"
  cat > "$out_dir/${name}.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="900" height="420" viewBox="0 0 900 420">
  <rect width="900" height="420" fill="${BG}"/>
  <rect x="24" y="24" width="852" height="320" rx="10" fill="${BG2}" stroke="${BG3}"/>
  <rect x="24" y="344" width="852" height="52" rx="0" fill="${BG2}" stroke="${BG3}"/>
  <text x="48" y="72" font-family="DejaVu Sans Mono, monospace" font-size="28" fill="${FG}">${label}</text>
  <text x="48" y="108" font-family="DejaVu Sans Mono, monospace" font-size="16" fill="${FG_DIM}">i3 Lime Setup theme preview</text>
  <rect x="48" y="140" width="180" height="42" rx="6" fill="${ACCENT}"/>
  <text x="68" y="167" font-family="DejaVu Sans, sans-serif" font-size="16" fill="${BLACK}">Focused</text>
  <rect x="244" y="140" width="180" height="42" rx="6" fill="${BG3}" stroke="${BG3}"/>
  <text x="264" y="167" font-family="DejaVu Sans, sans-serif" font-size="16" fill="${FG}">Window</text>
  <rect x="440" y="140" width="180" height="42" rx="6" fill="${URGENT}"/>
  <text x="460" y="167" font-family="DejaVu Sans, sans-serif" font-size="16" fill="${BLACK}">Urgent</text>
  <text x="48" y="240" font-family="DejaVu Sans Mono, monospace" font-size="16" fill="${ACCENT}">$ i3-lime theme ${name}</text>
  <text x="48" y="270" font-family="DejaVu Sans Mono, monospace" font-size="15" fill="${FG_DIM}">bg ${BG}  accent ${ACCENT}  fg ${FG}</text>
  <rect x="48" y="354" width="120" height="32" fill="${ACCENT}"/>
  <text x="66" y="375" font-family="DejaVu Sans Mono, monospace" font-size="14" fill="${BLACK}">1: all</text>
  <text x="186" y="375" font-family="DejaVu Sans Mono, monospace" font-size="14" fill="${FG_DIM}">2: dev</text>
  <text x="258" y="375" font-family="DejaVu Sans Mono, monospace" font-size="14" fill="${FG_DIM}">3: sys</text>
  <text x="330" y="375" font-family="DejaVu Sans Mono, monospace" font-size="14" fill="${FG_DIM}">4: sec</text>
  <text x="640" y="375" font-family="DejaVu Sans Mono, monospace" font-size="14" fill="${FG_DIM}">FR  CPU  MEM  12:00</text>
  <text x="820" y="375" font-family="DejaVu Sans Mono, monospace" font-size="14" fill="${ACCENT}">⏻</text>
</svg>
SVG
  echo "generated: docs/previews/${name}.svg"
done
