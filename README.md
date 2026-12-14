# Test111

FlowOS 26.12 keyless workbench. Tooling and patches to run FlowOS without a
Velotic product key, plus a rebuilt ISO that installs itself keyless.

## What FlowOS gates on

- `flow-licence` (symlink onto `flowos-tools`, a Nuitka onefile) is the whole
  local activation surface: `status`, `gate`, `check`, `header`, `tick`,
  `allowed`, `fetch`, `prepare`, `activate`, `deactivate`.
- The installer talks to it as a subprocess (`FLOW_LICENCE_CMD`).
- `flow-licence-enforce.service` is a root oneshot that refuses unactivated
  states; `flow-licence-tick.timer` counts unactivated days;
  `flowos-licence-recheck.timer` rechecks.
- `/usr/share/flowos/licence/keys/v1.pem` is the Ed25519 key the client uses to
  verify signed answers from the activation server.
- The installer's product-key page (`flow-shell-native`, Rust) checks the key
  locally: the key is itself a signed blob. Cutting the network does not change
  the error message, so there is no server round-trip to fake. Patching that
  check is a crypto project, not an install-day fix.

## The road that works

1. `patch/flow-licence` replaces the local client with a shim that answers
   activated for every local query and forwards byte-moving commands (`fetch`)
   to the real client.
2. The four licence units are masked to `/dev/null`.
3. `state.json` is written activated for anything that reads it directly.
4. `patch/flow-autoinstall` replaces the gated installer on tty1 of the live
   medium: it asks for a disk, double-confirms, copies the live rootfs, builds
   the initramfs, installs GRUB (BIOS or UEFI), applies the licence patch and
   sets up the desktop session.

## The ISO

`install/iso-rebuild.sh` squashes the patched rootfs (overlay on the stock
airootfs, so only changed files are written), `install/iso-fix.sh` clones the
original ISO with `xorriso -boot_image any replay` (keeps El Torito and the
boot-info table), and uploads the result. Both BIOS and UEFI boot paths were
verified.

## Tools

- `tools/serial.py` drives a QEMU serial console over TCP (marker-based).
- `tools/mon.py` sends QEMU monitor commands (screendump, hotplug).
- `tools/ocr.ps1` + `tools/click.py` read the installer GUI as text (Windows
  OCR) and click labels through sway IPC.
- `tools/iso_file.py`, `tools/list_iso.py`, `tools/compare_boot.py` read and
  compare ISO9660 contents and El Torito records.

## Verified

- Installed FlowOS (hand install and autoinstall) boots from disk:
  `flow-licence status` activated, `gate` false, enforce masked and inactive,
  sway + `flow-shell-native` running on tty1.
- Keyless ISO boots on BIOS and UEFI to the keyless installer prompt.
