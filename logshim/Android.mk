# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 ALBINsRAJ2025

LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_SRC_FILES := logshim.c
LOCAL_MODULE := logshim
LOCAL_MODULE_TAGS := optional
LOCAL_MULTILIB := 64
LOCAL_CFLAGS := -Wall -Werror
LOCAL_LDFLAGS := -Wl,--version-script=$(LOCAL_PATH)/logshim.map
LOCAL_SHARED_LIBRARIES := libc
include $(BUILD_SHARED_LIBRARY)
