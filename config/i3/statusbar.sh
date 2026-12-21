#!/usr/bin/env python3
import json, subprocess, sys, os, threading

I3STATUS = ["i3status", "-c", os.path.expanduser("~/.config/i3status/config")]
POWER_CMD = os.path.expanduser("~/.config/i3/powermenu.sh")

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
        if ev.get("name") == "power" and ev.get("button") == 1:
            subprocess.Popen([POWER_CMD])

def main():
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
        # fallback: only power button
        sys.stdout.write(json.dumps([{"full_text": " ⏻ ", "name": "power", "color": "#D2F04F"}]) + "\n")
        sys.stdout.flush()
        return

    threading.Thread(target=handle_clicks, daemon=True).start()

    first = True
    for raw in proc.stdout:
        line = raw.rstrip("\n").strip()
        if not line:
            continue
        # skip i3status header / array start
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

        power_block = {
            "full_text": " ⏻ ",
            "name": "power",
            "color": "#D2F04F",
            "separator": True,
            "separator_block_width": 12,
        }
        blocks = blocks + [power_block]

        prefix = "" if first else ","
        sys.stdout.write(prefix + json.dumps(blocks, ensure_ascii=False) + "\n")
        sys.stdout.flush()
        first = False

if __name__ == "__main__":
    main()
