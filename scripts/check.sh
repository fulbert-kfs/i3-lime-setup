#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

ok() { printf "[ok] %s\n" "$*"; }
fail() { printf "[fail] %s\n" "$*" >&2; exit 1; }

echo "==> Syntaxe bash"
bash -n install.sh
bash -n uninstall.sh
bash -n scripts/apply-theme.sh
bash -n scripts/install-login.sh
bash -n config/i3/altf4.sh
bash -n config/i3/powermenu.sh
bash -n config/i3/toggle-keyboard.sh
bash -n config/i3/touchpad-natural-scroll.sh
ok "scripts bash"

echo "==> Syntaxe python"
python3 -m py_compile config/i3/statusbar.sh
ok "statusbar"

echo "==> Fichiers requis"
required=(
  install.sh uninstall.sh README.md LICENSE Makefile
  config/i3/config config/i3status/config config/rofi/config.rasi config/rofi/theme.rasi
  config/dunst/dunstrc config/picom/picom.conf config/gtk-3.0/settings.ini config/gtk-3.0/gtkrc-2.0
  config/konsole/konsolerc "config/konsole/Profile 1.profile"
  config/lightdm/lightdm-gtk-greeter.conf config/lightdm/slick-greeter.conf
  scripts/apply-theme.sh scripts/install-login.sh
  wallpapers/City_dark.png
)
for f in "${required[@]}"; do
  [ -e "$f" ] || fail "manquant: $f"
done
ok "fichiers requis"

echo "==> Thèmes"
count=0
for d in themes/*/theme.env; do
  [ -f "$d" ] || continue
  count=$((count+1))
  dir="$(dirname "$d")"
  # shellcheck disable=SC1090
  source "$d"
  [ -n "${THEME_NAME:-}" ] || fail "THEME_NAME manquant dans $d"
  [ -n "${ACCENT:-}" ] || fail "ACCENT manquant dans $d"
  [ -n "${BG:-}" ] || fail "BG manquant dans $d"
  scheme="$dir/${KONSOLE_SCHEME:-}.colorscheme"
  [ -f "$scheme" ] || fail "colorscheme manquant: $scheme"
  echo "  - ${THEME_NAME}: ${THEME_LABEL:-}"
done
[ "$count" -ge 7 ] || fail "pas assez de thèmes ($count)"
ok "$count thèmes"

echo "==> Test apply-theme (HOME temporaire)"
TMPHOME=$(mktemp -d)
mkdir -p "$TMPHOME/.config/i3" "$TMPHOME/.config/i3status" "$TMPHOME/.config/dunst" "$TMPHOME/.config/rofi" "$TMPHOME/.config/gtk-3.0" "$TMPHOME/.local/share/konsole"
cp config/i3/config "$TMPHOME/.config/i3/config"
cp config/i3status/config "$TMPHOME/.config/i3status/config"
cp config/dunst/dunstrc "$TMPHOME/.config/dunst/dunstrc"
cp config/rofi/theme.rasi "$TMPHOME/.config/rofi/theme.rasi"
cp config/gtk-3.0/settings.ini "$TMPHOME/.config/gtk-3.0/settings.ini"
cp config/gtk-3.0/gtkrc-2.0 "$TMPHOME/.gtkrc-2.0"
cp "config/konsole/Profile 1.profile" "$TMPHOME/.local/share/konsole/Profile 1.profile"
HOME="$TMPHOME" bash scripts/apply-theme.sh nord >/tmp/i3lime-check.log 2>&1 || { cat /tmp/i3lime-check.log; fail "apply-theme nord a échoué"; }
grep -q 'set $accent  #88C0D0' "$TMPHOME/.config/i3/config" || fail "accent nord non appliqué à i3"
HOME="$TMPHOME" bash scripts/apply-theme.sh apple-dark >/tmp/i3lime-check2.log 2>&1 || { cat /tmp/i3lime-check2.log; fail "apply-theme apple-dark a échoué"; }
grep -q 'set $accent  #0A84FF' "$TMPHOME/.config/i3/config" || fail "accent apple-dark non appliqué à i3"
rm -rf "$TMPHOME" /tmp/i3lime-check.log /tmp/i3lime-check2.log
ok "apply-theme"

echo
echo "Tout est OK."
