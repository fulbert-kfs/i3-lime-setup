#!/usr/bin/env bash
# Alt+F4: close focused window; if no window, open power menu.
has_window=$(i3-msg -t get_tree | python3 -c '
import json,sys
try:
    t=json.load(sys.stdin)
except Exception:
    print("yes"); raise SystemExit
def find_focused(n):
    if n.get("focused"):
        return n
    for c in n.get("nodes", []) + n.get("floating_nodes", []):
        r=find_focused(c)
        if r:
            return r
    return None
n=find_focused(t)
print("yes" if n and n.get("window") else "no")
' 2>/dev/null)

if [ "$has_window" = "no" ]; then
    exec ~/.config/i3/powermenu.sh
else
    i3-msg kill >/dev/null
fi
