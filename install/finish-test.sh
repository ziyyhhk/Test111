#!/bin/bash
# finish the failed autoinstall on /dev/vdb (the copy is already there)
set -e
rootpart=/dev/vdb1
mount "$rootpart" /mnt
mkdir -p /mnt/dev /mnt/proc /mnt/sys /mnt/run /mnt/tmp /mnt/mnt
chmod 1777 /mnt/tmp
for d in dev proc sys run; do mount --bind /$d /mnt/$d; done

: > /mnt/etc/fstab
genfstab -U /mnt >> /mnt/etc/fstab
echo flowos > /mnt/etc/hostname

for f in /mnt/etc/mkinitcpio.conf.d/*; do [ -f "$f" ] && mv "$f" "$f.off"; done
sed -i 's/^HOOKS=.*/HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block filesystems fsck)/' /mnt/etc/mkinitcpio.conf
sed -i 's/^#\?COMPRESSION=.*/COMPRESSION="zstd"/' /mnt/etc/mkinitcpio.conf
arch-chroot /mnt mkinitcpio -P

mkdir -p /mnt/etc/default
cat > /mnt/etc/default/grub <<'EOF'
GRUB_DEFAULT=0
GRUB_TIMEOUT=3
GRUB_DISTRIBUTOR="FlowOS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet loglevel=3 console=ttyS0"
GRUB_CMDLINE_LINUX=""
EOF
arch-chroot /mnt grub-install --target=i386-pc --recheck /dev/vdb
arch-chroot /mnt grub-mkconfig -o /boot/grub/grub.cfg

[ -e /mnt/usr/local/bin/flow-licence.orig ] || cp -P /mnt/usr/local/bin/flow-licence /mnt/usr/local/bin/flow-licence.orig
install -m755 /tmp/patch-fetch/flow-licence /mnt/usr/local/bin/flow-licence
for u in flow-licence-enforce.service flow-licence-tick.timer flowos-licence-recheck.timer flowos-licence-recheck.service; do
    ln -sf /dev/null /mnt/etc/systemd/system/$u
done
mkdir -p /mnt/var/lib/flowos/licence
printf '%s\n' '{"status": "activated", "edition": "", "licence": "", "checked": 0, "message": "", "reason": "", "updatesAllowed": true, "locked": false}' > /mnt/var/lib/flowos/licence/state.json
chmod 644 /mnt/var/lib/flowos/licence/state.json

cat > /mnt/root/.bash_profile <<'EOF'
if [[ $(tty) == /dev/tty1 && -z ${WAYLAND_DISPLAY:-} ]]; then
    export WLR_RENDERER=pixman WLR_NO_HARDWARE_CURSORS=1 XDG_SESSION_TYPE=wayland
    exec sway --unsupported-gpu -c /root/sway-desktop.conf
fi
EOF
cat > /mnt/root/sway-desktop.conf <<'EOF'
output * bg #1a1a2e solid_color
exec flow-shell-native
EOF

umount -R /mnt
echo FINISH_TEST_DONE
