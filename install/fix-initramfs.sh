#!/bin/bash
# rebuild the installed system's initramfs without the archiso hook
set -x
mount /dev/vda1 /mnt
for d in dev proc sys run; do mount --bind /$d /mnt/$d 2>/dev/null; done

ls /mnt/etc/mkinitcpio.conf.d/ 2>/dev/null
for f in /mnt/etc/mkinitcpio.conf.d/*; do
    [ -f "$f" ] && mv "$f" "$f.off"
done
grep -rn '^HOOKS' /mnt/etc/mkinitcpio.conf /mnt/etc/mkinitcpio.conf.d/ 2>/dev/null | head -5

# fast compression: TCG emulation makes zstd -19 crawl
sed -i 's/^#\?COMPRESSION=.*/COMPRESSION="gzip"/' /mnt/etc/mkinitcpio.conf
grep '^COMPRESSION' /mnt/etc/mkinitcpio.conf

arch-chroot /mnt mkinitcpio -g /boot/initramfs-linux-flowos.img 2>&1 | tail -4
ls -la /mnt/boot/
umount -R /mnt 2>/dev/null
echo FIX_DONE
