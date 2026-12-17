# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 ALBINsRAJ2025
# Android.mk - Infinix Note 11 (X663)

LOCAL_PATH := $(call my-dir)
BOARD_SEPOLICY_DIRS := $(filter-out bootable/recovery/sepolicy,$(BOARD_SEPOLICY_DIRS))

include $(call all-subdir-makefiles)
