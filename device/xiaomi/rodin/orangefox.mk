#
# Robinhood Recovery - rodin : OrangeFox build settings
# Only included by the OrangeFox workflow (appended to BoardConfig.mk at build time).
# Maintainer: @dv_Achraf
#

# Identity
OF_MAINTAINER := dv_Achraf
FOX_VARIANT := Robinhood
# OrangeFox sets the main version (R11.x) itself; this is our own build number
FOX_MAINTAINER_PATCH_VERSION := 1

# Device layout: A/B + Virtual A/B, recovery lives in vendor_boot
FOX_AB_DEVICE := 1
FOX_VIRTUAL_AB_DEVICE := 1
FOX_VENDOR_BOOT_RECOVERY := 1
OF_ENABLE_LPTOOLS := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1
OF_DONT_PATCH_ENCRYPTED_DEVICE := 1
OF_KEEP_DM_VERITY_FORCED_ENCRYPTION := 1
OF_NO_RELOAD_AFTER_DECRYPTION := 1
OF_FIX_DECRYPTION_ON_DATA_MEDIA := 1
OF_QUICK_BACKUP_LIST := /boot;/vendor_boot;/dtbo;

# Screen: 1220x2712, centered punch-hole
OF_SCREEN_H := 2712
OF_STATUS_H := 110
OF_STATUS_INDENT_LEFT := 48
OF_STATUS_INDENT_RIGHT := 48
OF_CLOCK_POS := 1
OF_ALLOW_DISABLE_NAVBAR := 0
OF_USE_GREEN_LED := 0
OF_FLASHLIGHT_ENABLE := 0

# Tools
FOX_USE_BASH_SHELL := 1
FOX_ASH_IS_BASH := 1
FOX_USE_TAR_BINARY := 1
FOX_USE_SED_BINARY := 1
FOX_USE_XZ_UTILS := 1
FOX_USE_NANO_EDITOR := 1
FOX_DELETE_AROMAFM := 1
OF_ENABLE_ALL_PARTITION_TOOLS := 1
