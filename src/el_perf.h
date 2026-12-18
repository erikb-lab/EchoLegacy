#ifndef EL_PERF_H
#define EL_PERF_H
/* Lightweight timing log for on-device profiling (armv6, iOS 4.1).
 * Appends to $HOME/Documents/EchoLegacy/perf.log, capped at ~200 KB. */
#include <stdio.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <sys/stat.h>
#include <pthread.h>

static inline double el_perf_now_ms(void) {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return (double)tv.tv_sec * 1000.0 + (double)tv.tv_usec / 1000.0;
}

static inline void el_perf_log(const char *fmt, ...) {
    static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
    const char *home = getenv("HOME");
    if (!home) return;
    char dir[512], path[544];
    snprintf(dir, sizeof(dir), "%s/Documents/EchoLegacy", home);
    snprintf(path, sizeof(path), "%s/perf.log", dir);
    pthread_mutex_lock(&lock);
    mkdir(dir, 0755);
    struct stat st;
    const char *mode = (stat(path, &st) == 0 && st.st_size > 200000) ? "w" : "a";
    FILE *f = fopen(path, mode);
    if (f) {
        struct timeval tv;
        gettimeofday(&tv, NULL);
        fprintf(f, "%ld.%03d ", (long)tv.tv_sec, (int)(tv.tv_usec / 1000));
        va_list ap;
        va_start(ap, fmt);
        vfprintf(f, fmt, ap);
        va_end(ap);
        fputc('\n', f);
        fclose(f);
    }
    pthread_mutex_unlock(&lock);
}
#endif
