#!/usr/bin/env bash
set -euo pipefail

# i3 Lime Setup - installer
# Installs i3wm + a clean themed desktop config (Kali/Debian/Ubuntu X11).

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$HOME/.config/i3-lime-backup"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$TIMESTAMP"
STATE_DIR="$HOME/.config/i3-lime-setup"

DO_PACKAGES=1
DO_BACKUP=1
DO_LOGIN=0
THEME=""

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --theme <name>   Thème à appliquer (lime, nord, catppuccin, graphite, omarchy, apple-dark, apple-light)
  --list-themes    Liste les thèmes disponibles
  --with-login     Configure aussi l'écran de connexion LightDM (sudo)
  --no-packages    N'installe pas les paquets apt (déploie seulement la config)
  --no-backup      Ne sauvegarde pas les configs existantes
  -h, --help       Affiche cette aide

Exemples:
  ./install.sh
  ./install.sh --theme nord
  ./install.sh --no-packages --theme graphite
EOF
}

log()  { printf "\033[1;32m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[err]\033[0m %s\n" "$*" >&2; }
info() { printf "\033[1;36m   \033[0m %s\n" "$*"; }

need_cmd() { command -v "$1" >/dev/null 2>&1; }

list_themes() {
  echo "Thèmes disponibles:"
  for d in "$REPO_DIR"/themes/*/theme.env; do
    [ -f "$d" ] || continue
    # shellcheck disable=SC1090
    source "$d"
    local marker=" "
    [ "${THEME_NAME:-}" = "lime" ] && marker="*"
    printf "  %s %-12s %s (accent %s, fond %s)\n" "$marker" "${THEME_NAME:-?}" "${THEME_LABEL:-}" "${ACCENT:-}" "${BG:-}"
  done
  echo
  echo "  * = thème par défaut"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --no-packages) DO_PACKAGES=0; shift ;;
    --no-backup)   DO_BACKUP=0; shift ;;
    --with-login)  DO_LOGIN=1; shift ;;
    --theme)       THEME="${2:-}"; shift 2 ;;
    --theme=*)     THEME="${1#*=}"; shift ;;
    --list-themes) list_themes; exit 0 ;;
    -h|--help)     usage; exit 0 ;;
    *) err "Option inconnue: $1"; usage; exit 1 ;;
  esac
done

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

backup_path() {
  local src="$1"
  local name="$2"
  if [ -e "$src" ] || [ -L "$src" ]; then
    mkdir -p "$BACKUP_DIR"
    cp -a "$src" "$BACKUP_DIR/$name"
    log "Backup: $src -> $BACKUP_DIR/$name"
  fi
}

choose_theme() {
  if [ -n "$THEME" ]; then
    if [ ! -f "$REPO_DIR/themes/$THEME/theme.env" ]; then
      err "Thème inconnu: $THEME"
      list_themes
      exit 1
    fi
    return 0
  fi

  if [ -t 0 ]; then
    echo
    log "Choisis un thème :"
    local i=1
    local names=()
    for d in "$REPO_DIR"/themes/*/theme.env; do
      [ -f "$d" ] || continue
      # shellcheck disable=SC1090
      source "$d"
      names+=("${THEME_NAME}")
      printf "  %d) %-12s %-18s accent %s  fond %s\n" "$i" "${THEME_NAME}" "${THEME_LABEL}" "${ACCENT}" "${BG}"
      i=$((i+1))
    done
    echo
    printf "Ton choix [1-%d] (défaut: 1 = lime): " "$((i-1))"
    read -r choice
    choice="${choice:-1}"
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#names[@]}" ]; then
      THEME="${names[$((choice-1))]}"
    else
      # maybe they typed the name
      if [ -f "$REPO_DIR/themes/$choice/theme.env" ]; then
        THEME="$choice"
      else
        warn "Choix invalide, utilisation du thème par défaut: lime"
        THEME="lime"
      fi
    fi
  else
    THEME="lime"
  fi

  log "Thème sélectionné: $THEME"
}

install_packages() {
  if ! need_cmd apt; then
    warn "apt non détecté. Installe les paquets manuellement (voir README)."
    return 0
  fi

  log "Mise à jour des index apt..."
  $SUDO apt update

  log "Installation des paquets..."
  $SUDO apt install -y \
    i3 i3-wm i3status i3lock xss-lock \
    rofi dunst picom feh \
    konsole xfce4-terminal thunar thunar-archive-plugin \
    network-manager-applet nm-connection-editor \
    polkitd pkexec \
    pavucontrol pulseaudio-utils alsa-utils \
    lxappearance qt5ct \
    fonts-dejavu fonts-font-awesome fonts-noto-color-emoji \
    papirus-icon-theme arc-theme \
    maim xdotool xinput xclip \
    brightnessctl playerctl \
    dex xsettingsd \
    gvfs-backends udiskie \
    python3 curl unzip \
    libnotify-bin || warn "Certains paquets n'ont pas pu être installés (voir messages ci-dessus)."

  # Optionnels (ne doivent pas faire échouer l'install)
  $SUDO apt install -y xfce4-power-manager xfce4-screenshooter blueman arandr fonts-jetbrains-mono || true
}

