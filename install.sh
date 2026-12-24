#!/usr/bin/env bash
set -euo pipefail

# i3 Lime Setup - installer
# Installs i3wm + a clean themed desktop config (Linux X11).

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$REPO_DIR/lib/common.sh"

BACKUP_ROOT="$I3LIME_BACKUP_ROOT"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$TIMESTAMP"
STATE_DIR="$I3LIME_STATE_DIR"

DO_PACKAGES=1
DO_BACKUP=1
DO_LOGIN=0
DRY_RUN=0
THEME=""
PROFILE="laptop"

usage() {
  cat <<EOF
Usage: ./install.sh [options]

Options:
  --theme <name>      Thème à appliquer (lime, nord, catppuccin, graphite, omarchy, apple-dark, apple-light)
  --profile <name>    Profil de paquets: minimal, laptop, dev, pentest (défaut: laptop)
  --list-themes       Liste les thèmes disponibles
  --with-login        Configure aussi l'écran de connexion LightDM (sudo)
  --no-packages       N'installe pas les paquets (déploie seulement la config)
  --no-backup         Ne sauvegarde pas les configs existantes
  --dry-run           Affiche les actions sans rien modifier
  -h, --help          Affiche cette aide

Exemples:
  ./install.sh
  ./install.sh --theme nord --profile laptop
  ./install.sh --theme apple-dark --with-login
  ./install.sh --dry-run --no-packages --theme omarchy
EOF
}

# logging/helpers from lib/common.sh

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
    --dry-run)     DRY_RUN=1; I3LIME_DRY_RUN=1; export I3LIME_DRY_RUN; shift ;;
    --theme)       THEME="${2:-}"; shift 2 ;;
    --theme=*)     THEME="${1#*=}"; shift ;;
    --profile)     PROFILE="${2:-}"; shift 2 ;;
    --profile=*)   PROFILE="${1#*=}"; shift ;;
    --list-themes) list_themes; exit 0 ;;
    -h|--help)     usage; exit 0 ;;
    *) err "Option inconnue: $1"; usage; exit 1 ;;
  esac
done

