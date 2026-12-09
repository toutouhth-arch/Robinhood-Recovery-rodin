#
# Robinhood Recovery - Xiaomi rodin (POCO X7 Pro / Redmi Turbo 4)
# Maintainer: @dv_Achraf
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/rodin

# ---- Architecture -----------------------------------------------------------
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a720

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic

# ---- Platform (MediaTek Dimensity 8400 Ultra) -------------------------------
TARGET_BOARD_PLATFORM := mt6899
TARGET_BOOTLOADER_BOARD_NAME := rodin
TARGET_NO_BOOTLOADER := true
TARGET_USES_UEFI := true

# ---- Kernel: GKI lives in boot.img, we only ship a ramdisk -----------------
TARGET_NO_KERNEL := true
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_RAMDISK_USE_LZ4 := true
BOARD_BOOT_HEADER_VERSION := 4
BOARD_VENDOR_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x3fff8000
BOARD_RAMDISK_OFFSET := 0x26f08000
BOARD_KERNEL_TAGS_OFFSET := 0x07c88000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 kasan=off rcupdate.rcu_expedited=1 rcutree.enable_rcu_lazy bootconfig
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_VENDOR_BOOT_HEADER_VERSION) \
    --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)

# ---- Recovery ramdisk ---------------------------------------------------------
# rodin has no recovery partition: we build a normal recovery ramdisk and
# tools/repack-vendor-boot.py puts it into the stock vendor_boot "recovery" fragment.
# The partition size below is only for the build system.
TARGET_NO_RECOVERY := false
BOARD_USES_RECOVERY_AS_BOOT := false
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 104857600

# ---- Partitions -------------------------------------------------------------
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_USES_METADATA_PARTITION := true
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_USE_EROFS := true

# Real /vendor and /odm dirs in the recovery ramdisk (MiTEE + touch blobs live there).
# Without these the build turns root/vendor into a symlink to /system/vendor.
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_ODM := odm

# Dynamic partitions (TODO: confirm sizes from the firmware's lpdump)
BOARD_SUPER_PARTITION_SIZE := 11811160064
BOARD_SUPER_PARTITION_GROUPS := xiaomi_dynamic_partitions
BOARD_XIAOMI_DYNAMIC_PARTITIONS_SIZE := 11806965760
# system_dlkm / mi_ext are mounted from the fstab; the A12 build system doesn't know them
BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    system system_ext product vendor vendor_dlkm odm odm_dlkm

# ---- A/B --------------------------------------------------------------------
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := \
    boot init_boot vendor_boot dtbo vbmeta vbmeta_system vbmeta_vendor \
    system system_ext product vendor vendor_dlkm odm odm_dlkm

# ---- AVB --------------------------------------------------------------------
BOARD_AVB_ENABLE := true

# ---- Recovery ---------------------------------------------------------------
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab
RECOVERY_SDCARD_ON_DATA := true

# ---- Crypto (FBE v2 + metadata, MTK TEE + eSE weaver) -----------------------
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_FBE := true
# stock fstab has no metadata_encryption, only FBE v2 (aes-256-xts / aes-256-hctr2)
TW_USE_FSCRYPT_POLICY := 2
BOARD_USES_MTK_HARDWARE := true
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)

# ---- TWRP configuration -----------------------------------------------------
TW_THEME := portrait_hdpi
TARGET_SCREEN_WIDTH := 1220
TARGET_SCREEN_HEIGHT := 2712
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 900
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_STATUS_ICONS_ALIGN := center
TW_CUSTOM_CPU_POS := 50
TW_CUSTOM_CLOCK_POS := 300
TW_CUSTOM_BATTERY_POS := 790

TW_DEVICE_VERSION := Robinhood-by-dv_Achraf
TW_EXTRA_LANGUAGES := true
TW_DEFAULT_LANGUAGE := en
TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LPTOOLS := true
TW_INCLUDE_LIBRESETPROP := true
TW_FRAMERATE := 120
TW_USE_TOOLBOX := true
TW_EXCLUDE_APEX := true
TW_HAS_MTP := true
TW_NO_SCREEN_BLANK := true
TW_BACKUP_EXCLUSIONS := /data/fonts
TW_EXCLUDE_DEFAULT_USB_INIT := false
TW_MTP_DEVICE := /dev/mtp_usb
TARGET_USES_LOGD := true
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_MKE2FS := true
TW_BATTERY_SYSFS_WAIT_SECONDS := 6
