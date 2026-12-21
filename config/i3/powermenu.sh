#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="$HOME/.config/i3-lime-setup/theme.env"
BG="#0D151B"
if [ -f "$STATE_FILE" ]; then
  # shellcheck disable=SC1090
  . "$STATE_FILE"
  BG="${BG:-#0D151B}"
fi
LOCK_COLOR="${BG#\#}"
lock_cmd="i3lock -c ${LOCK_COLOR}"

options="  Verrouiller
  Mettre en veille (suspend)
  Hibernation
  Déconnexion (logout i3)
  Redémarrer
  Éteindre
  Éteindre l'écran"

chosen=$(printf "%s\n" "$options" | rofi -dmenu -i -p "Power" -theme-str 'window {width: 420px;} listview {lines: 7;}') || exit 0

case "$chosen" in
  *"Verrouiller"*) $lock_cmd ;;
  *"Mettre en veille"*) systemctl suspend ;;
  *"Hibernation"*) systemctl hibernate ;;
  *"Déconnexion"*) i3-msg exit ;;
  *"Redémarrer"*) systemctl reboot ;;
  *"Éteindre l'écran"*) xset dpms force off ;;
  *"Éteindre"*) systemctl poweroff ;;
esac
