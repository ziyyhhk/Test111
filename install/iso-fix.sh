#!/bin/bash
# redo the ISO clone keeping the El Torito boot record
set -x
mkdir -p /scratch
mount /dev/vda /scratch 2>/dev/null

if ! command -v xorriso >/dev/null; then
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
    pacman --config /tmp/pacman-nosig.conf -Sy --noconfirm --needed xorriso > /tmp/pm2.log 2>&1
    tail -2 /tmp/pm2.log
fi

rm -f /scratch/FlowOS-26.12-keyless.iso
xorriso -indev /scratch/orig.iso -outdev /scratch/FlowOS-26.12-keyless.iso \
    -boot_image any replay \
    -map /scratch/airootfs.sfs /flowos/x86_64/airootfs.sfs \
    -map /scratch/airootfs.sha512 /flowos/x86_64/airootfs.sha512
ls -la /scratch/FlowOS-26.12-keyless.iso
curl -s -T /scratch/FlowOS-26.12-keyless.iso http://10.0.2.2:8090/FlowOS-26.12-keyless.iso
echo REBUILD2_DONE
