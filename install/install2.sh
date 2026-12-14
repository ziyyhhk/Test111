#!/bin/bash
# finish the hand install onto /mnt (run in the live FlowOS guest, root)
set -x

genfstab -U /mnt >> /mnt/etc/fstab
cat /mnt/etc/fstab

# chroot plumbing
for d in dev proc sys run; do
    mount --bind /$d /mnt/$d 2>/dev/null
done

# bootloader: BIOS grub on the MBR of the target disk
arch-chroot /mnt grub-install --target=i386-pc --recheck /dev/vda
arch-chroot /mnt grub-mkconfig -o /boot/grub/grub.cfg

echo INSTALL2_DONE
