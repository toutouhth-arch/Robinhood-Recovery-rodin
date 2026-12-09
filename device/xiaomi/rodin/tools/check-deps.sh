#!/usr/bin/env bash
# Robinhood Recovery - rodin
# Lists NEEDED libraries of every extracted blob that are not shipped yet.
# Maintainer: @dv_Achraf
set -euo pipefail
DT="$(cd "$(dirname "$0")/.." && pwd)"
P="$DT/proprietary"
have=$(find "$P" -name '*.so' -printf '%f\n' | sort -u)
find "$P" -type f \( -path '*/bin/*' -o -name '*.so' \) | while read -r f; do
    readelf -d "$f" 2>/dev/null | awk -F'[][]' '/NEEDED/{print $2}'
done | sort -u | while read -r lib; do
    grep -qx "$lib" <<<"$have" || echo "$lib"
done
