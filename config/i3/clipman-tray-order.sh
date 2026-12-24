#!/usr/bin/env bash
# i3bar classe les icônes du systray par ordre alphabétique de WM_CLASS
# (la classe la plus "grande" est placée à droite). L'icône de xfce4-clipman
# a pour classe "Xfce4-clipman", après "Nm-applet" : elle apparaît donc à
# droite du réseau. On force sa classe à "A-clipman" pour la placer avant.

set -u

python3 - <<'PY'
import ctypes, subprocess, time

x11 = ctypes.CDLL('libX11.so.6')
x11.XOpenDisplay.restype = ctypes.c_void_p
x11.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
x11.XInternAtom.restype = ctypes.c_ulong
x11.XChangeProperty.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong,
                                ctypes.c_ulong, ctypes.c_int, ctypes.c_int,
                                ctypes.c_char_p, ctypes.c_int]
x11.XFlush.argtypes = [ctypes.c_void_p]

d = x11.XOpenDisplay(None)
wm_class = x11.XInternAtom(d, b'WM_CLASS', 0)
data = b'xfce4-clipman\x00A-clipman\x00'
adjusted = set()


def tray_windows(tree):
    if 'i3bar for output' not in tree:
        return []
    block = tree.split('i3bar for output', 1)[1].split('children:', 1)[1]
    wins = []
    for line in block.splitlines():
        if line.startswith('     0x'):
            break
        if not line.startswith('           0x'):
            continue
        parts = line.strip().split()
        if len(parts) >= 3 and parts[1] == '"Clipman":' and 'Xfce4-clipman' in line:
            try:
                wins.append(int(parts[0], 16))
            except ValueError:
                pass
    return wins


while True:
    try:
        tree = subprocess.check_output(['xwininfo', '-root', '-tree'], text=True)
        for win in tray_windows(tree):
            if win in adjusted:
                continue
            x11.XChangeProperty(d, win, wm_class, 31, 8, 0, data, len(data))
            x11.XFlush(d)
            adjusted.add(win)
            # Si nm-applet est déjà dans le tray, le redémarrer une fois pour
            # forcer i3bar à recalculer la position des icônes.
            if '"Nm-applet"' in tree:
                subprocess.run(['pkill', '-x', 'nm-applet'], check=False)
                time.sleep(0.5)
                subprocess.Popen(['nohup', 'nm-applet'],
                                 stdout=subprocess.DEVNULL,
                                 stderr=subprocess.DEVNULL,
                                 start_new_session=True)
    except Exception:
        pass
    time.sleep(2)
PY
