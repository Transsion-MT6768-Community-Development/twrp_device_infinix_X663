#!/system/bin/sh
# Collect recovery logs on demand for adb pull.

OUT=/tmp/x663-logs/current

rm -rf "$OUT" 2>/dev/null
mkdir -p "$OUT/pstore" 2>/dev/null || exit 1

for f in /tmp/recovery.log /tmp/recovery.log.1; do
    [ -f "$f" ] && cp -f "$f" "$OUT/${f##*/}" 2>/dev/null
done

[ -e /dev/socket/logdr ] && [ -x /system/bin/logcat ] && \
    /system/bin/logcat -b all -d > "$OUT/logcat.txt" 2>&1

[ -f /tmp/x663-keystore2.log ] && cp -f /tmp/x663-keystore2.log "$OUT/keystore2-shim.txt" 2>/dev/null

dmesg > "$OUT/dmesg.txt" 2>&1
getprop > "$OUT/getprop.txt" 2>&1
cat /proc/cmdline > "$OUT/cmdline.txt" 2>&1
cat /proc/version > "$OUT/version.txt" 2>&1
cat /proc/mounts > "$OUT/mounts.txt" 2>&1
cat /proc/partitions > "$OUT/partitions.txt" 2>&1
cat /proc/uptime > "$OUT/uptime.txt" 2>&1
[ -r /proc/last_kmsg ] && cat /proc/last_kmsg > "$OUT/last_kmsg.txt" 2>&1
[ -r /proc/bootconfig ] && cat /proc/bootconfig > "$OUT/bootconfig.txt" 2>&1
df -k > "$OUT/df.txt" 2>&1
ps -A > "$OUT/ps.txt" 2>&1 || ps > "$OUT/ps.txt" 2>&1
[ -d /dev/block/by-name ] && ls -l /dev/block/by-name > "$OUT/block-by-name.txt" 2>&1
[ -d /dev/block/platform/bootdevice/by-name ] && \
    ls -l /dev/block/platform/bootdevice/by-name > "$OUT/platform-by-name.txt" 2>&1

for f in /sys/fs/pstore/*; do
    [ -f "$f" ] && cp -f "$f" "$OUT/pstore/${f##*/}" 2>/dev/null
done

export_boot_debug() {
    dst="$1"
    [ -d /metadata/x663-debug ] || return 0
    mkdir -p "$dst/boot-debug" 2>/dev/null || return 0
    for f in /metadata/x663-debug/history.txt /metadata/x663-debug/last_boot_id; do
        [ -f "$f" ] && cp -f "$f" "$dst/boot-debug/${f##*/}" 2>/dev/null
    done
    boot_id=$(cat /proc/sys/kernel/random/boot_id 2>/dev/null | tr -d ' \r\n')
    case "$boot_id" in
        ''|*[!0-9a-zA-Z_-]*) boot_id=unknown ;;
    esac
    if [ -d "/metadata/x663-debug/boots/$boot_id" ]; then
        mkdir -p "$dst/boot-debug/boots/$boot_id" 2>/dev/null
        for f in /metadata/x663-debug/boots/"$boot_id"/*; do
            [ -f "$f" ] && cp -f "$f" "$dst/boot-debug/boots/$boot_id/" 2>/dev/null
        done
        if [ -d /metadata/x663-debug/boots/"$boot_id"/pstore ]; then
            mkdir -p "$dst/boot-debug/boots/$boot_id/pstore" 2>/dev/null
            for f in /metadata/x663-debug/boots/"$boot_id"/pstore/*; do
                [ -f "$f" ] && cp -f "$f" "$dst/boot-debug/boots/$boot_id/pstore/" 2>/dev/null
            done
        fi
    fi
    prev_id=$(cat /metadata/x663-debug/last_boot_id 2>/dev/null | tr -d ' \r\n')
    if [ -n "$prev_id" ] && [ "$prev_id" != "$boot_id" ]; then
        case "$prev_id" in
            *[!0-9a-zA-Z_-]*) prev_id= ;;
        esac
        if [ -n "$prev_id" ] && [ -d "/metadata/x663-debug/boots/$prev_id/pstore" ]; then
            mkdir -p "$dst/boot-debug/boots/$prev_id/pstore" 2>/dev/null
            for f in /metadata/x663-debug/boots/"$prev_id"/pstore/*; do
                [ -f "$f" ] && cp -f "$f" "$dst/boot-debug/boots/$prev_id/pstore/" 2>/dev/null
            done
        fi
    fi
    find "$dst/boot-debug" -type d -exec chmod 0755 {} \; 2>/dev/null
    find "$dst/boot-debug" -type f -exec chmod 0644 {} \; 2>/dev/null
}

export_boot_debug "$OUT"

for f in "$OUT"/* "$OUT"/pstore/*; do
    [ -f "$f" ] || continue
    if [ ! -s "$f" ]; then
        rm -f "$f" 2>/dev/null
    else
        chmod 0644 "$f" 2>/dev/null
    fi
done

chmod 0755 "$OUT" "$OUT/pstore" 2>/dev/null

echo "x663 logs: $OUT"