have_sudo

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
  detect_os
  local profile_file="$REPO_DIR/profiles/$PROFILE.env"
  local extra=""
  if [ -f "$profile_file" ]; then
    # shellcheck disable=SC1090
    source "$profile_file"
    extra="${PROFILE_PACKAGES_EXTRA:-}"
    log "Profil: ${PROFILE_LABEL:-$PROFILE}"
  else
    warn "Profil inconnu '$PROFILE' (utilisation des paquets de base)."
  fi

  case "$OS_FAMILY" in
    debian)
      log "Mise à jour des index apt..."
      run_root apt update

      log "Installation des paquets..."
      # shellcheck disable=SC2086
      run_root apt install -y         i3 i3-wm i3status i3lock xss-lock         rofi dunst picom feh         konsole xfce4-terminal thunar thunar-archive-plugin         network-manager-applet nm-connection-editor         polkitd pkexec         pavucontrol pulseaudio-utils alsa-utils         lxappearance qt5ct         fonts-dejavu fonts-font-awesome fonts-noto-color-emoji         papirus-icon-theme arc-theme         maim xdotool xinput xclip         brightnessctl playerctl         dex xsettingsd         gvfs-backends udiskie          python3 curl unzip         libnotify-bin $extra || warn "Certains paquets n'ont pas pu être installés (voir messages ci-dessus)."

      # Optionnels (ne doivent pas faire échouer l'install)
      run_root apt install -y xfce4-power-manager xfce4-screenshooter blueman arandr fonts-jetbrains-mono || true
      ;;
    arch)
      log "Installation des paquets (pacman)..."
      # shellcheck disable=SC2086
      run_root pacman -Sy --needed --noconfirm         i3-wm i3status i3lock xss-lock         rofi dunst picom feh         konsole xfce4-terminal thunar thunar-archive-plugin         network-manager-applet nm-connection-editor         polkit         pavucontrol pulseaudio-utils alsa-utils         lxappearance qt5ct         ttf-dejavu ttf-font-awesome noto-fonts-emoji         papirus-icon-theme arc-gtk-theme         maim xdotool xorg-xinput xclip         brightnessctl playerctl         dex xsettingsd         gvfs udiskie          python curl unzip libnotify $extra || warn "Certains paquets n'ont pas pu être installés."
      ;;
    fedora)
      log "Installation des paquets (dnf)..."
      # shellcheck disable=SC2086
      run_root dnf install -y         i3 i3status i3lock xss-lock         rofi dunst picom feh         konsole xfce4-terminal thunar thunar-archive-plugin         network-manager-applet nm-connection-editor         polkit         pavucontrol pulseaudio-utils alsa-utils         lxappearance qt5ct         dejavu-sans-mono-fonts fontawesome-fonts google-noto-emoji-fonts         papirus-icon-theme arc-theme         maim xdotool xinput xclip         brightnessctl playerctl         dex xsettingsd         gvfs udiskie          python3 curl unzip libnotify $extra || warn "Certains paquets n'ont pas pu être installés."
      ;;
    suse)
      log "Installation des paquets (zypper)..."
      # shellcheck disable=SC2086
      run_root zypper --non-interactive install         i3 i3status i3lock xss-lock         rofi dunst picom feh         konsole xfce4-terminal thunar thunar-plugin-archive         NetworkManager-applet nm-connection-editor         polkit         pavucontrol pulseaudio-utils alsa-utils         lxappearance qt5ct         dejavu-fonts fontawesome-fonts noto-coloremoji-fonts         papirus-icon-theme arc-gtk-theme         maim xdotool xinput xclip         brightnessctl playerctl         dex xsettingsd         gvfs udiskie          python3 curl unzip libnotify-tools $extra || warn "Certains paquets n'ont pas pu être installés."
      ;;
    *)
      warn "Famille OS non supportée automatiquement ($OS_ID). Installe les paquets manuellement (voir README)."
      ;;
  esac
}

