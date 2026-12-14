#!/bin/bash
# rebuild the FlowOS ISO with the keyless patch baked into airootfs
# run in the live FlowOS guest (booted from the ISO), scratch disk = /dev/vda
set -x

if ! blkid /dev/vda >/dev/null 2>&1; then mkfs.ext4 -F -q /dev/vda; fi
mkdir -p /scratch
mount /dev/vda /scratch

# tools
cat > /tmp/pacman-nosig.conf <<'EOF'
[options]
Architecture = auto
SigLevel = Never
[core]
Include = /etc/pacman.d/mirrorlist
[extra]
Include = /etc/pacman.d/mirrorlist
EOF
grep -q '^Server' /etc/pacman.d/mirrorlist || echo 'Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch' >> /etc/pacman.d/mirrorlist
pacman --config /tmp/pacman-nosig.conf -Sy --noconfirm --needed xorriso squashfs-tools > /scratch/pm.log 2>&1
tail -3 /scratch/pm.log

# overlay view of the live rootfs
mkdir -p /lower /merged /scratch/upper /scratch/work
mountpoint -q /lower || mount -t squashfs -o loop,ro /run/archiso/bootmnt/flowos/x86_64/airootfs.sfs /lower
mountpoint -q /merged || mount -t overlay overlay -o lowerdir=/lower,upperdir=/scratch/upper,workdir=/scratch/work /merged

# --- the keyless patch ---
curl -s http://10.0.2.2:8080/patch/flow-licence -o /tmp/flow-licence
install -m755 /tmp/flow-licence /merged/usr/local/bin/flow-licence
for u in flow-licence-enforce.service flow-licence-tick.timer flowos-licence-recheck.timer flowos-licence-recheck.service; do
    ln -sf /dev/null /merged/etc/systemd/system/$u
done
mkdir -p /merged/var/lib/flowos/licence
printf '%s\n' '{"status": "activated", "edition": "", "licence": "", "checked": 0, "message": "", "reason": "", "updatesAllowed": true, "locked": false}' > /merged/var/lib/flowos/licence/state.json
chmod 644 /merged/var/lib/flowos/licence/state.json

# keyless installer instead of the gated one on tty1
curl -s http://10.0.2.2:8080/patch/flow-autoinstall -o /merged/usr/local/bin/flow-autoinstall
chmod 755 /merged/usr/local/bin/flow-autoinstall
[ -e /merged/root/.bash_profile.installer ] || cp /merged/root/.bash_profile /merged/root/.bash_profile.installer
cat > /merged/root/.bash_profile <<'EOF'
if [[ $(tty) == /dev/tty1 && -z ${WAYLAND_DISPLAY:-} ]]; then
    exec /usr/local/bin/flow-autoinstall
fi
EOF

# --- new squashfs ---
mksquashfs /merged /scratch/airootfs.sfs -comp zstd -noappend -quiet

# checksum file in the medium's own format
hex=$(sha512sum /scratch/airootfs.sfs | cut -d' ' -f1)
sed -E "s/[0-9a-f]{128}/$hex/" /run/archiso/bootmnt/flowos/x86_64/airootfs.sha512 > /scratch/airootfs.sha512

# --- clone the ISO with the two files replaced (keeps all boot structures) ---
rm -f /scratch/FlowOS-26.12-keyless.iso
xorriso -indev /dev/sr0 -outdev /scratch/FlowOS-26.12-keyless.iso \
    -map /scratch/airootfs.sfs /flowos/x86_64/airootfs.sfs \
    -map /scratch/airootfs.sha512 /flowos/x86_64/airootfs.sha512

ls -la /scratch/FlowOS-26.12-keyless.iso

# --- send it home ---
curl -s -T /scratch/FlowOS-26.12-keyless.iso http://10.0.2.2:8090/FlowOS-26.12-keyless.iso
echo ISO_DONE
