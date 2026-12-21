#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="$HOME/.config/i3-lime-setup/theme.env"
BG="#0D151B"
ACCENT="#D2F04F"
FG="#EAF0EC"
URGENT="#FF5C5C"

if [ -f "$STATE_FILE" ]; then
  # shellcheck disable=SC1090
  . "$STATE_FILE"
fi

# hex without #
bg="${BG#\#}"
accent="${ACCENT#\#}"
fg="${FG#\#}"
urgent="${URGENT#\#}"

# Prefer i3lock-color if available (supports colors)
if command -v i3lock-color >/dev/null 2>&1; then
  exec i3lock-color \
    --color="${bg}" \
    --inside-color="${bg}cc" \
    --ring-color="${accent}ff" \
    --line-uses-inside \
    --keyhl-color="${accent}ff" \
    --bshl-color="${urgent}ff" \
    --separator-color="${bg}00" \
    --insidever-color="${bg}cc" \
    --ringver-color="${accent}ff" \
    --insidewrong-color="${bg}cc" \
    --ringwrong-color="${urgent}ff" \
    --verif-color="${fg}ff" \
    --wrong-color="${urgent}ff" \
    --time-color="${fg}ff" \
    --date-color="${fg}cc" \
    --layout-color="${fg}cc" \
    --clock --indicator \
    --time-str="%H:%M" \
    --date-str="%A %d %B" \
    --wrong-text="Incorrect" \
    --noinput-text="..." \
    --radius=120 --ring-width=8
fi

# Fallback: plain i3lock
if command -v i3lock >/dev/null 2>&1; then
  exec i3lock -c "$bg"
fi

# Last resort
exec xdg-screensaver lock
