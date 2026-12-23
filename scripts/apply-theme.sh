#!/usr/bin/env bash
set -euo pipefail

# Apply a theme to the deployed config in $HOME.
# Usage: apply-theme.sh <theme-name|--list|--current>

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
THEME="${1:-}"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_FILE="$CONF_DIR/i3-lime-setup/theme.env"
THEMES_DIR="$REPO_DIR/themes"
if [ ! -d "$THEMES_DIR" ] && [ -d "$CONF_DIR/i3-lime-setup/themes" ]; then
  THEMES_DIR="$CONF_DIR/i3-lime-setup/themes"
fi
# when script is installed alone, fall back to state dir as root
if [ ! -d "$THEMES_DIR" ] && [ -d "$CONF_DIR/i3-lime-setup/themes" ]; then
  REPO_DIR="$CONF_DIR/i3-lime-setup"
  THEMES_DIR="$REPO_DIR/themes"
fi

usage() {
  cat <<EOF
Usage: $(basename "$0") <theme-name>

Commandes:
  <theme-name>   Applique le thème (lime, nord, catppuccin, graphite)
  --list         Liste les thèmes disponibles
  --current      Affiche le thème actif
  --help         Affiche cette aide
EOF
  echo
  echo "Thèmes disponibles:"
  for d in "$THEMES_DIR"/*/theme.env; do
    [ -f "$d" ] || continue
    # shellcheck disable=SC1090
    source "$d"
    printf "  - %-12s %s\n" "${THEME_NAME:-?}" "${THEME_LABEL:-}"
  done
}

err() { printf "\033[1;31m[err]\033[0m %s\n" "$*" >&2; }
log() { printf "\033[1;32m==>\033[0m %s\n" "$*"; }

case "${THEME}" in
  ""|-h|--help) usage; exit 0 ;;
  --list)
    for d in "$THEMES_DIR"/*/theme.env; do
      [ -f "$d" ] || continue
      # shellcheck disable=SC1090
      source "$d"
      printf "%-12s %s\n" "${THEME_NAME:-?}" "${THEME_LABEL:-}"
    done
    exit 0
    ;;
  --current)
    if [ -f "$STATE_FILE" ]; then
      # shellcheck disable=SC1090
      source "$STATE_FILE"
      echo "${THEME_NAME:-unknown} (${THEME_LABEL:-})"
    else
      echo "aucun thème enregistré (utilise le défaut lime)"
    fi
    exit 0
    ;;
esac

THEME_FILE="$THEMES_DIR/$THEME/theme.env"
if [ ! -f "$THEME_FILE" ]; then
  err "Thème inconnu: $THEME"
  echo
  usage
  exit 1
fi

# shellcheck disable=SC1090
source "$THEME_FILE"

# --- i3 config colors ---
I3CFG="$CONF_DIR/i3/config"
if [ -f "$I3CFG" ]; then
  python3 - "$I3CFG" "$BG" "$BG2" "$BG3" "$FG" "$FG_DIM" "$ACCENT" "$ACCENT2" "$URGENT" "$BLACK" <<'PY'
import sys, re
path,bg,bg2,bg3,fg,fgdim,accent,accent2,urgent,black = sys.argv[1:11]
t=open(path).read()
repls = {
    r'^set \$bg\s+.*$':      f'set $bg      {bg}',
    r'^set \$bg2\s+.*$':     f'set $bg2     {bg2}',
    r'^set \$bg3\s+.*$':     f'set $bg3     {bg3}',
    r'^set \$fg\s+.*$':      f'set $fg      {fg}',
    r'^set \$fgdim\s+.*$':   f'set $fgdim   {fgdim}',
    r'^set \$accent\s+.*$':  f'set $accent  {accent}',
    r'^set \$accent2\s+.*$': f'set $accent2 {accent2}',
    r'^set \$urgent\s+.*$':  f'set $urgent  {urgent}',
    r'^set \$black\s+.*$':   f'set $black   {black}',
}
for pat,rep in repls.items():
    t=re.sub(pat, rep, t, flags=re.M)
t=re.sub(r'i3lock -c [0-9A-Fa-f]{6}', f'i3lock -c {bg.lstrip("#")}', t)
open(path,'w').write(t)
print('i3 ok')
PY
fi

# --- i3status colors ---
I3S="$CONF_DIR/i3status/config"
if [ -f "$I3S" ]; then
  python3 - "$I3S" "$ACCENT" "$URGENT" <<'PY'
import sys,re
path,accent,urgent=sys.argv[1:4]
t=open(path).read()
t=re.sub(r'color_good\s*=\s*"#[0-9A-Fa-f]+"', f'color_good = "{accent}"', t)
t=re.sub(r'color_bad\s*=\s*"#[0-9A-Fa-f]+"', f'color_bad = "{urgent}"', t)
open(path,'w').write(t)
print('i3status ok')
PY
fi

