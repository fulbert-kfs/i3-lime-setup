#!/usr/bin/env bash
# Active le scroll naturel (inversé) du touchpad sous X11/libinput.

# 1) Réglage GNOME/XFCE (utile si un daemon tourne)
gsettings set org.gnome.desktop.peripherals.touchpad natural-scroll true 2>/dev/null || true

# 2) Réglage via xinput (i3)
if command -v xinput >/dev/null 2>&1; then
    for id in $(xinput list --id-only 2>/dev/null); do
        name=$(xinput list --name-only "$id" 2>/dev/null || true)
        if [[ "$name" =~ [Tt]ouchpad|[Tt]rackpad|ELAN|Synaptics|TrackPoint|Pointer ]]; then
            props=$(xinput list-props "$id" 2>/dev/null || true)
            if grep -q "libinput Natural Scrolling Enabled" <<< "$props"; then
                xinput set-prop "$id" "libinput Natural Scrolling Enabled" 1 2>/dev/null || true
            fi
        fi
    done
fi
