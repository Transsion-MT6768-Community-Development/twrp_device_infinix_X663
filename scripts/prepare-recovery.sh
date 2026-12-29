#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 ALBINsRAJ2025
# Prepare the X663 TWRP recovery ramdisk before packing.
set -euo pipefail

if [ "$#" -lt 3 ] || [ "$#" -gt 4 ]; then
    echo "usage: $0 <recovery-root> <vendor-ramdisk-out> <system-ext-out> [debug-tools]" >&2
    exit 2
fi

ROOT="$1"
VENDOR_RAMDISK="$2"
SYSTEM_EXT="$3"
DEBUG_TOOLS="${4:-${X663_RECOVERY_DEBUG_TOOLS:-0}}"

mkdir -p "$VENDOR_RAMDISK" "$ROOT"

# Properties: replace, never append, so repeated builds stay identical.
PROP="$ROOT/prop.default"
touch "$PROP"
for kv in ro.vndk.version=31 ro.adb.secure=0 persist.sys.usb.config=adb; do
    key="${kv%%=*}"
    sed -i "/^${key}=/d" "$PROP"
    printf '%s\n' "$kv" >> "$PROP"
done

# Keep debug tools (vim/htop/powertop) opt-in so they do not bloat the ramdisk.
if [ "$DEBUG_TOOLS" = "1" ]; then
    rm -rf "$ROOT/system/system_ext/usr/share/vim"
    mkdir -p "$ROOT/system/system_ext/etc" "$ROOT/system/system_ext/usr/share"
    cp -f "$SYSTEM_EXT/etc/vimrc" "$ROOT/system/system_ext/etc/vimrc"
    cp -rf "$SYSTEM_EXT/usr/share/vim" "$ROOT/system/system_ext/usr/share/vim"
else
    rm -rf "$ROOT/system/system_ext/usr/share/vim"
    rm -f "$ROOT/system/system_ext/etc/vimrc"
fi

# The prepare hook runs after the build generated the TWRP ramdisk manifests;
# refresh them with the same exclusions the Makefile uses.
cd "$ROOT"
find . | sed "s/.\///" | sed "/lib\/modules\//d" > ramdisk-files.txt
find -type f | sed "s/.\/ramdisk-files.sha256sum//" | sed "/lib\/modules/d" | sed "/prop.default/d" | xargs sha256sum > ramdisk-files.sha256sum
