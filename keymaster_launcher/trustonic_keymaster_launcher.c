/*
 * Copyright (C) 2026 ALBINsRAJ2025
 * SPDX-License-Identifier: Apache-2.0
 */

/* Enter /system so the stock keymaster registry paths resolve. */

#include <stddef.h>
#include <unistd.h>

int main(void) {
    static const char path[] =
        "/system/bin/hw/android.hardware.keymaster@4.1-service.trustonic";
    static char *const argv[] = {
        (char *)"android.hardware.keymaster@4.1-service.trustonic",
        NULL,
    };

    if (chdir("/system") != 0) return 1;
    execv(path, argv);
    return 1;
}
