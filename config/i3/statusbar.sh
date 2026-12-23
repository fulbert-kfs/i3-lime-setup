#!/usr/bin/env python3
import json, subprocess, sys, os, threading

I3STATUS = ["i3status", "-c", os.path.expanduser("~/.config/i3status/config")]
POWER_CMD = os.path.expanduser("~/.config/i3/powermenu.sh")
CLIPBOARD_CMD = os.path.expanduser("~/.config/i3/clipboard-menu.sh")
STATE_FILE = os.path.expanduser("~/.config/i3-lime-setup/theme.env")
DEFAULT_ACCENT = "#D2F04F"


def load_accent():
    accent = DEFAULT_ACCENT
    try:
        with open(STATE_FILE, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line.startswith("ACCENT="):
                    val = line.split("=", 1)[1].strip().strip('"').strip("'")
                    if val.startswith("#") and len(val) == 7:
                        accent = val
    except Exception:
        pass
    return accent


def handle_clicks():
    for line in sys.stdin:
        line = line.strip()
        if not line or line == "[":
            continue
        if line.startswith(","):
            line = line[1:]
        try:
            ev = json.loads(line)
        except Exception:
            continue
        name = ev.get("name")
        if name == "power" and ev.get("button") == 1:
            subprocess.Popen([POWER_CMD])
        elif name == "clipboard" and ev.get("button") == 1:
            subprocess.Popen([CLIPBOARD_CMD])


def main():
    accent = load_accent()
    sys.stdout.write(json.dumps({"version": 1, "click_events": True}) + "\n")
    sys.stdout.write("[\n")
    sys.stdout.flush()

    try:
        proc = subprocess.Popen(
            I3STATUS,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
    except Exception:
        sys.stdout.write(json.dumps([
            {"full_text": " ⏻ ", "name": "power", "color": accent},
            {"full_text": "  ", "name": "clipboard", "color": accent}
        ]) + "\n")
        sys.stdout.flush()
        return

    threading.Thread(target=handle_clicks, daemon=True).start()

    first = True
    for raw in proc.stdout:
        line = raw.rstrip("\n").strip()
        if not line:
            continue
        if line.startswith('{"version"') or line == "[":
            continue

        payload = line
        if payload.startswith(","):
            payload = payload[1:]
        if payload.endswith(","):
            payload = payload[:-1]

        try:
            blocks = json.loads(payload)
        except Exception:
            continue
        if not isinstance(blocks, list):
            continue

        clipboard_block = {
            "full_text": "  ",
            "name": "clipboard",
            "color": accent,
            "separator": True,
            "separator_block_width": 10,
        }
        power_block = {
            "full_text": " ⏻ ",
            "name": "power",
            "color": accent,
            "separator": True,
            "separator_block_width": 12,
        }
        blocks = blocks + [power_block, clipboard_block]

        prefix = "" if first else ","
        sys.stdout.write(prefix + json.dumps(blocks, ensure_ascii=False) + "\n")
        sys.stdout.flush()
        first = False


if __name__ == "__main__":
    main()
