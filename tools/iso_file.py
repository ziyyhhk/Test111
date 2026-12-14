#!/usr/bin/env python3
"""Extract a file from an ISO9660 image by path (e.g. /boot/syslinux/isolinux.cfg)."""
import struct
import sys


def sector(data, n):
    return data[n * 2048:(n + 1) * 2048]


def read_record(rec):
    length = rec[0]
    if length == 0:
        return None
    ext_attr, lba_le, size_le = rec[1], rec[2:10], rec[10:18]
    lba = struct.unpack("<I", lba_le[:4])[0]
    size = struct.unpack("<I", size_le[:4])[0]
    flags = rec[25]
    name_len = rec[32]
    name = rec[33:33 + name_len]
    return {"lba": lba, "size": size, "flags": flags, "name": name, "length": length}


def entries(data, lba, size):
    out = []
    pos = lba * 2048
    end = pos + size
    while pos < end:
        rec = data[pos:end]
        r = read_record(rec)
        if r is None:
            # advance to next sector boundary
            pos = (pos // 2048 + 1) * 2048
            continue
        pos += r["length"]
        if r["name"] in (b"\x00", b"\x01"):
            continue
        out.append(r)
    return out


def find(data, path):
    lba, size = 16, 0
    pvd = sector(data, 16)
    root = read_record(pvd[156:])
    lba, size = root["lba"], root["size"]
    for part in path.strip("/").split("/"):
        for e in entries(data, lba, size):
            if e["name"].decode("latin-1").split(";")[0].upper() == part.upper():
                lba, size = e["lba"], e["size"]
                break
        else:
            raise SystemExit("not found: " + part)
    return data[lba * 2048: lba * 2048 + size]


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as f:
        data = f.read()
    content = find(data, sys.argv[2])
    sys.stdout.buffer.write(content)
