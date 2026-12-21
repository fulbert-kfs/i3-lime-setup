#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/common.sh"

usage() {
  cat <<EOF
Usage: i3-lime new-theme <name> [options]
Create a new theme from templates.

Options:
  --label "Label"         Display label
  --accent "#RRGGBB"      Primary accent (default: #D2F04F)
  --accent2 "#RRGGBB"     Secondary accent (default: #A8C23A)
  --bg "#RRGGBB"          Background (default: #0D151B)
  --bg2 "#RRGGBB"         Surface (default: #141E26)
  --bg3 "#RRGGBB"         Surface alt (default: #1E2C36)
  --fg "#RRGGBB"          Foreground (default: #EAF0EC)
  --fg-dim "#RRGGBB"      Dim text (default: #A0A0A0)
  --urgent "#RRGGBB"      Urgent color (default: #FF5C5C)
  --gtk-theme NAME        GTK theme name (default: Adwaita-dark)
  --icon-theme NAME       Icon theme name (default: Papirus-Dark)
EOF
}

hex_to_rgb() {
  local h="${1#\#}"
  printf "%d,%d,%d" "0x${h:0:2}" "0x${h:2:2}" "0x${h:4:2}"
}

NAME=""; LABEL=""; ACCENT="#D2F04F"; ACCENT2="#A8C23A"; BG="#0D151B"; BG2="#141E26"; BG3="#1E2C36"; FG="#EAF0EC"; FG_DIM="#A0A0A0"; URGENT="#FF5C5C"; GTK_THEME="Adwaita-dark"; ICON_THEME="Papirus-Dark"
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --label) LABEL="$2"; shift 2 ;;
    --accent) ACCENT="$2"; shift 2 ;;
    --accent2) ACCENT2="$2"; shift 2 ;;
    --bg) BG="$2"; shift 2 ;;
    --bg2) BG2="$2"; shift 2 ;;
    --bg3) BG3="$2"; shift 2 ;;
    --fg) FG="$2"; shift 2 ;;
    --fg-dim) FG_DIM="$2"; shift 2 ;;
    --urgent) URGENT="$2"; shift 2 ;;
    --gtk-theme) GTK_THEME="$2"; shift 2 ;;
    --icon-theme) ICON_THEME="$2"; shift 2 ;;
    --*) err "Option inconnue: $1"; usage; exit 1 ;;
    *) if [ -z "$NAME" ]; then NAME="$1"; shift; else err "Argument inattendu: $1"; exit 1; fi ;;
  esac
done

[ -n "$NAME" ] || { err "Nom de thème requis"; usage; exit 1; }
[[ "$NAME" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "Nom invalide: $NAME (utilise a-z0-9-)"
[ -n "$LABEL" ] || LABEL="$NAME"

dir="$ROOT/themes/$NAME"
[ ! -e "$dir" ] || die "Le thème existe déjà: $dir"
mkdir -p "$dir"

scheme_name="$(echo "$NAME" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')Dark"
# render theme.env
sed -e "s/__NAME__/$NAME/g" \
    -e "s/__LABEL__/$LABEL/g" \
    -e "s/__ACCENT__/$ACCENT/g" \
    -e "s/__ACCENT2__/$ACCENT2/g" \
    -e "s/__BG__/$BG/g" \
    -e "s/__BG2__/$BG2/g" \
    -e "s/__BG3__/$BG3/g" \
    -e "s/__FG__/$FG/g" \
    -e "s/__FG_DIM__/$FG_DIM/g" \
    -e "s/__URGENT__/$URGENT/g" \
    -e "s/__KONSOLE_SCHEME__/$scheme_name/g" \
    -e "s/__GTK_THEME__/$GTK_THEME/g" \
    -e "s/__ICON_THEME__/$ICON_THEME/g" \
    "$ROOT/templates/theme.env.tmpl" > "$dir/theme.env"

# render konsole scheme
sed -e "s/__LABEL__/$LABEL/g" \
    -e "s/__BG_RGB__/$(hex_to_rgb "$BG")/g" \
    -e "s/__BG2_RGB__/$(hex_to_rgb "$BG2")/g" \
    -e "s/__BG3_RGB__/$(hex_to_rgb "$BG3")/g" \
    -e "s/__FG_RGB__/$(hex_to_rgb "$FG")/g" \
    -e "s/__FG_DIM_RGB__/$(hex_to_rgb "$FG_DIM")/g" \
    -e "s/__ACCENT_RGB__/$(hex_to_rgb "$ACCENT")/g" \
    -e "s/__ACCENT2_RGB__/$(hex_to_rgb "$ACCENT2")/g" \
    -e "s/__URGENT_RGB__/$(hex_to_rgb "$URGENT")/g" \
    "$ROOT/templates/Konsole.colorscheme.tmpl" > "$dir/${scheme_name}.colorscheme"

log "Thème créé: $dir"
info "Fichiers: theme.env, ${scheme_name}.colorscheme"
info "Teste: ./bin/i3-lime theme $NAME"