# --- dunst ---
DUNST="$CONF_DIR/dunst/dunstrc"
if [ -f "$DUNST" ]; then
  python3 - "$DUNST" "$BG" "$BG3" "$FG" "$ACCENT" "$URGENT" <<'PY'
import sys,re
path,bg,bg3,fg,accent,urgent=sys.argv[1:7]
t=open(path).read()
t=re.sub(r'frame_color = "#[0-9A-Fa-f]+"', f'frame_color = "{accent}"', t, count=1)
t=re.sub(r'background = "#[0-9A-Fa-f]+"', f'background = "{bg}"', t)
t=re.sub(r'foreground = "#[0-9A-Fa-f]+"', f'foreground = "{fg}"', t)
t=re.sub(r'(urgency_low\][^\[]*?frame_color = )"#[0-9A-Fa-f]+"', rf'\1"{bg3}"', t, flags=re.S)
t=re.sub(r'(urgency_normal\][^\[]*?frame_color = )"#[0-9A-Fa-f]+"', rf'\1"{accent}"', t, flags=re.S)
t=re.sub(r'(urgency_critical\][^\[]*?frame_color = )"#[0-9A-Fa-f]+"', rf'\1"{urgent}"', t, flags=re.S)
open(path,'w').write(t)
print('dunst ok')
PY
fi

# --- rofi theme ---
ROFI="$CONF_DIR/rofi/theme.rasi"
if [ ! -f "$ROFI" ]; then
  # fallback: try common names on existing systems
  for cand in "$CONF_DIR/rofi/"*.rasi; do
    [ -f "$cand" ] || continue
    base="$(basename "$cand")"
    case "$base" in config.rasi|powermenu.rasi|confirm.rasi) continue ;; esac
    ROFI="$cand"; break
  done
fi
if [ -f "$ROFI" ]; then
  python3 - "$ROFI" "$BG" "$BG2" "$BG3" "$FG_DIM" "$FG" "$ACCENT" "$URGENT" "$BLACK" "$THEME_LABEL" <<'PY'
import sys,re
path,bg,bg2,bg3,fgdim,fg,accent,urgent,black,label=sys.argv[1:11]
t=open(path).read()
repls = {
    r'nord0:\s*#[0-9A-Fa-f]+;': f'nord0:  {bg};',
    r'nord1:\s*#[0-9A-Fa-f]+;': f'nord1:  {bg2};',
    r'nord2:\s*#[0-9A-Fa-f]+;': f'nord2:  {bg3};',
    r'nord3:\s*#[0-9A-Fa-f]+;': f'nord3:  #4A4A4A;',
    r'nord4:\s*#[0-9A-Fa-f]+;': f'nord4:  {fg};',
    r'nord5:\s*#[0-9A-Fa-f]+;': f'nord5:  {fg};',
    r'nord6:\s*#[0-9A-Fa-f]+;': f'nord6:  {fg};',
    r'nord7:\s*#[0-9A-Fa-f]+;': f'nord7:  {accent};',
    r'nord8:\s*#[0-9A-Fa-f]+;': f'nord8:  {accent};',
    r'nord9:\s*#[0-9A-Fa-f]+;': f'nord9:  {accent};',
    r'nord10:\s*#[0-9A-Fa-f]+;': f'nord10: {accent};',
    r'nord11:\s*#[0-9A-Fa-f]+;': f'nord11: {urgent};',
}
for pat,rep in repls.items():
    t=re.sub(pat,rep,t)
t=re.sub(r'/\*.*?\*/', f'/* {label} theme */', t, count=1, flags=re.S)
t=re.sub(r'(element selected normal,[\s\S]*?text-color:\s*)#[0-9A-Fa-f]+;', rf'\1{black};', t, count=1)
t=re.sub(r'(button selected \{[\s\S]*?text-color:\s*)#[0-9A-Fa-f]+;', rf'\1{black};', t, count=1)
open(path,'w').write(t)
print('rofi ok')
PY
fi

# --- rofi powermenu theme ---
ROFI_PM="$CONF_DIR/rofi/powermenu.rasi"
for src in "$REPO_DIR/config/rofi/powermenu.rasi" "$CONF_DIR/i3-lime-setup/config/rofi/powermenu.rasi"; do
  [ -f "$ROFI_PM" ] && break
  [ -f "$src" ] && mkdir -p "$CONF_DIR/rofi" && cp -f "$src" "$ROFI_PM"
done
for src in "$REPO_DIR/config/rofi/confirm.rasi" "$CONF_DIR/i3-lime-setup/config/rofi/confirm.rasi"; do
  [ -f "$CONF_DIR/rofi/confirm.rasi" ] && break
  [ -f "$src" ] && mkdir -p "$CONF_DIR/rofi" && cp -f "$src" "$CONF_DIR/rofi/confirm.rasi"
