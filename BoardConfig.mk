# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 ALBINsRAJ2025
# BoardConfig.mk - Infinix Note 11 (X663)

DEVICE_PATH := device/infinix/X663

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := cortex-a75
TARGET_CPU_VARIANT_RUNTIME := cortex-a75

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a55
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

TARGET_SUPPORTS_64_BIT_APPS := true
TARGET_USES_64_BIT_BINDER := true

# Platform
TARGET_BOARD_PLATFORM := mt6768
TARGET_BOOTLOADER_BOARD_NAME := Infinix-X663
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := 2099-12-31
BOOT_SECURITY_PATCH := 2099-12-31

# Display
TARGET_SCREEN_DENSITY := 480
TARGET_RECOVERY_PIXEL_FORMAT := RGBA_8888

# Boot header (v3 has no base/page-size fields in the header)
BOARD_BOOT_HEADER_VERSION := 3
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 androidboot.hardware=mt6768 \
    androidboot.init_fatal_reboot_target=recovery

# Recovery ramdisk
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432

BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/kernel/dtb
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

BOARD_MKBOOTIMG_ARGS += --header_version 3

# DTBO
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/kernel/dtbo.img
BOARD_DTBOIMG_PARTITION_SIZE := 8388608

# Kernel
TARGET_KERNEL_VERSION := 4.19
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/kernel/Image.gz

# Partitions
TARGET_COPY_OUT_VENDOR := vendor

BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_FLASH_BLOCK_SIZE := 131072

BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_DUP_RULES := true

# Dynamic partitions
BOARD_SUPER_PARTITION_SIZE := 7755374592
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 7753277440
BOARD_MAIN_PARTITION_LIST := \
    system \
    system_ext \
    product \
    vendor

BOARD_USES_METADATA_PARTITION := true

# Virtual A/B
AB_OTA_UPDATER := true

AB_OTA_PARTITIONS := \
    boot \
    dtbo \
    vbmeta \
    product \
    system \
    system_ext \
    vbmeta_system \
    vbmeta_vendor \
    vendor

# Verified boot
BOARD_AVB_ENABLE := false

# Recovery
# Set X663_RECOVERY_DEBUG_TOOLS=1 to include vim, htop and powertop.
X663_RECOVERY_DEBUG_TOOLS ?= 0
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/recovery.fstab
BOARD_RECOVERY_IMAGE_PREPARE := $(DEVICE_PATH)/scripts/prepare-recovery.sh \
    $(TARGET_RECOVERY_ROOT_OUT) $(TARGET_VENDOR_RAMDISK_OUT) \
    $(TARGET_OUT_SYSTEM_EXT) $(X663_RECOVERY_DEBUG_TOOLS)
TARGET_OTA_ASSERT_DEVICE := Infinix-X663,X663,X663-GL,x663_h6915
RECOVERY_SDCARD_ON_DATA := true
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_CRYPTO_FS_TYPE := f2fs
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_SYSFS_VIBRATOR := true
TW_NO_HAPTICS := true
TW_CUSTOM_BATTERY_PATH := "/sys/class/power_supply/battery"
TW_DEFAULT_BRIGHTNESS := 128
TW_SECONDARY_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/max_brightness"
TW_USE_MODEL_HARDWARE_ID_FOR_DEVICE_ID := true
TW_DEFAULT_LANGUAGE := en
TW_EXCLUDE_TWRPAPP := true
TW_INCLUDE_REPACKTOOLS := true
TWRP_EVENT_LOGGING := true
TW_NEVER_UNMOUNT_SYSTEM := true

# Recovery SELinux policy
BOARD_VENDOR_SEPOLICY_DIRS := $(DEVICE_PATH)/sepolicy_recovery

# TWRP
# Recovery logging
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true

# Backlight
TW_NO_SCREEN_BLANK := true
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS := 255

TW_THEME := portrait_hdpi
TW_DEVICE_VERSION := x663-20261216
TW_INCLUDE_NTFS_3G := true
TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_FB2PNG := true
TW_ENABLE_ALL_PARTITION_TOOLS := true
TW_RECOVERY_ADDITIONAL_RELINK_BINARY_FILES += \
    $(TARGET_OUT_EXECUTABLES)/trustonic_keymaster_launcher

ifeq ($(X663_RECOVERY_DEBUG_TOOLS),1)
TW_RECOVERY_ADDITIONAL_RELINK_BINARY_FILES += \
    $(TARGET_OUT_SYSTEM_EXT_EXECUTABLES)/htop \
    $(TARGET_OUT_SYSTEM_EXT_EXECUTABLES)/vim \
    $(TARGET_OUT_OPTIONAL_EXECUTABLES)/powertop
endif

TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster4.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster41.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libsysutils.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/logshim.so

TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"

# Fail the build if the platform patches did not apply (vendorsetup.sh runs
# apply.sh in a child process and cannot stop lunch).
ifneq ($(shell grep -q -e --active_slot bootable/recovery/twrpinstall/installcommand.cpp 2>/dev/null && echo yes),yes)
$(error X663: recovery active-slot patch missing, run $(DEVICE_PATH)/patches/apply.sh)
endif
ifneq ($(shell grep -q -e SetActiveSlotMode system/update_engine/aosp/sideload_main.cc 2>/dev/null && echo yes),yes)
$(error X663: update_engine active-slot patch missing, run $(DEVICE_PATH)/patches/apply.sh)
endif
ifneq ($(shell grep -q -e 'snapshot_->CancelUpdate' system/update_engine/aosp/dynamic_partition_control_android.cc 2>/dev/null && echo yes),yes)
$(error X663: update_engine stale-snapshot patch missing, run $(DEVICE_PATH)/patches/apply.sh)
endif
