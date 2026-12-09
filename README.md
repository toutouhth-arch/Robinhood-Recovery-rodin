# Robinhood Recovery — POCO X7 Pro (rodin)

TWRP 12.1-based recovery for **Xiaomi rodin** (POCO X7 Pro / Redmi Turbo 4, MediaTek MT6899).

**Maintainer:** [@dv_Achraf](https://t.me/dv_Achraf)

## How it works

rodin has no `recovery` partition. The recovery ramdisk lives inside **`vendor_boot`** (64 MiB, header v4); the GKI kernel stays in `boot`.

The build keeps the stock `vendor_boot` (header, dtb, platform ramdisk with kernel modules, bootconfig) and swaps only the `recovery` ramdisk fragment for the Robinhood Recovery ramdisk (`tools/repack-vendor-boot.py`).

- Base firmware: HyperOS **OS3.0.300.0.WOJMIXM** (kernel 6.6.89 GKI)
- Touch: Xiaomi THP (`xiaomi_touch` + goodix/focaltech drivers + `touchfeature` HAL)
- Decryption: FBE v2 through MiTEE (KeyMint 3, Gatekeeper) + NXP eSE Weaver

## Status

| Part | Status |
|---|---|
| Device tree | ✅ |
| Stock blobs / modules | ✅ from OS3.0.300.0 |
| Boot / ADB / MTP | ⏳ untested |
| Touch | ⏳ untested |
| FBE decryption | ⏳ untested |

## Build

Actions → **Build Robinhood Recovery (rodin)** → Run workflow.

## Flash

```
fastboot flash vendor_boot_a Robinhood-Recovery-rodin.img
fastboot flash vendor_boot_b Robinhood-Recovery-rodin.img
fastboot reboot recovery
```

Back to stock (image is in every release):

```
fastboot flash vendor_boot_a vendor_boot_stock.img
fastboot flash vendor_boot_b vendor_boot_stock.img
```

⚠️ Bootloader must be unlocked. Never use `vendor_boot_ab`.

## License

Device tree: Apache-2.0. Built on TWRP / AOSP, which keep their own licenses. Files under `recovery/root/vendor`, `recovery/root/odm` and `prebuilt/` are Xiaomi / MediaTek binaries from stock firmware.
