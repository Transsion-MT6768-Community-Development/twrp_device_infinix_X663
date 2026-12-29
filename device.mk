# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 ALBINsRAJ2025
# device.mk - Infinix Note 11 (X663)

LOCAL_PATH := device/infinix/X663

PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_TARGET_VNDK_VERSION := 31

# Boot image
PRODUCT_BUILD_BOOT_IMAGE := false
PRODUCT_BUILD_DEBUG_VENDOR_BOOT_IMAGE := false

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

# Boot control HAL
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-impl-x663

# Recovery crash_dump helper
PRODUCT_PACKAGES += \
    crash_dump.recovery
