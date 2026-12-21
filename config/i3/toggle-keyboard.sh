#!/usr/bin/env bash
set -euo pipefail

layout=$(setxkbmap -query | awk '/^layout:/{print $2}')
variant=$(setxkbmap -query | awk '/^variant:/{print $2}')

if [ "$layout" = "fr" ]; then
  setxkbmap -layout us
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Clavier" -t 1200 "US (QWERTY)" 2>/dev/null || true
  fi
else
  setxkbmap -layout fr -variant azerty
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Clavier" -t 1200 "FR (AZERTY)" 2>/dev/null || true
  fi
fi
