#!/usr/bin/env python3
# Robinhood Recovery - rodin
# Maintainer: @dv_Achraf
#
# Builds the final flashable vendor_boot for rodin:
#   stock vendor_boot (header, dtb, platform ramdisk, bootconfig)
#   + the Robinhood recovery ramdisk, given as one of:
#       - a vendor_boot image with a "recovery" fragment
#       - a recovery.img (boot header v3/v4) -> its ramdisk is used
#       - a raw lz4 ramdisk (ramdisk-recovery.img)
#
# usage: repack-vendor-boot.py <stock_vendor_boot.img> <twrp image or ramdisk> <out.img>
#        repack-vendor-boot.py --info <vendor_boot.img>

import struct
import sys

PART_SIZE = 64 * 1024 * 1024          # vendor_boot partition size
RAMDISK_LIMIT = 62 * 1024 * 1024      # bigger total ramdisk -> reboot after logo
ENTRY_SIZE = 108                      # vendor_ramdisk_table_entry_v4


def align(x, page):
    return (x + page - 1) // page * page


def parse(path):
    d = open(path, "rb").read()
    if d[:8] != b"VNDRBOOT":
        sys.exit(f"{path}: not a vendor_boot image")
    ver, page = struct.unpack_from("<II", d, 8)
    if ver != 4:
        sys.exit(f"{path}: header v{ver}, need v4")
    vr_size, = struct.unpack_from("<I", d, 24)
    hdr_size, dtb_size = struct.unpack_from("<II", d, 2096)
    t_size, t_num, t_esz, bc_size = struct.unpack_from("<4I", d, 2112)
    if t_esz != ENTRY_SIZE:
        sys.exit(f"{path}: unexpected table entry size {t_esz}")
    o_vr = align(hdr_size, page)
    o_dtb = o_vr + align(vr_size, page)
    o_tab = o_dtb + align(dtb_size, page)
    o_bc = o_tab + align(t_size, page)
    frags = []
    for i in range(t_num):
        e = d[o_tab + i * t_esz:o_tab + (i + 1) * t_esz]
        size, off, typ = struct.unpack_from("<III", e, 0)
        name = e[12:44].split(b"\0")[0].decode()
        frags.append({"entry": bytearray(e), "name": name, "type": typ,
                      "data": d[o_vr + off:o_vr + off + size]})
    return {"raw": d, "page": page, "hdr_size": hdr_size,
            "dtb": d[o_dtb:o_dtb + dtb_size], "bootconfig": d[o_bc:o_bc + bc_size],
            "frags": frags}


def info(path):
    v = parse(path)
    total = sum(len(f["data"]) for f in v["frags"])
    print(f"{path}: page={v['page']} dtb={len(v['dtb'])} bootconfig={len(v['bootconfig'])}")
    for f in v["frags"]:
        print(f"  [{f['type']}] {f['name'] or '(platform)':10s} {len(f['data']):>10d} bytes")
    print(f"  ramdisk total {total} bytes ({total / 1048576:.1f} MiB)")
    return v


def recovery_ramdisk(path):
    d = open(path, "rb").read()
    if d[:8] == b"VNDRBOOT":
        rec = [f for f in parse(path)["frags"] if f["name"] == "recovery"]
        if not rec:
            sys.exit(f"{path}: no 'recovery' fragment")
        return rec[0]["data"]
    if d[:8] == b"ANDROID!":
        kernel_size, ramdisk_size = struct.unpack_from("<II", d, 8)
        header_version, = struct.unpack_from("<I", d, 40)
        if header_version < 3:
            sys.exit(f"{path}: boot header v{header_version}, need v3/v4")
        page = 4096
        off = page + align(kernel_size, page)
        print(f"{path}: recovery.img v{header_version}, ramdisk {ramdisk_size} bytes")
        return d[off:off + ramdisk_size]
    if d[:4] in (bytes.fromhex("02214c18"), bytes.fromhex("04224d18")):
        print(f"{path}: raw lz4 ramdisk, {len(d)} bytes")
        return d
    sys.exit(f"{path}: unknown format (magic {d[:8].hex()})")


def build(stock_path, twrp_path, out_path):
    stock = parse(stock_path)
    new_rec = recovery_ramdisk(twrp_path)
    if new_rec[:4] != bytes.fromhex("02214c18"):
        print("warning: recovery ramdisk is not lz4-legacy like the stock one")

    page = stock["page"]
    frags = []
    for f in stock["frags"]:
        data = new_rec if f["name"] == "recovery" else f["data"]
        frags.append((f["entry"], data))
    if not any(f["name"] == "recovery" for f in stock["frags"]):
        sys.exit("stock vendor_boot has no 'recovery' fragment")

    ramdisk = b""
    table = b""
    for entry, data in frags:
        e = bytearray(entry)
        struct.pack_into("<II", e, 0, len(data), len(ramdisk))
        table += bytes(e)
        ramdisk += data

    if len(ramdisk) > RAMDISK_LIMIT:
        sys.exit(f"ramdisk too big: {len(ramdisk)} > {RAMDISK_LIMIT}")

    hdr = bytearray(stock["raw"][:stock["hdr_size"]])
    struct.pack_into("<I", hdr, 24, len(ramdisk))                 # vendor_ramdisk_size
    struct.pack_into("<II", hdr, 2112, len(table), len(frags))    # table size / count

    def pad(b):
        return b + b"\0" * (align(len(b), page) - len(b))

    img = pad(bytes(hdr)) + pad(ramdisk) + pad(stock["dtb"]) + pad(table) + pad(stock["bootconfig"])
    if len(img) > PART_SIZE:
        sys.exit(f"image too big: {len(img)} > {PART_SIZE}")
    # no padding here: avbtool add_hash_footer pads to the partition size
    # and needs the free space at the end for the AVB footer
    open(out_path, "wb").write(img)
    info(out_path)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--info":
        info(sys.argv[2])
    elif len(sys.argv) == 4:
        build(*sys.argv[1:])
    else:
        sys.exit(__doc__ or "usage: repack-vendor-boot.py <stock> <twrp> <out>")
