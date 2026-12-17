LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_SRC_FILES := trustonic_keymaster_launcher.c
LOCAL_MODULE := trustonic_keymaster_launcher
LOCAL_MODULE_TAGS := optional
LOCAL_FORCE_STATIC_EXECUTABLE := true
LOCAL_STATIC_LIBRARIES := libc
LOCAL_CFLAGS := -Wall -Werror
include $(BUILD_EXECUTABLE)
