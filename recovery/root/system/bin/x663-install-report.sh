#!/system/bin/sh
# Capture the before/after state of an A/B install for boot-loop diagnosis.
# Run from TWRP's terminal after an install.

D=/tmp/x663-install
rm -rf "$D" 2>/dev/null
mkdir -p "$D" || exit 1

if command -v lpdump >/dev/null 2>&1; then
    lpdump /dev/block/by-name/super > "$D/lpdump.txt" 2>&1
fi
if command -v blkid >/dev/null 2>&1; then
    blkid /dev/block/mapper/* > "$D/blkid.txt" 2>&1
fi
cat /proc/cmdline > "$D/cmdline.txt" 2>&1
cat /proc/partitions > "$D/partitions.txt" 2>&1
getprop > "$D/getprop.txt" 2>&1
dd if=/dev/block/by-name/misc bs=4096 count=64 2>/dev/null | strings > "$D/misc.txt"
if [ -f /metadata/x663-twrp-attempts ]; then
    cp -f /metadata/x663-twrp-attempts "$D/twrp-attempts.txt" 2>/dev/null
fi
if [ -d /metadata/x663-logs/current ]; then
    cp -f /metadata/x663-logs/current/* "$D"/ 2>/dev/null
fi
if [ -d /tmp/x663-logs/current ]; then
    cp -f /tmp/x663-logs/current/* "$D"/ 2>/dev/null
fi

for f in "$D"/*; do
    [ -f "$f" ] && chmod 0644 "$f" 2>/dev/null
done

echo "report written to $D"
ls -l "$D"
