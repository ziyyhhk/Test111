#!/usr/bin/env python3
"""Look at the FlowOS installer screen and click things by their label.

usage:
  python click.py --ocr            just OCR the current screen
  python click.py --shot           just save a screenshot
  python click.py "continue"       click the first OCR line containing the text
  python click.py -x 640 -y 525    click exact coordinates
"""
import os
import socket
import subprocess
import sys
import time

from PIL import Image

MON_HOST = "127.0.0.1"
MON_PORT = int(os.environ.get("MON_PORT", "4556"))
SWAYSOCK = "/run/user/0/sway-ipc.0.10697.sock"
WORKDIR = r"C:\Users\akira\flowos"


def mon(cmd):
    s = socket.create_connection((MON_HOST, MON_PORT), timeout=5)
    s.settimeout(0.3)
    time.sleep(0.2)
    try:
        while s.recv(65536):
            pass
    except socket.timeout:
        pass
    s.sendall((cmd + "\n").encode())
    time.sleep(0.5)
    s.close()


def shot():
    ppm = WORKDIR + r"\shot.ppm"
    png = WORKDIR + r"\shot.png"
    mon("screendump " + ppm.replace("\\", "/"))
    Image.open(ppm).save(png)
    return png


def ocr(png):
    r = subprocess.run(
        ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass",
         "-File", WORKDIR + r"\ocr.ps1", "-Path", png],
        capture_output=True, text=True)
    lines = []
    for line in r.stdout.splitlines():
        if not line.strip():
            continue
        box, _, text = line.partition(" ")
        try:
            x, y, w, h = (int(v) for v in box.split(","))
        except ValueError:
            continue
        lines.append((x, y, w, h, text))
    return lines


def click(x, y):
    cmd = (
        "export SWAYSOCK=$(ls /run/user/0/sway-ipc.0.* 2>/dev/null | head -1); "
        "swaymsg seat - cursor set %d %d; "
        "swaymsg seat - cursor press button1; "
        "swaymsg seat - cursor release button1"
        % (x, y)
    )
    subprocess.run(
        ["python", "serial.py", "run", cmd, "60"],
        cwd=WORKDIR, capture_output=True, text=True)


def main():
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    if args[0] == "--shot":
        print(shot())
        return
    lines = ocr(shot())
    if args[0] == "--ocr":
        for x, y, w, h, t in lines:
            print("%d,%d,%d,%d %s" % (x, y, w, h, t))
        return
    if args[0] == "-x":
        click(int(args[1]), int(args[3]))
        print("clicked", args[1], args[3])
        return
    target = args[0].lower()
    hits = [l for l in lines if target in l[4].lower()]
    if not hits:
        print("NOT FOUND:", target)
        return
    # shortest matching label is nearly always the button, not a paragraph
    x, y, w, h, t = min(hits, key=lambda l: len(l[4]))
    cx, cy = x + w // 2, y + h // 2
    click(cx, cy)
    print("clicked %r at %d,%d" % (t, cx, cy))


if __name__ == "__main__":
    main()
