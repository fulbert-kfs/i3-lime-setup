#!/usr/bin/env bash
set -euo pipefail

# Install themed LightDM greeter (slick-greeter or lightdm-gtk-greeter).
# Usage: ./scripts/install-login.sh [theme]

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$REPO_DIR/lib/common.sh"

THEME="${1:-lime}"
SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

THEME_FILE="$(theme_file_for "$THEME" 2>/dev/null || true)"
[ -n "${THEME_FILE:-}" ] || THEME_FILE="$REPO_DIR/themes/$THEME/theme.env"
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
run_root mkdir -p "$BG_PATH"
run_root cp -f "$REPO_DIR/wallpapers/City_dark.png" "$WALL"

# Pick GTK theme/icon based on theme
GTK_THEME="${GTK_THEME:-Adwaita-dark}"
ICON_THEME="${ICON_THEME:-Papirus-Dark}"

# slick-greeter (Linux Mint / some Debian)
if [ -d /etc/lightdm ] && { [ -f /etc/lightdm/slick-greeter.conf ] || need_cmd slick-greeter; }; then
  log "Configuration de slick-greeter..."
  run_root mkdir -p /etc/lightdm
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m write /etc/lightdm/slick-greeter.conf\n"
  else
    cat <<CONF | ${SUDO:-} tee /etc/lightdm/slick-greeter.conf >/dev/null
[Greeter]
background=$WALL
draw-user-backgrounds=false
theme-name=$GTK_THEME
icon-theme-name=$ICON_THEME
font-name=DejaVu Sans 11
show-hostname=true
show-power=true
show-a11y=false
show-keyboard=false
draw-grid=false
CONF
  fi
fi

# lightdm-gtk-greeter
if [ -d /etc/lightdm ]; then
  log "Configuration de lightdm-gtk-greeter..."
  run_root mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m write /etc/lightdm/lightdm-gtk-greeter.conf.d/50-i3-lime.conf\n"
  else
    cat <<CONF | ${SUDO:-} tee /etc/lightdm/lightdm-gtk-greeter.conf.d/50-i3-lime.conf >/dev/null
[greeter]
background=$WALL
theme-name=$GTK_THEME
icon-theme-name=$ICON_THEME
font-name=DejaVu Sans 11
xft-antialias=true
xft-dpi=96
xft-hintstyle=slight
xft-rgba=rgb
indicators=~host;~spacer;~session;~layout;~a11y;~clock;~power
clock-format=%H:%M  %a %d %b
position=20%,center 50%,center
CONF
  fi
fi

# Ensure lightdm uses a greeter if lightdm is installed
if [ -d /etc/lightdm ] && [ ! -f /etc/lightdm/lightdm.conf ] && [ "${I3LIME_DRY_RUN:-0}" != "1" ]; then
  cat <<CONF | ${SUDO:-} tee /etc/lightdm/lightdm.conf >/dev/null
[Seat:*]
greeter-session=lightdm-gtk-greeter
greeter-hide-users=false
CONF
fi

log "Écran de connexion configuré pour le thème '$THEME'."
log "Note: redémarrer lightdm prendra effet (sudo systemctl restart lightdm) — attention, cela ferme la session."
