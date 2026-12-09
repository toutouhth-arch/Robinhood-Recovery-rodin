#!/system/bin/sh
# Robinhood Recovery - rodin
# Loads touch + haptics drivers from /vendor/lib/modules (taken from stock vendor_dlkm).
# Everything else comes from the stock vendor_boot platform ramdisk.
# Maintainer: @dv_Achraf

MODDIR=/vendor/lib/modules
LOG=/tmp/rr-modules.log

echo "[rr] kernel: $(uname -r)" > "$LOG"

# order matters: scp -> xiaomi_touch -> panel touch ICs -> haptics
for mod in scp xiaomi_touch_rodin goodix_core_rodin focaltech_touch_rodin si_haptic; do
    if grep -q "^${mod} " /proc/modules; then
        echo "[rr] skip $mod (already loaded)" >> "$LOG"
    elif insmod "$MODDIR/$mod.ko" >>"$LOG" 2>&1; then
        echo "[rr] ok   $mod" >> "$LOG"
    else
        echo "[rr] fail $mod" >> "$LOG"
    fi
done

exit 0
