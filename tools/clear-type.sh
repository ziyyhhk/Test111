#!/bin/bash
# clear the focused field and type the forged key
export XDG_RUNTIME_DIR=/run/user/0 WAYLAND_DISPLAY=wayland-1
for i in $(seq 1 30); do wtype -k BackSpace; done
wtype "${1:-FLOW-12345-67890-12345-6789W}"