deploy_configs() {
  log "Déploiement des configs..."

  run mkdir -p "$HOME/.config/i3" "$HOME/.config/i3status" "$HOME/.config/rofi"            "$HOME/.config/dunst" "$HOME/.config/picom" "$HOME/.config/gtk-3.0"            "$HOME/.local/share/konsole" "$HOME/Pictures/wallpapers"            "$HOME/Pictures/Screenshots" "$STATE_DIR/themes" "$STATE_DIR/scripts" "$STATE_DIR/lib" "$STATE_DIR/bin" "$STATE_DIR/config" "$STATE_DIR/templates"

  # i3
  run cp -f "$REPO_DIR/config/i3/config" "$HOME/.config/i3/config"
  run cp -f "$REPO_DIR/config/i3/altf4.sh" "$HOME/.config/i3/altf4.sh"
  run cp -f "$REPO_DIR/config/i3/touchpad-natural-scroll.sh" "$HOME/.config/i3/touchpad-natural-scroll.sh"
  run cp -f "$REPO_DIR/config/i3/powermenu.sh" "$HOME/.config/i3/powermenu.sh"
  run cp -f "$REPO_DIR/config/i3/statusbar.sh" "$HOME/.config/i3/statusbar.sh"
  run cp -f "$REPO_DIR/config/i3/clipman-tray-order.sh" "$HOME/.config/i3/clipman-tray-order.sh"
  run cp -f "$REPO_DIR/config/i3/clipboard-menu.sh" "$HOME/.config/i3/clipboard-menu.sh"
  run cp -f "$REPO_DIR/config/i3/clipboard-daemon.sh" "$HOME/.config/i3/clipboard-daemon.sh"
  run cp -f "$REPO_DIR/config/i3/toggle-keyboard.sh" "$HOME/.config/i3/toggle-keyboard.sh"
  run cp -f "$REPO_DIR/config/i3/lock.sh" "$HOME/.config/i3/lock.sh"
  run cp -f "$REPO_DIR/config/i3/theme-menu.sh" "$HOME/.config/i3/theme-menu.sh"
  run chmod +x "$HOME/.config/i3/"*.sh

  # i3status
  run cp -f "$REPO_DIR/config/i3status/config" "$HOME/.config/i3status/config"

  # rofi
  run cp -f "$REPO_DIR/config/rofi/config.rasi" "$HOME/.config/rofi/config.rasi"
  run cp -f "$REPO_DIR/config/rofi/theme.rasi" "$HOME/.config/rofi/theme.rasi"
  run cp -f "$REPO_DIR/config/rofi/powermenu.rasi" "$HOME/.config/rofi/powermenu.rasi"
  run cp -f "$REPO_DIR/config/rofi/confirm.rasi" "$HOME/.config/rofi/confirm.rasi"

  # dunst
  run cp -f "$REPO_DIR/config/dunst/dunstrc" "$HOME/.config/dunst/dunstrc"

  # picom
  run cp -f "$REPO_DIR/config/picom/picom.conf" "$HOME/.config/picom/picom.conf"

  # gtk
  run cp -f "$REPO_DIR/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
  run cp -f "$REPO_DIR/config/gtk-3.0/gtkrc-2.0" "$HOME/.gtkrc-2.0"

  # konsole
  run cp -f "$REPO_DIR/config/konsole/Profile 1.profile" "$HOME/.local/share/konsole/Profile 1.profile"
  run cp -f "$REPO_DIR/config/konsole/LimeDark.colorscheme" "$HOME/.local/share/konsole/LimeDark.colorscheme"
  run cp -f "$REPO_DIR/config/konsole/konsolerc" "$HOME/.config/konsolerc"

  # wallpaper
  run cp -f "$REPO_DIR/wallpapers/City_dark.png" "$HOME/Pictures/wallpapers/City_dark.png"

  # themes + scripts + cli + config templates (for switching/updating later)
  run cp -r "$REPO_DIR/themes/." "$STATE_DIR/themes/"
  run cp -r "$REPO_DIR/scripts/." "$STATE_DIR/scripts/"
  run cp -r "$REPO_DIR/lib/." "$STATE_DIR/lib/"
  run cp -r "$REPO_DIR/bin/." "$STATE_DIR/bin/"
  run cp -r "$REPO_DIR/config/." "$STATE_DIR/config/"
  run cp -r "$REPO_DIR/templates/." "$STATE_DIR/templates/" 2>/dev/null || true
  run cp -f "$REPO_DIR/VERSION" "$STATE_DIR/VERSION"
  run chmod +x "$STATE_DIR/scripts/"*.sh "$STATE_DIR/bin/"* 2>/dev/null || true

  # convenience launchers
  run mkdir -p "$HOME/.local/bin"
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m write %s\n" "$HOME/.local/bin/i3-lime"
    printf "\033[1;33m[dry-run]\033[0m write %s\n" "$HOME/.local/bin/i3-lime-theme"
  else
    cat > "$HOME/.local/bin/i3-lime" << 'WRAP'
#!/usr/bin/env bash
exec "$HOME/.config/i3-lime-setup/bin/i3-lime" "$@"
WRAP
    cat > "$HOME/.local/bin/i3-lime-theme" << 'WRAP'
#!/usr/bin/env bash
exec "$HOME/.config/i3-lime-setup/scripts/apply-theme.sh" "$@"
WRAP
    chmod +x "$HOME/.local/bin/i3-lime" "$HOME/.local/bin/i3-lime-theme"
  fi

  # xprofile
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m write %s\n" "$HOME/.xprofile"
  else
    cat > "$HOME/.xprofile" << 'XPROFILE'
# X profile for i3 session
export XDG_CURRENT_DESKTOP=i3
export QT_QPA_PLATFORMTHEME=qt5ct

# Clavier AZERTY (français)
setxkbmap -layout fr -variant azerty
XPROFILE
  fi

  log "Configs déployées."
}

