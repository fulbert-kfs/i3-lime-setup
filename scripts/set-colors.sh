#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck disable=SC1091
if [ -f "$ROOT/lib/common.sh" ]; then
  source "$ROOT/lib/common.sh"
elif [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/i3-lime-setup/lib/common.sh" ]; then
  ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/i3-lime-setup"
  # shellcheck disable=SC1091
  source "$ROOT/lib/common.sh"
else
  echo "[err] lib/common.sh introuvable" >&2; exit 1
fi

usage() {
  cat <<EOF
Usage:
  i3-lime color --show
  i3-lime color --reset
  i3-lime color [options]

Options:
  --accent  "#RRGGBB"   Couleur accent (bordures, focus, boutons)
  --accent2 "#RRGGBB"   Accent secondaire
  --bg      "#RRGGBB"   Fond principal
  --bg2     "#RRGGBB"   Fond secondaire
  --bg3     "#RRGGBB"   Fond tertiaire / séparateurs
  --fg      "#RRGGBB"   Texte principal
  --fg-dim  "#RRGGBB"   Texte secondaire
  --urgent  "#RRGGBB"   Couleur urgente
  --black   "#RRGGBB"   Texte sur accent (contraste)
  --name    "Nom"       Nom du thème custom (défaut: custom)
  --reset               Revenir aux couleurs de base (lime)
  --show                Afficher les couleurs actuelles
  -h, --help            Aide

Exemples:
  i3-lime color --accent "#7aa2f7"
  i3-lime color --bg "#1a1b26" --fg "#c0caf5" --accent "#7aa2f7"
  i3-lime color --reset
EOF
}

CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_DIR="$CONF_DIR/i3-lime-setup"
THEMES_DIR="$ROOT/themes"
[ -d "$STATE_DIR/themes" ] && THEMES_DIR="$STATE_DIR/themes"
[ -d "$THEMES_DIR" ] || mkdir -p "$THEMES_DIR"
BASE_THEME="$THEMES_DIR/lime/theme.env"
[ -f "$BASE_THEME" ] || BASE_THEME="$ROOT/themes/lime/theme.env"

is_hex() { [[ "$1" =~ ^#?[0-9A-Fa-f]{6}$ ]]; }
norm_hex() { local v="${1#\#}"; echo "#${v^^}"; }

current_file="$CONF_DIR/i3-lime-setup/theme.env"
show_current() {
  if [ -f "$current_file" ]; then
    echo "Couleurs actuelles ($current_file):"
    grep -E '^(THEME_NAME|THEME_LABEL|ACCENT|ACCENT2|BG|BG2|BG3|FG|FG_DIM|URGENT|BLACK)=' "$current_file" || true
  else
    echo "Aucun état de thème trouvé. Base par défaut (lime):"
    grep -E '^(THEME_NAME|THEME_LABEL|ACCENT|ACCENT2|BG|BG2|BG3|FG|FG_DIM|URGENT|BLACK)=' "$BASE_THEME"
  fi
}

RESET=0
SHOW=0
NAME="custom"
LABEL="Custom"
declare -A OV=()
while [ $# -gt 0 ]; do
  case "$1" in
    --reset|--default) RESET=1; shift ;;
    --show) SHOW=1; shift ;;
    --name) NAME="$2"; shift 2 ;;
    --label) LABEL="$2"; shift 2 ;;
    --accent) OV[ACCENT]="$2"; shift 2 ;;
    --accent2) OV[ACCENT2]="$2"; shift 2 ;;
    --bg) OV[BG]="$2"; shift 2 ;;
    --bg2) OV[BG2]="$2"; shift 2 ;;
    --bg3) OV[BG3]="$2"; shift 2 ;;
    --fg) OV[FG]="$2"; shift 2 ;;
    --fg-dim) OV[FG_DIM]="$2"; shift 2 ;;
    --urgent) OV[URGENT]="$2"; shift 2 ;;
    --black) OV[BLACK]="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) err "Option inconnue: $1"; usage; exit 1 ;;
  esac
done

if [ "$SHOW" -eq 1 ]; then show_current; exit 0; fi
if [ "$RESET" -eq 1 ]; then
  log "Retour aux couleurs de base (lime)..."
  exec bash "$ROOT/scripts/apply-theme.sh" lime
fi

