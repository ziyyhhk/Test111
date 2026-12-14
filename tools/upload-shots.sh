#!/bin/bash
# upload the part-test screenshots and a fresh desktop capture
export XDG_RUNTIME_DIR=/run/user/0 WAYLAND_DISPLAY=wayland-1
grim /tmp/final.png 2>/dev/null
for i in 1 2 3 4 5 6; do
    curl -s -T "/tmp/shot-$i.png" "http://10.0.2.2:8090/shot-$i.png"
done
curl -s -T /tmp/final.png http://10.0.2.2:8090/desktop-screenshot.png
echo UP_DONE
