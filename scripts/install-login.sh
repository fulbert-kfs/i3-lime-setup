#!/usr/bin/env bash
set -euo pipefail

# Install themed LightDM greeter (slick-greeter or lightdm-gtk-greeter).
# Usage: ./scripts/install-login.sh [theme]

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME="${1:-lime}"
SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

log()  { printf "\033[1;32m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[err]\033[0m %s\n" "$*" >&2; }

THEME_FILE="$REPO_DIR/themes/$THEME/theme.env"
if [ ! -f "$THEME_FILE" ]; then
  # maybe installed location
  THEME_FILE="$HOME/.config/i3-lime-setup/themes/$THEME/theme.env"
fi
if [ ! -f "$THEME_FILE" ]; then
  err "Thème inconnu: $THEME"
  exit 1
fi
# shellcheck disable=SC1090
source "$THEME_FILE"

BG_PATH="/usr/share/backgrounds/i3-lime-setup"
WALL="$BG_PATH/City_dark.png"

log "Installation du fond d'écran de connexion..."
$SUDO mkdir -p "$BG_PATH"
$SUDO cp -f "$REPO_DIR/wallpapers/City_dark.png" "$WALL"

# Pick GTK theme/icon based on theme
GTK_THEME="${GTK_THEME:-Adwaita-dark}"
ICON_THEME="${ICON_THEME:-Papirus-Dark}"

# slick-greeter (Linux Mint / some Debian)
if [ -d /etc/lightdm ] && { [ -f /etc/lightdm/slick-greeter.conf ] || command -v slick-greeter >/dev/null 2>&1; }; then
  log "Configuration de slick-greeter..."
  $SUDO mkdir -p /etc/lightdm
  $SUDO tee /etc/lightdm/slick-greeter.conf >/dev/null <<EOF
[Greeter]
background=${WALL}
theme-name=${GTK_THEME}
icon-theme-name=${ICON_THEME}
font-name=DejaVu Sans 11
draw-grid=false
show-clock=true
clock-format=%H:%M  •  %a %d %b
activate-numlock=false
draw-user-backgrounds=false
EOF
  ok_slick=1
else
  ok_slick=0
fi

# lightdm-gtk-greeter (common on Kali/XFCE)
if [ -d /etc/lightdm ] && { [ -f /etc/lightdm/lightdm-gtk-greeter.conf ] || command -v lightdm-gtk-greeter >/dev/null 2>&1 || [ -d /usr/share/lightdm-gtk-greeter.conf.d ]; }; then
  log "Configuration de lightdm-gtk-greeter..."
  $SUDO mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
  $SUDO tee /etc/lightdm/lightdm-gtk-greeter.conf.d/50-i3-lime-setup.conf >/dev/null <<EOF
[greeter]
background=${WALL}
theme-name=${GTK_THEME}
icon-theme-name=${ICON_THEME}
font-name=DejaVu Sans 11
xft-antialias=true
xft-hintstyle=hintslight
xft-rgba=rgb
clock-format=%H:%M  •  %a %d %b
indicators=~host;~spacer;~session;~clock;~power
position=50%,center 50%,center
EOF
  ok_gtk=1
else
  ok_gtk=0
fi

if [ "$ok_slick" -eq 0 ] && [ "$ok_gtk" -eq 0 ]; then
  warn "Aucun greeter LightDM détecté. Fichiers de config modèle installables:"
  warn "  config/lightdm/slick-greeter.conf"
  warn "  config/lightdm/lightdm-gtk-greeter.conf"
  exit 0
fi

log "Écran de connexion configuré (thème: ${THEME_LABEL:-$THEME})."
echo "  Déconnecte-toi pour voir l'écran de connexion."