if [ ${#OV[@]} -eq 0 ]; then
  usage
  exit 1
fi

# load base (current if exists, else lime)
SRC="$BASE_THEME"
if [ -f "$current_file" ]; then SRC="$current_file"; fi
# shellcheck disable=SC1090
source "$SRC"

# apply overrides
for k in "${!OV[@]}"; do
  v="${OV[$k]}"
  is_hex "$v" || die "Couleur invalide pour $k: $v (attendu #RRGGBB)"
  printf -v "$k" '%s' "$(norm_hex "$v")"
done

# derive missing contrast defaults when accent/bg change? keep as-is.
THEME_NAME="$NAME"
THEME_LABEL="$LABEL"
KONSOLE_SCHEME="CustomDark"
GTK_THEME="${GTK_THEME:-Adwaita-dark}"
ICON_THEME="${ICON_THEME:-Papirus-Dark}"

out_dir="$THEMES_DIR/$NAME"
mkdir -p "$out_dir"
cat > "$out_dir/theme.env" <<EOF
THEME_NAME="$THEME_NAME"
THEME_LABEL="$THEME_LABEL"
BG="$BG"
BG2="$BG2"
BG3="$BG3"
FG="$FG"
FG_DIM="$FG_DIM"
ACCENT="$ACCENT"
ACCENT2="$ACCENT2"
URGENT="$URGENT"
BLACK="$BLACK"
GTK_THEME="$GTK_THEME"
ICON_THEME="$ICON_THEME"
KONSOLE_SCHEME="$KONSOLE_SCHEME"
EOF

# generate simple konsole colorscheme for the custom theme
hex_to_rgb() { local h="${1#\#}"; printf "%d,%d,%d" "0x${h:0:2}" "0x${h:2:2}" "0x${h:4:2}"; }
cat > "$out_dir/${KONSOLE_SCHEME}.colorscheme" <<EOF
[Background]
Color=$(hex_to_rgb "$BG")
[BackgroundFaint]
Color=$(hex_to_rgb "$BG")
[BackgroundIntense]
Color=$(hex_to_rgb "$BG2")
[Color0]
Color=$(hex_to_rgb "$BG2")
[Color0Faint]
Color=$(hex_to_rgb "$BG2")
[Color0Intense]
Color=$(hex_to_rgb "$BG3")
[Color1]
Color=$(hex_to_rgb "$URGENT")
[Color1Faint]
Color=$(hex_to_rgb "$URGENT")
[Color1Intense]
Color=$(hex_to_rgb "$URGENT")
[Color2]
Color=$(hex_to_rgb "$ACCENT")
[Color2Faint]
Color=$(hex_to_rgb "$ACCENT2")
[Color2Intense]
Color=$(hex_to_rgb "$ACCENT")
[Color3]
Color=$(hex_to_rgb "$ACCENT2")
[Color3Faint]
Color=$(hex_to_rgb "$ACCENT2")
[Color3Intense]
Color=$(hex_to_rgb "$ACCENT")
[Color4]
Color=$(hex_to_rgb "$FG_DIM")
[Color4Faint]
Color=$(hex_to_rgb "$FG_DIM")
[Color4Intense]
Color=$(hex_to_rgb "$FG")
[Color5]
Color=$(hex_to_rgb "$ACCENT2")
[Color5Faint]
Color=$(hex_to_rgb "$ACCENT2")
[Color5Intense]
Color=$(hex_to_rgb "$ACCENT")
[Color6]
Color=$(hex_to_rgb "$ACCENT")
[Color6Faint]
Color=$(hex_to_rgb "$ACCENT2")
[Color6Intense]
Color=$(hex_to_rgb "$ACCENT")
[Color7]
Color=$(hex_to_rgb "$FG")
[Color7Faint]
Color=$(hex_to_rgb "$FG_DIM")
[Color7Intense]
Color=$(hex_to_rgb "$FG")
[Foreground]
Color=$(hex_to_rgb "$FG")
[ForegroundFaint]
Color=$(hex_to_rgb "$FG_DIM")
[ForegroundIntense]
Color=$(hex_to_rgb "$FG")
[General]
Blur=false
Description=$THEME_LABEL
Opacity=1
Wallpaper=
EOF

log "Thème custom écrit: $out_dir/theme.env"
exec bash "$ROOT/scripts/apply-theme.sh" "$NAME"
