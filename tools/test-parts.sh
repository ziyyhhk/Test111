#!/bin/bash
# try FLOW_NATIVE_PARTS combinations and screenshot each
export XDG_RUNTIME_DIR=/run/user/0 WAYLAND_DISPLAY=wayland-1
i=0
for parts in "desktop" "desktop bar" "bar" "dock" "desktop bar dock" "installer desktop"; do
    i=$((i + 1))
    pkill -f flow-shell-native
    sleep 2
    FLOW_NATIVE_PARTS="$parts" nohup flow-shell-native > "/tmp/fs-$i.log" 2>&1 &
    sleep 12
    grim "/tmp/shot-$i.png" 2>>"/tmp/fs-$i.log"
    echo "== $i parts=[$parts] png=$(stat -c%s /tmp/shot-$i.png 2>/dev/null)"
    tail -2 "/tmp/fs-$i.log"
done
pkill -f flow-shell-native
sleep 1
FLOW_NATIVE_PARTS="desktop bar dock" nohup flow-shell-native > /tmp/fs-final.log 2>&1 &
echo PARTS_DONE
