#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/common.sh"

if [ ! -d "$ROOT/.git" ]; then
  die "Ce dossier n'est pas un checkout git. Clone le repo puis relance: i3-lime update"
fi

cd "$ROOT"
log "Mise à jour du repo: $ROOT"
run git pull --ff-only
log "OK. Pour ré-appliquer les configs locales: ./install.sh --no-packages --theme $(current_theme_name)"
