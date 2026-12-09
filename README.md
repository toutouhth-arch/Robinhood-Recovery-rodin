# Robinhood Recovery — POCO X7 Pro (rodin)

TWRP-based recovery for **Xiaomi rodin** (POCO X7 Pro / Redmi Turbo 4, MediaTek MT6899).

**Maintainer:** [@dv_Achraf](https://t.me/dv_Achraf)

## Layout

rodin has no `recovery` partition. The recovery ramdisk is packed inside **`vendor_boot`** (64 MiB, header v4); the GKI kernel stays in `boot`.

## Status

| Part | Status |
|---|---|
| Device tree | ✅ written |
| Firmware extraction | ⏳ needs stock HyperOS fastboot ROM |
| Boot / ADB | ⏳ untested |
| Touch | ⏳ untested |
| FBE decryption | ⏳ untested |

## Build

1. `device/xiaomi/rodin/tools/extract-firmware.sh <fastboot-rom/images>`
2. Push, then run **Actions → Build Robinhood Recovery (rodin)**.

## Flash

```
fastboot flash vendor_boot_a vendor_boot.img
fastboot reboot recovery
```

Always keep `prebuilt/vendor_boot_stock.img` to go back:

```
fastboot flash vendor_boot_a prebuilt/vendor_boot_stock.img
```

⚠️ Bootloader must be unlocked. Never flash `vendor_boot_ab`.

## License

Device tree: Apache-2.0. Built on TWRP / AOSP, which keep their own licenses.
