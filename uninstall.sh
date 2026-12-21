#!/usr/bin/env bash
set -euo pipefail

# Restaure le dernier backup créé par install.sh

BACKUP_ROOT="$HOME/.config/i3-lime-backup"
STATE_DIR="$HOME/.config/i3-lime-setup"
LAUNCHER="$HOME/.local/bin/i3-lime-theme"

log()  { printf "\033[1;32m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[err]\033[0m %s\n" "$*" >&2; }

if [ ! -d "$BACKUP_ROOT" ]; then
  err "Aucun backup trouvé dans $BACKUP_ROOT"
  exit 1
fi

latest="$(ls -1 "$BACKUP_ROOT" | sort | tail -n 1)"
if [ -z "$latest" ]; then
  err "Aucun backup trouvé."
  exit 1
fi

BACKUP_DIR="$BACKUP_ROOT/$latest"
log "Restauration du backup: $BACKUP_DIR"

restore() {
  local name="$1"
  local dest="$2"
  if [ -e "$BACKUP_DIR/$name" ] || [ -L "$BACKUP_DIR/$name" ]; then
    mkdir -p "$(dirname "$dest")"
    rm -rf "$dest"
    cp -a "$BACKUP_DIR/$name" "$dest"
    log "Restauré: $dest"
  else
    warn "Absent du backup: $name (ignoré)"
  fi
}

restore "i3" "$HOME/.config/i3"
restore "i3status" "$HOME/.config/i3status"
restore "rofi" "$HOME/.config/rofi"
restore "dunst" "$HOME/.config/dunst"
restore "picom" "$HOME/.config/picom"
restore "gtk-3.0" "$HOME/.config/gtk-3.0"
restore "gtkrc-2.0" "$HOME/.gtkrc-2.0"
restore "konsolerc" "$HOME/.config/konsolerc"
restore "konsole-Profile-1.profile" "$HOME/.local/share/konsole/Profile 1.profile"
restore "konsole-LimeDark.colorscheme" "$HOME/.local/share/konsole/LimeDark.colorscheme"
restore "xprofile" "$HOME/.xprofile"

# Clean up installed helpers (only our known files)
for f in "$HOME/.local/bin/i3-lime-theme" "$HOME/.local/bin/i3-lime"; do
  if [ -f "$f" ]; then
    rm -f "$f"
    log "Supprimé: $f"
  fi
done
if [ -d "$STATE_DIR" ]; then
  rm -rf "$STATE_DIR"
  log "Supprimé: $STATE_DIR"
fi

log "Restauration terminée. Recharge i3 ou déconnecte-toi."
