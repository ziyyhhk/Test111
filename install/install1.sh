#!/bin/bash
# copy the live rootfs onto the target mounted at /mnt
set -x
tar -C / -cf - \
    --exclude=./proc --exclude=./sys --exclude=./dev --exclude=./run \
    --exclude=./tmp --exclude=./mnt --exclude=./var/tmp \
    --exclude=./var/cache/pacman/pkg --exclude=./lost+found \
    . | tar -C /mnt -xpf -
echo "COPY_EXIT=$?"
mkdir -p /mnt/proc /mnt/sys /mnt/dev /mnt/run /mnt/tmp /mnt/mnt
chmod 1777 /mnt/tmp
echo COPY_DONE
