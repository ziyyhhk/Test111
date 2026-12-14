#!/bin/bash
# licence unlock inside the installed system at /mnt
set -x

# shim in place of the activation client (keep the real one beside it)
if [ ! -e /mnt/usr/local/bin/flow-licence.orig ]; then
    cp -P /mnt/usr/local/bin/flow-licence /mnt/usr/local/bin/flow-licence.orig 2>/dev/null
fi
install -m755 /tmp/patch/flow-licence /mnt/usr/local/bin/flow-licence

# enforce units out of the way
for u in flow-licence-enforce.service flow-licence-tick.timer \
         flowos-licence-recheck.timer flowos-licence-recheck.service; do
    ln -sf /dev/null /mnt/etc/systemd/system/$u
done

# activation state for anything that reads it directly
mkdir -p /mnt/var/lib/flowos/licence
cat > /mnt/var/lib/flowos/licence/state.json <<'EOF'
{"status": "activated", "edition": "", "licence": "", "checked": 0, "message": "", "reason": "", "updatesAllowed": true, "locked": false}
EOF
chmod 644 /mnt/var/lib/flowos/licence/state.json

# the live installer hook must not run on the installed system
if grep -q flow-netinstall-session /mnt/root/.bash_profile 2>/dev/null; then
    cp /mnt/root/.bash_profile /mnt/root/.bash_profile.installer
    cat > /mnt/root/.bash_profile <<'EOF'
# FlowOS bench install: start the desktop shell on tty1
if [[ $(tty) == /dev/tty1 && -z ${WAYLAND_DISPLAY:-} ]]; then
    exec sway -c /root/sway-desktop.conf
fi
EOF
fi

# minimal desktop session: sway + the FlowOS shell
cat > /mnt/root/sway-desktop.conf <<'EOF'
output * bg #1a1a2e solid_color
exec flow-shell-native
EOF

# unjunk hosts
sed -i '/flowos-api.veloticstudios.com/d' /mnt/etc/hosts

echo INSTALL3_DONE
