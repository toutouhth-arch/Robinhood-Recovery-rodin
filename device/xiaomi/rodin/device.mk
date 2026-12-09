#
# Robinhood Recovery - Xiaomi rodin
# Maintainer: @dv_Achraf
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/rodin

# A/B + Virtual A/B
ENABLE_VIRTUAL_AB := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=erofs \
    POSTINSTALL_OPTIONAL_system=true

# Boot control (AOSP libboot_control, same backend as the stock recovery)
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-impl \
    android.hardware.boot@1.2-impl.recovery \
    android.hardware.boot@1.2-service

PRODUCT_PACKAGES_DEBUG += \
    bootctl

# fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd

# rodin has no kernel in our tree (GKI in boot.img): force the recovery image build
PRODUCT_BUILD_RECOVERY_IMAGE := true

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# API level: TWRP 12.1 (Android 12) source
PRODUCT_SHIPPING_API_LEVEL := 31

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)
