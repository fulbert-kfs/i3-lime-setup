#!/usr/bin/env bash
# Shared helpers for i3-lime-setup

set -euo pipefail

I3LIME_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
I3LIME_VERSION="$(cat "$I3LIME_ROOT/VERSION" 2>/dev/null || echo "dev")"
I3LIME_STATE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/i3-lime-setup"
I3LIME_BACKUP_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/i3-lime-backup"
I3LIME_THEME_FILE="$I3LIME_STATE_DIR/theme.env"

log()  { printf "\033[1;32m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[err]\033[0m %s\n" "$*" >&2; }
info() { printf "    %s\n" "$*"; }
die()  { err "$*"; exit 1; }

need_cmd() { command -v "$1" >/dev/null 2>&1; }

have_sudo() {
  if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
  else
    SUDO="sudo"
  fi
}

run() {
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m %s\n" "$*"
    return 0
  fi
  "$@"
}

run_root() {
  have_sudo
  if [ "${I3LIME_DRY_RUN:-0}" = "1" ]; then
    printf "\033[1;33m[dry-run]\033[0m %s %s\n" "${SUDO:-}" "$*"
    return 0
  fi
  if [ -n "${SUDO:-}" ]; then
    "$SUDO" "$@"
  else
    "$@"
  fi
}

detect_os() {
  OS_ID="unknown"
  OS_LIKE=""
  if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    OS_ID="${ID:-unknown}"
    OS_LIKE="${ID_LIKE:-}"
  fi
  case "$OS_ID" in
    debian|ubuntu|kali|linuxmint|pop|elementary) OS_FAMILY="debian" ;;
    arch|endeavouros|manjaro|cachyos) OS_FAMILY="arch" ;;
    fedora) OS_FAMILY="fedora" ;;
    opensuse*|sles) OS_FAMILY="suse" ;;
    *)
      if [[ "$OS_LIKE" == *debian* ]] || [[ "$OS_LIKE" == *ubuntu* ]]; then OS_FAMILY="debian"
      elif [[ "$OS_LIKE" == *arch* ]]; then OS_FAMILY="arch"
      elif [[ "$OS_LIKE" == *fedora* ]] || [[ "$OS_LIKE" == *rhel* ]]; then OS_FAMILY="fedora"
      else OS_FAMILY="unknown"; fi
      ;;
  esac
  export OS_ID OS_LIKE OS_FAMILY
}

list_theme_names() {
  local d
  for d in "$I3LIME_ROOT"/themes/*/theme.env; do
    [ -f "$d" ] || continue
    basename "$(dirname "$d")"
  done
}

theme_file_for() {
  local name="$1"
  local f="$I3LIME_ROOT/themes/$name/theme.env"
  [ -f "$f" ] && { echo "$f"; return 0; }
  f="$I3LIME_STATE_DIR/themes/$name/theme.env"
  [ -f "$f" ] && { echo "$f"; return 0; }
  return 1
}

current_theme_name() {
  if [ -f "$I3LIME_THEME_FILE" ]; then
    # shellcheck disable=SC1090
    . "$I3LIME_THEME_FILE"
    echo "${THEME_NAME:-unknown}"
  else
    echo "lime"
  fi
}