done
if [ -f "$ROFI_PM" ]; then
  python3 - "$ROFI_PM" "$BG" "$BG2" "$ACCENT" "$FG" "$FG_DIM" "$BLACK" "$ACCENT" "$URGENT" <<'PY2'
import sys,re
path,bg,bg2,sel,fg,fgalt,fgsel,border,urgent=sys.argv[1:10]
t=open(path).read()
repls={
 r'bg:\s*#[0-9A-Fa-f]+;':f'bg: {bg};',
 r'bg-alt:\s*#[0-9A-Fa-f]+;':f'bg-alt: {bg2};',
 r'bg-selected:\s*#[0-9A-Fa-f]+;':f'bg-selected: {sel};',
 r'\bfg:\s*#[0-9A-Fa-f]+;':f'fg: {fg};',
 r'fg-alt:\s*#[0-9A-Fa-f]+;':f'fg-alt: {fgalt};',
 r'fg-selected:\s*#[0-9A-Fa-f]+;':f'fg-selected: {fgsel};',
 r'border-color:\s*#[0-9A-Fa-f]+;':f'border-color: {border};',
 r'urgent:\s*#[0-9A-Fa-f]+;':f'urgent: {urgent};',
}
for p,r in repls.items(): t=re.sub(p,r,t)
open(path,'w').write(t)
print('rofi powermenu ok')
PY2
fi

# --- konsole ---
KONSOLE_DIR="$HOME/.local/share/konsole"
PROFILE=""
if [ -f "$CONF_DIR/konsolerc" ]; then
  defp=$(grep -E '^DefaultProfile=' "$CONF_DIR/konsolerc" 2>/dev/null | head -1 | cut -d= -f2- || true)
  if [ -n "$defp" ] && [ -f "$KONSOLE_DIR/$defp" ]; then PROFILE="$KONSOLE_DIR/$defp"; fi
fi
if [ -z "$PROFILE" ]; then PROFILE="$KONSOLE_DIR/Profile 1.profile"; fi
if [ ! -f "$PROFILE" ]; then
  for cand in "$KONSOLE_DIR"/*.profile; do [ -f "$cand" ] && PROFILE="$cand" && break; done
fi
SCHEME_SRC="$THEMES_DIR/$THEME/${KONSOLE_SCHEME}.colorscheme"
if [ -f "$SCHEME_SRC" ]; then
  mkdir -p "$KONSOLE_DIR"
  cp -f "$SCHEME_SRC" "$KONSOLE_DIR/${KONSOLE_SCHEME}.colorscheme"
  log "Konsole colorscheme: ${KONSOLE_SCHEME}"
fi
if [ -n "${PROFILE:-}" ] && [ -f "$PROFILE" ]; then
  python3 - "$PROFILE" "$KONSOLE_SCHEME" <<'PY'
import sys,re
path,scheme=sys.argv[1:3]
t=open(path).read()
if re.search(r'^ColorScheme=.*$', t, re.M):
    t=re.sub(r'^ColorScheme=.*$', f'ColorScheme={scheme}', t, flags=re.M)
else:
    t=t.rstrip()+"\n[Appearance]\nColorScheme="+scheme+"\n"
open(path,'w').write(t)
print('konsole profile ok')
PY
fi

# --- gtk ---
GTK3="$CONF_DIR/gtk-3.0/settings.ini"
if [ -f "$GTK3" ]; then
  python3 - "$GTK3" "$GTK_THEME" "$ICON_THEME" <<'PY'
import sys,re
path,gtk,icon=sys.argv[1:4]
t=open(path).read()
t=re.sub(r'^gtk-theme-name=.*$', f'gtk-theme-name={gtk}', t, flags=re.M)
t=re.sub(r'^gtk-icon-theme-name=.*$', f'gtk-icon-theme-name={icon}', t, flags=re.M)
open(path,'w').write(t)
print('gtk ok')
PY
fi
GTK2="$HOME/.gtkrc-2.0"
if [ -f "$GTK2" ]; then
  python3 - "$GTK2" "$GTK_THEME" "$ICON_THEME" <<'PY'
import sys,re
path,gtk,icon=sys.argv[1:4]
t=open(path).read()
t=re.sub(r'^gtk-theme-name=.*$', f'gtk-theme-name="{gtk}"', t, flags=re.M)
t=re.sub(r'^gtk-icon-theme-name=.*$', f'gtk-icon-theme-name="{icon}"', t, flags=re.M)
open(path,'w').write(t)
print('gtk2 ok')
PY
fi

# --- persist selection ---
mkdir -p "$(dirname "$STATE_FILE")"
cp -f "$THEME_FILE" "$STATE_FILE"
log "Thème appliqué: $THEME_LABEL ($THEME_NAME)"
echo
echo "Recharge i3 pour voir les changements:"
echo "  i3-msg reload"
echo "Pour Konsole, ferme/rouvre le terminal."
