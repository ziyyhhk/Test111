#!/usr/bin/env python3
"""List a directory inside an ISO9660 image: list_iso.py image.iso /boot/syslinux"""
import sys

from iso_file import entries, find, read_record, sector


def dir_lba(data, path):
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
    return lba, size


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as f:
        data = f.read()
    lba, size = dir_lba(data, sys.argv[2])
    for e in entries(data, lba, size):
        print(("D" if e["flags"] & 2 else "F"), e["name"].decode("latin-1"), e["size"])
