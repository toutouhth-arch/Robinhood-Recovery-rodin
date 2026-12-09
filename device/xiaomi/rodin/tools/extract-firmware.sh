#!/usr/bin/env bash
# Robinhood Recovery - rodin
# Pulls everything the recovery needs out of a stock HyperOS fastboot ROM.
# Maintainer: @dv_Achraf
#
# Usage: tools/extract-firmware.sh <fastboot-rom-images-dir>
#   needs: lpunpack, unpack_bootimg (from AOSP mkbootimg), fsck.erofs or erofs-utils' extract.erofs, lz4, cpio
set -euo pipefail

IMG="${1:?usage: $0 <images dir>}"
DT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
OUT_PROP="$DT/proprietary"
OUT_MOD="$DT/recovery/root/lib/modules"
mkdir -p "$OUT_PROP" "$OUT_MOD" "$DT/prebuilt"

log(){ echo "[rr] $*"; }

# 1) keep stock images for backup / reference
for p in vendor_boot boot init_boot dtbo vbmeta; do
    [ -f "$IMG/$p.img" ] && cp "$IMG/$p.img" "$DT/prebuilt/${p}_stock.img" && log "saved $p"
done

# 2) unpack super -> vendor / odm / vendor_dlkm
if [ -f "$IMG/super.img" ]; then
    simg2img "$IMG/super.img" "$WORK/super.raw" 2>/dev/null || cp "$IMG/super.img" "$WORK/super.raw"
    lpunpack "$WORK/super.raw" "$WORK/parts"
else
    mkdir -p "$WORK/parts"; cp "$IMG"/{vendor,odm,vendor_dlkm}*.img "$WORK/parts/" 2>/dev/null || true
fi
for p in vendor odm vendor_dlkm; do
    f=$(ls "$WORK/parts/${p}_a.img" "$WORK/parts/${p}.img" 2>/dev/null | head -1) || true
    [ -n "${f:-}" ] || { log "missing $p"; continue; }
    mkdir -p "$WORK/$p"
    fsck.erofs --extract="$WORK/$p" "$f" >/dev/null 2>&1 || extract.erofs -i "$f" -x -o "$WORK/$p"
    log "extracted $p"
done

# 3) vendor_boot ramdisk -> kernel modules for recovery
unpack_bootimg --boot_img "$IMG/vendor_boot.img" --out "$WORK/vb" >/dev/null
mkdir -p "$WORK/vbr"
for r in "$WORK"/vb/vendor_ramdisk*; do
    (cd "$WORK/vbr" && lz4 -dc "$r" 2>/dev/null | cpio -idm 2>/dev/null) || true
done
cp "$WORK"/vb/dtb "$DT/prebuilt/dtb.img" 2>/dev/null || true
MODSRC=$(find "$WORK/vbr/lib/modules" -maxdepth 2 -name modules.load -printf '%h\n' | head -1)
cp "$MODSRC"/*.ko "$MODSRC"/modules.{dep,alias,softdep} "$OUT_MOD/" 2>/dev/null || true
cp "$MODSRC/modules.load.recovery" "$OUT_MOD/" 2>/dev/null \
    || cp "$MODSRC/modules.load" "$OUT_MOD/modules.load.recovery"
log "modules: $(ls "$OUT_MOD"/*.ko | wc -l)"

# 4) recovery blobs: TEE / KeyMint / Weaver / Gatekeeper + touch
copy(){ # <partition> <glob relative to partition root>
    local part=$1 pat=$2
    (cd "$WORK/$part" && find . -path "./$pat" -type f) | while read -r f; do
        mkdir -p "$OUT_PROP/$part/$(dirname "$f")"
        cp "$WORK/$part/$f" "$OUT_PROP/$part/$f"
        echo "  $part/${f#./}"
    done
}
log "TEE / crypto blobs:"
copy vendor 'bin/tee-supplicant'
copy vendor 'bin/hw/*keymint*'
copy vendor 'bin/hw/*weaver*'
copy vendor 'bin/hw/*gatekeeper*'
copy vendor 'lib64/libteecli*.so'
copy vendor 'lib64/libtrusty*.so'
copy vendor 'lib64/*weaver*.so'
copy vendor 'lib64/*keymint*.so'
copy vendor 'lib64/*secure_element*.so'
copy vendor 'lib64/libmigpese*.so'
copy vendor 'etc/init/*keymint*.rc'
copy vendor 'etc/init/*weaver*.rc'
copy vendor 'etc/vintf/manifest/*keymint*.xml'
log "touch blobs:"
copy odm 'bin/hw/vendor.xiaomi.hw.touchfeature*'
copy odm 'lib64/libtouch*.so'
copy odm 'firmware/*thp*'
copy odm 'etc/init/*touchfeature*.rc'

log "done. Next: tools/check-deps.sh to list missing shared libraries."
