# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 ALBINsRAJ2025
# device.mk - TWRP for Infinix Note 11 (X663)

LOCAL_PATH := device/infinix/X663

# No boot image: the boot partition keeps the Lineage boot.img and its
# static /init redirector; TWRP ships in vendor_boot only.
PRODUCT_BUILD_BOOT_IMAGE := false
PRODUCT_BUILD_DEBUG_VENDOR_BOOT_IMAGE := false

# Dynamic partitions (super) - map/unmap only, nothing to build
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

# A/B slot control passthrough HAL
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-impl-x663