deploy_configs() {
  log "Déploiement des configs..."

  mkdir -p "$HOME/.config/i3" "$HOME/.config/i3status" "$HOME/.config/rofi" \
           "$HOME/.config/dunst" "$HOME/.config/picom" "$HOME/.config/gtk-3.0" \
           "$HOME/.local/share/konsole" "$HOME/Pictures/wallpapers" \
           "$HOME/Pictures/Screenshots" "$STATE_DIR/themes" "$STATE_DIR/scripts"

  # i3
  cp -f "$REPO_DIR/config/i3/config" "$HOME/.config/i3/config"
  cp -f "$REPO_DIR/config/i3/altf4.sh" "$HOME/.config/i3/altf4.sh"
  cp -f "$REPO_DIR/config/i3/touchpad-natural-scroll.sh" "$HOME/.config/i3/touchpad-natural-scroll.sh"
  cp -f "$REPO_DIR/config/i3/powermenu.sh" "$HOME/.config/i3/powermenu.sh"
  cp -f "$REPO_DIR/config/i3/statusbar.sh" "$HOME/.config/i3/statusbar.sh"
  cp -f "$REPO_DIR/config/i3/toggle-keyboard.sh" "$HOME/.config/i3/toggle-keyboard.sh"
  chmod +x "$HOME/.config/i3/"*.sh

  # i3status
  cp -f "$REPO_DIR/config/i3status/config" "$HOME/.config/i3status/config"

  # rofi
  cp -f "$REPO_DIR/config/rofi/config.rasi" "$HOME/.config/rofi/config.rasi"
  cp -f "$REPO_DIR/config/rofi/theme.rasi" "$HOME/.config/rofi/theme.rasi"

  # dunst
  cp -f "$REPO_DIR/config/dunst/dunstrc" "$HOME/.config/dunst/dunstrc"

  # picom
  cp -f "$REPO_DIR/config/picom/picom.conf" "$HOME/.config/picom/picom.conf"

  # gtk
  cp -f "$REPO_DIR/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
  cp -f "$REPO_DIR/config/gtk-3.0/gtkrc-2.0" "$HOME/.gtkrc-2.0"

  # konsole
  cp -f "$REPO_DIR/config/konsole/Profile 1.profile" "$HOME/.local/share/konsole/Profile 1.profile"
  cp -f "$REPO_DIR/config/konsole/LimeDark.colorscheme" "$HOME/.local/share/konsole/LimeDark.colorscheme"
  cp -f "$REPO_DIR/config/konsole/konsolerc" "$HOME/.config/konsolerc"

  # wallpaper
  cp -f "$REPO_DIR/wallpapers/City_dark.png" "$HOME/Pictures/wallpapers/City_dark.png"

  # themes + scripts (for switching later)
  cp -r "$REPO_DIR/themes/." "$STATE_DIR/themes/"
  mkdir -p "$STATE_DIR/scripts"
  cp -f "$REPO_DIR/scripts/apply-theme.sh" "$STATE_DIR/scripts/apply-theme.sh"
  cp -f "$REPO_DIR/scripts/install-login.sh" "$STATE_DIR/scripts/install-login.sh"
  cp -f "$REPO_DIR/scripts/check.sh" "$STATE_DIR/scripts/check.sh"
  chmod +x "$STATE_DIR/scripts/"*.sh

  # convenience launcher
  mkdir -p "$HOME/.local/bin"
  cat > "$HOME/.local/bin/i3-lime-theme" << 'WRAP'
#!/usr/bin/env bash
exec "$HOME/.config/i3-lime-setup/scripts/apply-theme.sh" "$@"
WRAP
  chmod +x "$HOME/.local/bin/i3-lime-theme"

  # xprofile
  cat > "$HOME/.xprofile" << 'XPROFILE'
# X profile for i3 session
export XDG_CURRENT_DESKTOP=i3
export QT_QPA_PLATFORMTHEME=qt5ct

# Clavier AZERTY (français)
setxkbmap -layout fr -variant azerty
XPROFILE

  log "Configs déployées."
}

install_xorg_touchpad() {
  if [ ! -d "/etc/X11/xorg.conf.d" ]; then
    log "Création de /etc/X11/xorg.conf.d..."
    $SUDO mkdir -p /etc/X11/xorg.conf.d
  fi
  log "Installation de la conf touchpad (scroll naturel)..."
  $SUDO cp -f "$REPO_DIR/config/xorg/99-touchpad-natural.conf" /etc/X11/xorg.conf.d/99-touchpad-natural.conf
}

