# Test111

FlowOS offline-unlock workbench. Everything here is bench tooling for taking an
unlicensed FlowOS live medium to an activated local state without Velotic's
activation server.

## What FlowOS gates on

- `flow-licence` (a symlink onto `flowos-tools`, Nuitka onefile) is the whole
  local activation surface: `status`, `gate`, `check`, `header`, `tick`,
  `allowed`, `fetch`, `prepare`, `activate`, `deactivate`.
- The installer talks to it as a subprocess (`FLOW_LICENCE_CMD`).
- `flow-licence-enforce.service` is a root oneshot that refuses unactivated
  states; `flow-licence-tick.timer` counts unactivated days.
- `/usr/share/flowos/licence/keys/v1.pem` is the Ed25519 key the client uses to
  verify signed answers from the activation server.
- The product-key page in the installer shell (`flow-shell-native`, Rust)
  validates the key locally: the key itself is a signed blob. Cutting the
  network does not change the error, so there is no server round-trip to fake.

## What this repo does

`patch/flow-licence` replaces the local activation client with a shim that
answers activated for every local query and forwards byte-moving commands
(`fetch`) to the real client. The live/installed system then never sees an
unactivated state.

## Tools

- `tools/serial.py` drives the QEMU serial console over TCP (marker-based
  command execution).
- `tools/mon.py` sends QEMU monitor commands (screendump, device add).
- `tools/ocr.ps1` + `tools/click.py` read the installer GUI back as text
  (Windows OCR) and click labels by name through sway IPC.
- `install/install1.sh` copies the live rootfs onto a target disk.
- `install/install2.sh` sets fstab + BIOS GRUB on the target.

## Status

- Live medium boots under QEMU/TCG; the GUI installer's key page is
  locally-signed and is bypassed by installing the shim first.
- Hand install onto a virtio target disk is the working road; the official
  installer is driven through its GUI for reference.
