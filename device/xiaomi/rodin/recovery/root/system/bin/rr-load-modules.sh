#!/system/bin/sh
# Robinhood Recovery - rodin
# Loads the kernel modules listed in /lib/modules/modules.load.recovery
# Maintainer: @dv_Achraf

MODDIR=/lib/modules
LIST=$MODDIR/modules.load.recovery
LOG=/tmp/rr-modules.log

echo "[rr] kernel: $(uname -r)" > "$LOG"
[ -f "$LIST" ] || { echo "[rr] no $LIST" >> "$LOG"; exit 0; }

while read -r mod; do
    [ -z "$mod" ] && continue
    case "$mod" in \#*) continue ;; esac
    if insmod "$MODDIR/$mod" 2>>"$LOG"; then
        echo "[rr] ok   $mod" >> "$LOG"
    else
        echo "[rr] fail $mod" >> "$LOG"
    fi
done < "$LIST"

exit 0