apply_selected_theme() {
  log "Application du thème: $THEME"
  bash "$STATE_DIR/scripts/apply-theme.sh" "$THEME" || {
    warn "Échec de l'application du thème via le script. Le thème lime par défaut reste en place."
  }
}

install_login_screen() {
  if [ "$DO_LOGIN" -ne 1 ]; then
    return 0
  fi
  if [ -f "$REPO_DIR/scripts/install-login.sh" ]; then
    log "Configuration de l'écran de connexion (LightDM)..."
    bash "$REPO_DIR/scripts/install-login.sh" "$THEME" || warn "Configuration de l'écran de connexion ignorée (voir messages ci-dessus)."
  else
    warn "scripts/install-login.sh introuvable."
  fi
}

install_nerd_font() {
  # La barre utilise 0xProto Nerd Font Mono. On l'installe si absente.
  if fc-list 2>/dev/null | grep -qi "0xProto Nerd Font Mono"; then
    log "Police 0xProto Nerd Font Mono déjà présente."
    return 0
  fi

  local font_dir="$HOME/.local/share/fonts/0xProtoNerdFont"
  mkdir -p "$font_dir"

  if need_cmd curl && need_cmd unzip; then
    log "Téléchargement de 0xProto Nerd Font..."
    local tmpzip
    tmpzip="$(mktemp /tmp/0xProto.XXXXXX.zip)"
    if curl -fL --retry 3 -o "$tmpzip" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/0xProto.zip"; then
      unzip -o -q "$tmpzip" -d "$font_dir"
      rm -f "$tmpzip"
      log "0xProto Nerd Font installée dans $font_dir"
    else
      warn "Téléchargement de la Nerd Font échoué. Installe-la manuellement (voir README)."
      rm -f "$tmpzip"
    fi
  else
    warn "curl/unzip manquant — impossible d'installer automatiquement 0xProto Nerd Font."
    warn "Installe-la depuis https://www.nerdfonts.com/font-downloads puis relance fc-cache -fv."
  fi
}

post_install() {
  install_nerd_font
  log "Rafraîchissement du cache de polices..."
  fc-cache -f >/dev/null 2>&1 || true

  echo
  log "Installation terminée."
  echo "  - Déconnecte-toi puis choisis la session 'i3' dans ton gestionnaire de connexion."
  echo "  - Ou lance: startx /usr/bin/i3"
  echo "  - Raccourcis: Super+Enter terminal | Super+d lanceur | Super+l verrouiller"
  echo "  - Bascule clavier FR/US: Ctrl+Space"
  echo "  - Changer de thème plus tard: i3-lime-theme <nom>  (ou ~/.config/i3-lime-setup/scripts/apply-theme.sh <nom>)"
  echo "  - Écran de connexion (LightDM): ./scripts/install-login.sh <theme>  (ou relancer avec --with-login)"
  if [ "$DO_BACKUP" -eq 1 ] && [ -d "$BACKUP_DIR" ]; then
    echo "  - Backup de tes anciennes configs: $BACKUP_DIR"
  fi
}

main() {
  echo
  echo "  ╭──────────────────────────────────╮"
  echo "  │        i3 Lime Setup             │"
  echo "  │   i3wm propre, prêt à l'emploi   │"
  echo "  ╰──────────────────────────────────╯"
  echo

  choose_theme

  if [ "$DO_PACKAGES" -eq 1 ]; then
    install_packages
  else
    warn "Installation des paquets ignorée (--no-packages)."
  fi

  if [ "$DO_BACKUP" -eq 1 ]; then
    log "Sauvegarde des configs existantes..."
    backup_path "$HOME/.config/i3" "i3"
    backup_path "$HOME/.config/i3status" "i3status"
    backup_path "$HOME/.config/rofi" "rofi"
    backup_path "$HOME/.config/dunst" "dunst"
    backup_path "$HOME/.config/picom" "picom"
    backup_path "$HOME/.config/gtk-3.0" "gtk-3.0"
    backup_path "$HOME/.gtkrc-2.0" "gtkrc-2.0"
    backup_path "$HOME/.config/konsolerc" "konsolerc"
    backup_path "$HOME/.local/share/konsole/Profile 1.profile" "konsole-Profile-1.profile"
    backup_path "$HOME/.local/share/konsole/LimeDark.colorscheme" "konsole-LimeDark.colorscheme"
    backup_path "$HOME/.xprofile" "xprofile"
  else
    warn "Backup ignoré (--no-backup)."
  fi

  deploy_configs
  apply_selected_theme
  install_xorg_touchpad
  install_login_screen
  post_install
}

main "$@"
