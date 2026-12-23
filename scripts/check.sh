#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

ok() { printf "[ok] %s\n" "$*"; }
fail() { printf "[fail] %s\n" "$*" >&2; exit 1; }

echo "==> Syntaxe bash"
bash -n install.sh
bash -n uninstall.sh
bash -n bin/i3-lime
for f in scripts/*.sh lib/*.sh; do
  bash -n "$f"
done
for f in config/i3/altf4.sh config/i3/lock.sh config/i3/powermenu.sh config/i3/theme-menu.sh config/i3/toggle-keyboard.sh config/i3/touchpad-natural-scroll.sh config/i3/clipboard-menu.sh config/i3/clipboard-daemon.sh; do
  bash -n "$f"
done
bash -n bin/i3-lime
ok "scripts bash"

echo "==> Syntaxe python"
python3 -m py_compile config/i3/statusbar.sh
ok "statusbar"

echo "==> Fichiers requis"
required=(
  install.sh uninstall.sh README.md LICENSE Makefile VERSION CHANGELOG.md
  bin/i3-lime lib/common.sh
  config/i3/config config/i3status/config config/rofi/config.rasi config/rofi/theme.rasi config/rofi/powermenu.rasi config/rofi/confirm.rasi
  config/dunst/dunstrc config/picom/picom.conf config/gtk-3.0/settings.ini config/gtk-3.0/gtkrc-2.0
  config/konsole/konsolerc "config/konsole/Profile 1.profile"
  config/lightdm/lightdm-gtk-greeter.conf config/lightdm/slick-greeter.conf
  config/i3/lock.sh config/i3/theme-menu.sh config/i3/powermenu.sh config/i3/statusbar.sh config/i3/clipboard-menu.sh config/i3/clipboard-daemon.sh
  scripts/apply-theme.sh scripts/install-login.sh scripts/doctor.sh scripts/update.sh scripts/theme-menu.sh scripts/check.sh scripts/bootstrap.sh scripts/rollback.sh scripts/new-theme.sh scripts/set-colors.sh scripts/theme-preview.sh
  templates/theme.env.tmpl templates/Konsole.colorscheme.tmpl
  wallpapers/City_dark.png
  .github/workflows/ci.yml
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

echo "==> Smoke test CLI / dry-run"
./bin/i3-lime version >/dev/null
./bin/i3-lime list-themes >/dev/null
TMPHOME=$(mktemp -d)
HOME="$TMPHOME" bash ./install.sh --dry-run --no-packages --theme nord --profile minimal >/tmp/i3lime-dry.log 2>&1 || { cat /tmp/i3lime-dry.log; fail "dry-run install a échoué"; }
rm -rf "$TMPHOME" /tmp/i3lime-dry.log
ok "cli/dry-run"

echo
echo "Tout est OK."
