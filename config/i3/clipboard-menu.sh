#!/usr/bin/env bash
set -euo pipefail

# Clipboard history menu for i3 (xfce4-clipman backend) with rofi.

HISTORY_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/xfce4/clipman/textsrc"
THEME_FILE="$HOME/.config/rofi/powermenu.rasi"
STATE_FILE="$HOME/.config/i3-lime-setup/theme.env"

if ! command -v rofi >/dev/null 2>&1; then
  exit 0
fi

# Start the clipman daemon if it is not running yet.
if ! pgrep -x xfce4-clipman >/dev/null 2>&1 && command -v xfce4-clipman >/dev/null 2>&1; then
  nohup xfce4-clipman >/dev/null 2>&1 &
  sleep 0.4
fi

theme_args=()
[ -f "$THEME_FILE" ] && theme_args=(-theme "$THEME_FILE")

accent="#D2F04F"
if [ -f "$STATE_FILE" ]; then
  # shellcheck disable=SC1090
  accent="$(sed -n 's/^ACCENT="\{0,1\}\(#[0-9A-Fa-f]\{6\}\)"\{0,1\}$/\1/p' "$STATE_FILE" | head -1)"
  accent="${accent:-#D2F04F}"
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

python3 - "$HISTORY_FILE" "$tmpdir" <<'PY'
import os, sys

history, outdir = sys.argv[1], sys.argv[2]
items = []
try:
    import gi
    gi.require_version("GLib", "2.0")
    from gi.repository import GLib
    kf = GLib.KeyFile.new()
    kf.load_from_file(history, GLib.KeyFileFlags.NONE)
    items = list(kf.get_string_list("texts", "texts"))
except Exception:
    pass

with open(os.path.join(outdir, "list"), "w", encoding="utf-8") as out:
    for idx, text in enumerate(items):
        path = os.path.join(outdir, "%04d" % idx)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        preview = " ".join(text.split())
        if not preview:
            preview = "(vide)"
        out.write("%04d  %s\n" % (idx, preview[:180]))
PY

[ -s "$tmpdir/list" ] || exit 0

chosen="$(rofi -dmenu -i -p "Clipboard" "${theme_args[@]}" \
  -theme-str "window {width: 720px;} listview {lines: 12;} window {border-color: ${accent};}" \
  < "$tmpdir/list")" || exit 0

idx="${chosen%%[[:space:]]*}"
[ -f "$tmpdir/$idx" ] || exit 0

python3 - "$tmpdir/$idx" <<'PY'
import subprocess, sys

with open(sys.argv[1], "r", encoding="utf-8") as f:
    text = f.read()

# Prefer clipman's D-Bus action so it knows about the new selection.
try:
    import gi
    gi.require_version("Gio", "2.0")
    gi.require_version("GLib", "2.0")
    from gi.repository import Gio, GLib
    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    params = GLib.Variant("(av)", ([GLib.Variant("s", text)],))
    bus.call_sync("org.xfce.clipman", "/org/xfce/clipman",
                  "org.gtk.Actions", "Activate", params,
                  GLib.VariantType("()"), Gio.DBusCallFlags.NONE, 2000, None)
    sys.exit(0)
except Exception:
    pass

for cmd in (["xclip", "-selection", "clipboard"], ["xsel", "--clipboard", "--input"]):
    try:
        subprocess.run(cmd, input=text.encode("utf-8"), check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        sys.exit(0)
    except Exception:
        continue
PY
