#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/common.sh"

STATE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/i3-lime-setup"
THEMES_DIR="$ROOT/themes"
[ -d "$STATE_DIR/themes" ] && THEMES_DIR="$STATE_DIR/themes"

current="$(current_theme_name)"
choices=()
for d in "$THEMES_DIR"/*/theme.env; do
  [ -f "$d" ] || continue
  # shellcheck disable=SC1090
  source "$d"
  name="${THEME_NAME:-$(basename "$(dirname "$d")")}" 
  label="${THEME_LABEL:-$name}"
  marker="  "
  [ "$name" = "$current" ] && marker="● "
  choices+=("${marker}${name} — ${label}")
done

[ ${#choices[@]} -gt 0 ] || { notify-send "i3-lime" "Aucun thème trouvé" 2>/dev/null || true; exit 1; }

selected=$(printf "%s\n" "${choices[@]}" | rofi -dmenu -i -p "Theme" -theme-str 'window {width: 520px;} listview {lines: 8;}') || exit 0
# extract name
name=$(echo "$selected" | sed 's/^[● ]*//; s/ — .*//')

APPLY="$STATE_DIR/scripts/apply-theme.sh"
if [ ! -x "$APPLY" ]; then
  APPLY="$ROOT/scripts/apply-theme.sh"
fi
bash "$APPLY" "$name"
i3-msg reload >/dev/null 2>&1 || true
notify-send "i3 Lime Setup" "Thème appliqué: $name" 2>/dev/null || true
