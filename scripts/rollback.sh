#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/common.sh"

BACKUP_ROOT="$I3LIME_BACKUP_ROOT"
[ -d "$BACKUP_ROOT" ] || die "Aucun backup trouvé dans $BACKUP_ROOT"
latest="$(ls -1 "$BACKUP_ROOT" | sort | tail -n 1)"
[ -n "$latest" ] || die "Aucun backup trouvé."
log "Dernier backup: $BACKUP_ROOT/$latest"
exec bash "$ROOT/uninstall.sh"
