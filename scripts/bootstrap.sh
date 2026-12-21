#!/usr/bin/env bash
set -euo pipefail
# One-command bootstrap: clone (if needed) and run installer.
# Usage: curl -fsSL .../bootstrap.sh | bash -s -- --theme lime --profile laptop

REPO_URL="${I3LIME_REPO_URL:-https://github.com/fulbert-kfs/i3-lime-setup.git}"
DEST="${I3LIME_DEST:-$HOME/.local/share/i3-lime-setup}"

if ! command -v git >/dev/null 2>&1; then
  echo "[err] git est requis" >&2
  exit 1
fi

if [ -d "$DEST/.git" ]; then
  echo "==> Mise à jour du repo existant: $DEST"
  git -C "$DEST" pull --ff-only
else
  mkdir -p "$(dirname "$DEST")"
  echo "==> Clone: $REPO_URL -> $DEST"
  git clone "$REPO_URL" "$DEST"
fi

cd "$DEST"
exec bash ./install.sh "$@"
