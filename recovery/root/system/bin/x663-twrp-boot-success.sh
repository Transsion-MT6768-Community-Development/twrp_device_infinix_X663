#!/system/bin/sh
# Clear the redirector's TWRP boot-attempt counter once TWRP has started and
# /metadata is mounted.

COUNTER=/metadata/x663-twrp-attempts
i=0
while [ "$i" -lt 30 ]; do
    if [ -e "$COUNTER" ]; then
        rm -f "$COUNTER" 2>/dev/null
        if [ ! -e "$COUNTER" ]; then
            echo "x663: cleared $COUNTER" > /dev/kmsg 2>/dev/null
            exit 0
        fi
    elif grep -q ' /metadata ' /proc/mounts 2>/dev/null; then
        exit 0
    fi
    i=$((i + 1))
    sleep 1
done
exit 0
