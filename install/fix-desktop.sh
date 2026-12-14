#!/bin/bash
# fix the tty1 desktop session: software renderer like the installer used
set -x
cat > /root/.bash_profile <<'EOF'
# FlowOS bench install: start the desktop shell on tty1
if [[ $(tty) == /dev/tty1 && -z ${WAYLAND_DISPLAY:-} ]]; then
    export WLR_RENDERER=pixman WLR_NO_HARDWARE_CURSORS=1 XDG_SESSION_TYPE=wayland
    exec sway --unsupported-gpu -c /root/sway-desktop.conf
fi
EOF
systemctl restart getty@tty1
echo DESKTOP_FIX_DONE
