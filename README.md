<p align="center">
  <img src="https://raw.githubusercontent.com/Transsion-MT6768-Community-Development/android_device_infinix_X663/crdroid-13/assets/banner.png" width="100%" alt="crDroid Banner"/>
</p>

# TWRP device tree — Infinix Note 11 (X663)

TWRP recovery device tree for the Infinix Note 11 / X663 (MediaTek MT6768 / Helio G88),
used alongside the crDroid Android 13 device tree on the `crdroid-13` branch.

## Device specifications

| | |
| --- | --- |
| **Model** | Infinix Note 11 (X663) |
| **SoC** | MediaTek MT6768 / Helio G88 (MT6769H), MT6769H platform |
| **Display** | 6.7" 1080×2400, 60 Hz, density 480 |
| **Stock baseline** | XOS 10.6.0, Android 12, `X663-H6915ABCEFGHIO-S-GL-230918V670` |
| **Kernel** | Prebuilt `kernel/Image.gz` shipped in this tree |
| **Recovery carrier** | Header-v3 `vendor_boot` image (64 MiB partition) |

## Branch and target

- Branch: `crdroid-13`
- Recovery base: TWRP 3.7.1 (Android 12.1 recovery tree), target ROM: crDroid Android 13
- Android 12 / LineageOS 19.1 is abandoned; do not build or test against it.

## Build

Clone into an Android 12.1 TWRP tree:

```bash
git clone https://github.com/Transsion-MT6768-Community-Development/twrp_device_infinix_X663 \
    -b crdroid-13 device/infinix/X663

source build/envsetup.sh
lunch twrp_X663-eng
mka vendorbootimage -j$(nproc --all)
```

The output is `out/target/product/X663/vendor_boot.img` (header v3). `vendorsetup.sh`
runs `patches/apply.sh` automatically when `build/envsetup.sh` is sourced; the platform
patches add active-slot install handling, stale snapshot cancellation, and build.prop
regeneration when build date/fingerprint changes.

## `vendor_boot` redirector and slot handling

The ROM ships a recovery-as-boot ramdisk with a freestanding C `/init` redirector. Normal
boot is selected with `androidboot.force_normal_boot=1` and executes Lineage's
`/system/bin/init`; TWRP boots through the redirector, which extracts this header-v3
`vendor_boot` ramdisk to `/twrp_root` and starts TWRP in a chroot.

Flash the TWRP `vendor_boot.img` to **both** slots after every TWRP build:

```bash
fastboot flash vendor_boot_a vendor_boot.img
fastboot flash vendor_boot_b vendor_boot.img
```

`vendor_boot` is intentionally excluded from `AB_OTA_PARTITIONS`, so ROM OTA payloads do
not overwrite the recovery carrier.

Three consecutive failed TWRP hand-offs store the attempt counter in
`/metadata/x663-twrp-attempts` and fall back to Lineage init. TWRP clears the counter from
`x663-twrp-boot-success.sh` once `/metadata` is mounted.

## Logs and diagnostics

`x663-recovery-logs.sh` collects TWRP and boot-debug logs under `/tmp/x663-logs/current`,
including `/metadata/x663-debug` exported to `/tmp/x663-logs/current/boot-debug`.
`x663-install-report.sh` writes an install diagnostic report.

## Notes

- `/persist` is mounted read/write for TWRP backup but marked `backup,canbewiped=0` so it
  cannot be wiped or flashed from the UI.
- Calibration partitions (`nvram`, `nvdata`, `nvcfg`, `protect1`, `protect2`, `proinfo`)
  are backup-only.
- The Trustonic TEE/mobicore services use the stock vendor payload and `/persist/...`
  SFS layout; `persist` contents are never reformatted automatically.
