// SPDX-License-Identifier: Apache-2.0
// Copyright (C) 2026 ALBINsRAJ2025

#include <fcntl.h>
#include <stdarg.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define LOG_PATH "/tmp/x663-keystore2.log"

struct log_message {
    size_t struct_size;
    int buffer_id;
    int priority;
    const char *tag;
    const char *file;
    unsigned int line;
    const char *message;
};

static int log_fd = -1;

static void write_all(const char *buf, size_t len) {
    if (len == 0) return;
    write(STDERR_FILENO, buf, len);
    if (log_fd >= 0) {
        write(log_fd, buf, len);
    }
}

__attribute__((constructor))
static void logshim_init(void) {
    static const char marker[] = "[I] logshim: preload active\n";

    log_fd = open(LOG_PATH, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0644);
    write_all(marker, sizeof(marker) - 1);
}

__attribute__((destructor))
static void logshim_fini(void) {
    if (log_fd >= 0) {
        close(log_fd);
        log_fd = -1;
    }
}

static void put(const char *s) {
    if (!s) s = "(null)";
    write_all(s, strlen(s));
}

static void put_uint(unsigned int v) {
    char rev[16];
    char out[16];
    int n = 0;
    int i;

    if (v == 0) {
        write_all("0", 1);
        return;
    }
    while (v > 0) {
        rev[n++] = (char)('0' + (v % 10));
        v /= 10;
    }
    for (i = 0; i < n; i++) {
        out[i] = rev[n - 1 - i];
    }
    write_all(out, (size_t)n);
}

static void emit_prefix(int prio, const char *tag) {
    char p = (char)('0' + (prio & 15));

    write_all("[", 1);
    write_all(&p, 1);
    write_all("] ", 2);
    put(tag ? tag : "");
    write_all(": ", 2);
}

static void emit(int prio, const char *tag, const char *text) {
    emit_prefix(prio, tag);
    put(text);
    write_all("\n", 1);
}

int __android_log_write(int prio, const char *tag, const char *text) {
    emit(prio, tag, text);
    return 1;
}

int __android_log_buf_write(int bufID, int prio, const char *tag, const char *text) {
    (void)bufID;
    emit(prio, tag, text);
    return 1;
}

int __android_log_vprint(int prio, const char *tag, const char *fmt, va_list ap) {
    char b[2048];

    vsnprintf(b, sizeof(b), fmt, ap);
    emit(prio, tag, b);
    return 1;
}

int __android_log_print(int prio, const char *tag, const char *fmt, ...) {
    char b[2048];
    va_list ap;

    va_start(ap, fmt);
    vsnprintf(b, sizeof(b), fmt, ap);
    va_end(ap);
    emit(prio, tag, b);
    return 1;
}

int __android_log_buf_print(int bufID, int prio, const char *tag, const char *fmt, ...) {
    char b[2048];
    va_list ap;

    (void)bufID;
    va_start(ap, fmt);
    vsnprintf(b, sizeof(b), fmt, ap);
    va_end(ap);
    emit(prio, tag, b);
    return 1;
}

void __android_log_write_log_message(struct log_message *m) {
    if (!m) return;
    emit_prefix(m->priority, m->tag);
    if (m->file && m->file[0]) {
        put(m->file);
        write_all(":", 1);
        put_uint(m->line);
        write_all(": ", 2);
    }
    put(m->message);
    write_all("\n", 1);
}