install_xorg_touchpad() {
  if [ ! -d "/etc/X11/xorg.conf.d" ] && [ "${I3LIME_DRY_RUN:-0}" != "1" ]; then
    log "Création de /etc/X11/xorg.conf.d..."
    run_root mkdir -p /etc/X11/xorg.conf.d
  elif [ ! -d "/etc/X11/xorg.conf.d" ]; then
    printf "\033[1;33m[dry-run]\033[0m mkdir -p /etc/X11/xorg.conf.d\n"
  fi
  log "Installation de la conf touchpad (scroll naturel)..."
  run_root cp -f "$REPO_DIR/config/xorg/99-touchpad-natural.conf" /etc/X11/xorg.conf.d/99-touchpad-natural.conf
}

save_install_state() {
  local state_file="$STATE_DIR/install.env"
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m write %s\n" "$state_file"
    return 0
  fi
  mkdir -p "$STATE_DIR"
  cat > "$state_file" <<EOF
INSTALL_PROFILE="$PROFILE"
INSTALL_THEME="$THEME"
INSTALL_OS_ID="$OS_ID"
INSTALL_OS_FAMILY="$OS_FAMILY"
INSTALL_WITH_LOGIN="$DO_LOGIN"
INSTALL_PACKAGES="$DO_PACKAGES"
INSTALL_DATE="$(date -Iseconds)"
INSTALL_VERSION="$I3LIME_VERSION"
EOF
}

apply_selected_theme() {
  log "Application du thème: $THEME"
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m bash %s %s\n" "$STATE_DIR/scripts/apply-theme.sh" "$THEME"
    return 0
  fi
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
    if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
      printf "\033[1;33m[dry-run]\033[0m bash %s %s\n" "$REPO_DIR/scripts/install-login.sh" "$THEME"
      return 0
    fi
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
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m install 0xProto Nerd Font into %s\n" "$font_dir"
    return 0
  fi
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
  run fc-cache -f >/dev/null 2>&1 || true

  echo
  log "Installation terminée${I3LIME_DRY_RUN:+ (dry-run)}."
  echo "  - Déconnecte-toi puis choisis la session 'i3' dans ton gestionnaire de connexion."
  echo "  - Ou lance: startx /usr/bin/i3"
  echo "  - Raccourcis: Super+Enter terminal | Super+d lanceur | Super+l verrouiller | Super+Shift+t thèmes"
  echo "  - Bascule clavier FR/US: Ctrl+Space"
  echo "  - CLI: i3-lime theme <nom> | i3-lime doctor | i3-lime list-themes"
  echo "  - Écran de connexion (LightDM): i3-lime login <theme>  (ou relancer avec --with-login)"
  echo "  - Rollback: ./uninstall.sh (restaure le dernier backup)"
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
  detect_os
  log "OS détecté: ${OS_ID} (${OS_FAMILY}) | profil: ${PROFILE} | dry-run: ${I3LIME_DRY_RUN}"

  if [ "$DO_PACKAGES" -eq 1 ]; then
    install_packages
  else
    warn "Installation des paquets ignorée (--no-packages)."
  fi

  if [ "$DO_BACKUP" -eq 1 ] && [ "$I3LIME_DRY_RUN" != "1" ]; then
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
  elif [ "$DO_BACKUP" -eq 1 ]; then
    warn "Backup ignoré en dry-run."
  else
    warn "Backup ignoré (--no-backup)."
  fi

  deploy_configs
  save_install_state
  apply_selected_theme
  install_xorg_touchpad
  install_login_screen
  post_install
}

main "$@"
