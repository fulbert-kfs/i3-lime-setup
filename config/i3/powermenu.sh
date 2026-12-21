#!/usr/bin/env bash
set -euo pipefail

lock_cmd="$HOME/.config/i3/lock.sh"
[ -x "$lock_cmd" ] || lock_cmd="i3lock -c 0D151B"

options="  Verrouiller
  Mettre en veille (suspend)
  Hibernation
  Déconnexion (logout i3)
  Redémarrer
  Éteindre
  Éteindre l'écran"

theme_args=()
[ -f "$HOME/.config/rofi/powermenu.rasi" ] && theme_args=(-theme "$HOME/.config/rofi/powermenu.rasi")

chosen=$(printf "%s\n" "$options" | rofi -dmenu -i -p "Power" "${theme_args[@]}" -theme-str 'window {width: 420px;} listview {lines: 7;}') || exit 0

case "$chosen" in
  *"Verrouiller"*) bash -lc "$lock_cmd" ;;
  *"Mettre en veille"*) systemctl suspend ;;
  *"Hibernation"*) systemctl hibernate ;;
  *"Déconnexion"*) i3-msg exit ;;
  *"Redémarrer"*) systemctl reboot ;;
  *"Éteindre l'écran"*) xset dpms force off ;;
  *"Éteindre"*) systemctl poweroff ;;
esac
