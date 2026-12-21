#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/common.sh"

ok() { printf "[ok]   %s\n" "$*"; }
bad() { printf "[miss] %s\n" "$*"; FAIL=1; }
warnx() { printf "[warn] %s\n" "$*"; }

FAIL=0
detect_os

echo "i3-lime doctor (v${I3LIME_VERSION})"
echo "OS: ${OS_ID} (${OS_FAMILY})"
echo

echo "==> Binaries"
for c in i3 i3status rofi feh picom dunst konsole xinput xset python3; do
  if need_cmd "$c"; then ok "$c"; else bad "$c"; fi
done
for c in i3lock i3lock-color nm-applet lightdm; do
  if need_cmd "$c"; then ok "$c (optional)"; else warnx "$c absent (optionnel)"; fi
done

echo
echo "==> Files"
for f in "$HOME/.config/i3/config" "$HOME/.config/i3status/config" "$HOME/.config/rofi/theme.rasi" "$HOME/.config/dunst/dunstrc"; do
  if [ -f "$f" ]; then ok "$f"; else bad "$f"; fi
done

echo
echo "==> Theme state"
if [ -f "$I3LIME_THEME_FILE" ]; then
  # shellcheck disable=SC1090
  . "$I3LIME_THEME_FILE"
  ok "current theme: ${THEME_NAME:-unknown} (${THEME_LABEL:-})"
else
  warnx "no theme state ($I3LIME_THEME_FILE) — default lime"
fi

echo
echo "==> Font"
if fc-list 2>/dev/null | grep -qi "0xProto Nerd Font Mono"; then
  ok "0xProto Nerd Font Mono"
else
  warnx "0xProto Nerd Font Mono not found (bar icons may look off)"
fi

echo
echo "==> Touchpad"
if need_cmd xinput; then
  if xinput list-props "SynPS/2 Synaptics TouchPad" 2>/dev/null | grep -q "Natural Scrolling Enabled (.*):[[:space:]]*1"; then
    ok "natural scrolling enabled on SynPS/2 Synaptics TouchPad"
  else
    warnx "natural scrolling not detected (run install.sh or set xinput/libinput conf)"
  fi
else
  warnx "xinput not installed"
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "Doctor: OK"
  exit 0
else
  echo "Doctor: issues found"
  exit 1
fi
