#!/bin/bash
# add console=ttyS0 to the installed system's kernel cmdline
set -x
mount /dev/vda1 /mnt
sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet loglevel=3 console=ttyS0"/' /mnt/etc/default/grub
sed -i 's/quiet loglevel=3/quiet loglevel=3 console=ttyS0/' /mnt/boot/grub/grub.cfg
grep -n 'linux ' /mnt/boot/grub/grub.cfg | head -4
umount /mnt
echo BOOTFIX_DONE
