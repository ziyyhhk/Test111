#!/usr/bin/env python3
"""Dump the El Torito boot records of an ISO9660 image."""
import struct
import sys


def main(path):
    with open(path, "rb") as f:
        data = f.read()
    print("file:", path, len(data), "bytes")
    # find the boot record volume descriptor (type 0) in the 2048-byte sectors
    off = 16 * 2048
    while True:
        sec = data[off:off + 2048]
        vtype = sec[0]
        if vtype == 0:
            cat_lba = struct.unpack("<I", sec[0x47:0x4B])[0]
            print("boot record at sector", off // 2048, "catalog LBA", cat_lba)
            break
        if vtype == 255:
            print("no boot record found")
            return
        off += 2048
    cat = data[cat_lba * 2048: cat_lba * 2048 + 64]
    val = cat[:32]
    init = cat[32:64]
    print("validation: %02x %s  platform=%d  id=%s" % (
        val[0], val[1:5].decode("latin-1"), struct.unpack("<H", val[0x1E:0x20])[0], val[4:30].rstrip(b"\x00")))
    (bootable, media, seg, scount, lba) = struct.unpack("<BBHHI", init[0:10])
    print("entry: bootable=%d media=0x%02x load_seg=0x%04x sectors=%d load_lba=%d" % (
        bootable, media, seg, scount, lba))
    print("entry bytes:", init[:10].hex())
    # is there an EFI entry after?
    efi = data[cat_lba * 2048 + 64: cat_lba * 2048 + 96]
    print("next32:", efi[:10].hex())
    # isohybrid signature check
    print("mbr magic:", data[510:512].hex(), "party at 462:", struct.unpack("<I", data[462:466])[0])


if __name__ == "__main__":
    main(sys.argv[1])
