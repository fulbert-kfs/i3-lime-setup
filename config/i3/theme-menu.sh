#!/usr/bin/env bash
set -euo pipefail
# Wrapper for installed config location
STATE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/i3-lime-setup"
if [ -x "$STATE_DIR/scripts/theme-menu.sh" ]; then
  exec bash "$STATE_DIR/scripts/theme-menu.sh" "$@"
fi
# fallback to repo-relative when running from source checkout
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if [ -x "$ROOT/scripts/theme-menu.sh" ]; then
  exec bash "$ROOT/scripts/theme-menu.sh" "$@"
fi
notify-send "i3 Lime Setup" "theme-menu.sh introuvable" 2>/dev/null || true
exit 1
