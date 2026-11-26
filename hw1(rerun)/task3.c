#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <inttypes.h>
#include <string.h>
#include <pthread.h>
#include <stdatomic.h>
#include <time.h>
#include <sys/resource.h>
#include <unistd.h>
#include <signal.h>
#include <errno.h>

#include "benchmark.h"

#ifdef USE_PAUSE
#include <immintrin.h>
#define SPIN_HINT() _mm_pause()
#else
#define SPIN_HINT() ((void)0)
#endif

#define C_VAL       64
#define MAX_THREADS 256
#define FAIR_SCORE  1469598103934665603ULL

enum {
    TAS = 0,
    TTAS,
    BACKOFF,
    TICKET,
    MUTEX
};

static const char *lock_names[5] = {"tas", "ttas", "backoff", "ticket", "mutex"};
static int lock_id = -1;

_Alignas(64) static atomic_flag tas_flag = ATOMIC_FLAG_INIT;
_Alignas(64) static atomic_int ttas_flag = 0;
_Alignas(64) static atomic_int backoff_flag = 0;
_Alignas(64) static _Atomic uint64_t next_ticket = 0;
_Alignas(64) static _Atomic uint64_t now_serving = 0;
_Alignas(64) static pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;

static void take_lock(void) {
    switch (lock_id) {
        case TAS:
            while (atomic_flag_test_and_set_explicit(&tas_flag, memory_order_acquire)) {
                SPIN_HINT();
            }
            break;

        case TTAS:
            while (1) {
                while (atomic_load_explicit(&ttas_flag, memory_order_relaxed) == 1) {
                    SPIN_HINT();
                }
                if (atomic_exchange_explicit(&ttas_flag, 1, memory_order_acquire) == 0) {
                    break;
                }
            }
            break;

        case BACKOFF: {
            int delay = 16;
            while (1) {
                while (atomic_load_explicit(&backoff_flag, memory_order_relaxed) == 1) {
                    SPIN_HINT();
                }
                if (atomic_exchange_explicit(&backoff_flag, 1, memory_order_acquire) == 0) {
                    break;
                }
                for (int j = 0; j < delay; j++) {
                    SPIN_HINT();
                    __asm__ volatile("" ::: "memory");
                }
                if (delay < 1024) delay *= 2;
            }
            break;
        }

        case TICKET: {
            uint64_t my_ticket = atomic_fetch_add_explicit(
                &next_ticket, 1, memory_order_relaxed);
            while (atomic_load_explicit(&now_serving, memory_order_acquire) != my_ticket) {
                SPIN_HINT();
            }
            break;
        }

        case MUTEX:
            if (pthread_mutex_lock(&mutex) != 0) abort();
            break;
    }
}

static void release_lock(void) {
    switch (lock_id) {
        case TAS:
            atomic_flag_clear_explicit(&tas_flag, memory_order_release);
            break;
        case TTAS:
            atomic_store_explicit(&ttas_flag, 0, memory_order_release);
            break;
        case BACKOFF:
            atomic_store_explicit(&backoff_flag, 0, memory_order_release);
            break;
        case TICKET:
            atomic_fetch_add_explicit(&now_serving, 1, memory_order_release);
            break;
        case MUTEX:
            if (pthread_mutex_unlock(&mutex) != 0) abort();
            break;
    }
}

_Alignas(64) static shared_t S = {0};

typedef struct {
    int id;
    uint64_t ops;
    double end_time;
    double cpu_s;
    long switches;
    int usage_ok;
} worker_t;

static int N = 1;
static int W = 1;
static int fairness = 0;
static uint64_t iterations = 0;
static worker_t workers[MAX_THREADS];
static pthread_barrier_t barrier;
static atomic_int go = 0;
static atomic_int stop = 0;

static double now_seconds(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        _exit(1);
    }
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

static double usage_seconds(struct rusage r) {
    return (double)r.ru_utime.tv_sec + (double)r.ru_utime.tv_usec / 1e6
         + (double)r.ru_stime.tv_sec + (double)r.ru_stime.tv_usec / 1e6;
}

static void wait_barrier(void) {
    int st = pthread_barrier_wait(&barrier);
    if (st != 0 && st != PTHREAD_BARRIER_SERIAL_THREAD) {
        fprintf(stderr, "pthread_barrier_wait failed: %d\n", st);
        _exit(1);
    }
}

static void *worker(void *arg) {
    worker_t *w = (worker_t *)arg;
    struct rusage before = {0}, after = {0};
    uint64_t count = 0;

    wait_barrier();
    while (atomic_load_explicit(&go, memory_order_acquire) == 0) {
        SPIN_HINT();
    }

    int u_ok = (getrusage(RUSAGE_THREAD, &before) == 0);

    if (fairness) {
        while (atomic_load_explicit(&stop, memory_order_relaxed) == 0) {
            take_lock();
            shared_work(&S, FAIR_SCORE, C_VAL);
            release_lock();
            count++;
        }
    } else {
        for (uint64_t i = (uint64_t)w->id; i < iterations; i += (uint64_t)N) {
            uint64_t h = private_work(i, W);
            take_lock();
            shared_work(&S, h, C_VAL);
            release_lock();
            count++;
        }
    }

    w->end_time = now_seconds();
    if (u_ok && getrusage(RUSAGE_THREAD, &after) == 0) {
        w->cpu_s = usage_seconds(after) - usage_seconds(before);
        w->switches = (after.ru_nvcsw - before.ru_nvcsw)
                    + (after.ru_nivcsw - before.ru_nivcsw);
        w->usage_ok = 1;
    } else {
        w->usage_ok = 0;
    }
    w->ops = count;
    return NULL;
}

static void timeout_handler(int signal_number) {
    (void)signal_number;
    const char msg[] = "PARALLEL_TIMEOUT\n";
    ssize_t written = write(STDERR_FILENO, msg, sizeof(msg) - 1);
    (void)written;
    _exit(124);
}

static int save_reference(const char *path, const shared_t *ref) {
    FILE *fp = fopen(path, "w");
    if (!fp) return 0;
    fprintf(fp, "%" PRIu64 " %" PRIu64 "\n", ref->total, ref->max_score);
    for (int j = 0; j < NBUCKETS; j++) fprintf(fp, "%" PRIu64 "\n", ref->hist[j]);
    fclose(fp);
    return 1;
}

static int load_reference(const char *path, shared_t *ref) {
    FILE *fp = fopen(path, "r");
    if (!fp) return 0;
    if (fscanf(fp, "%" SCNu64 " %" SCNu64, &ref->total, &ref->max_score) != 2) {
        fclose(fp);
        return 0;
    }
    for (int j = 0; j < NBUCKETS; j++) {
        if (fscanf(fp, "%" SCNu64, &ref->hist[j]) != 1) {
            fclose(fp);
            return 0;
        }
    }
    fclose(fp);
    return 1;
}

int main(int argc, char *argv[]) {
    if (argc < 7 || argc > 10) {
        fprintf(stderr, "Usage: %s mode lock N W run iterations [ref_file [F_label [fair_ms]]]\n", argv[0]);
        return 1;
    }

    int makeref = strcmp(argv[1], "makeref") == 0;
    int serial  = strcmp(argv[1], "serial") == 0;
    fairness    = strcmp(argv[1], "fair") == 0;
    int fixed   = strcmp(argv[1], "fixed") == 0;

    if (!makeref && !serial && !fairness && !fixed) return 1;

    N = atoi(argv[3]);
    W = atoi(argv[4]);
    int run = atoi(argv[5]);
    iterations = strtoull(argv[6], NULL, 10);
    const char *ref_file = (argc >= 8 && strcmp(argv[7], "-") != 0) ? argv[7] : NULL;
    const char *F = (argc >= 9) ? argv[8] : (fairness ? "NA" : ((W <= 2) ? "0.5" : "0.1"));
    long fair_ms = (argc >= 10) ? atol(argv[9]) : 1000L;
    if (fair_ms <= 0) fair_ms = 1000L;

    if (N < 1 || N > MAX_THREADS || run < 1) return 1;

    if (makeref) {
        if (!ref_file || W < 1 || iterations == 0) return 1;
        shared_t ref = {0};
        for (uint64_t i = 0; i < iterations; i++) {
            uint64_t h = private_work(i, W);
            shared_work(&ref, h, C_VAL);
        }
        if (!save_reference(ref_file, &ref)) return 1;
        printf("Reference saved to %s (W=%d iters=%" PRIu64 ")\n", ref_file, W, iterations);
        return 0;
    }

    if (serial) {
        if (N != 1 || strcmp(argv[2], "serial") != 0) return 1;
    } else {
        lock_id = -1;
        for (int j = 0; j < 5; j++) {
            if (strcmp(argv[2], lock_names[j]) == 0) lock_id = j;
        }
        if (lock_id < 0) return 1;
    }

    if (fairness) {
        if (W != 0) return 1;
    } else if (W < 1 || iterations == 0) {
        return 1;
    }

    printf("Mode=%s Lock=%s N=%d W=%d F=%s Run=%d\n", argv[1], argv[2], N, W, F, run);
    fflush(stdout);
    signal(SIGALRM, timeout_handler);

    pthread_t threads[MAX_THREADS];
    memset(workers, 0, sizeof(workers));

    double start_time = 0.0, seconds = 0.0;

    if (serial) {
        struct rusage before = {0}, after = {0};
        int u_ok = (getrusage(RUSAGE_SELF, &before) == 0);
        start_time = now_seconds();
        alarm(60);

        for (uint64_t i = 0; i < iterations; i++) {
            uint64_t h = private_work(i, W);
            shared_work(&S, h, C_VAL);
        }

        seconds = now_seconds() - start_time;
        alarm(0);
        workers[0].ops = iterations;
        if (u_ok && getrusage(RUSAGE_SELF, &after) == 0) {
            workers[0].cpu_s = usage_seconds(after) - usage_seconds(before);
            workers[0].switches = (after.ru_nvcsw - before.ru_nvcsw)
                                + (after.ru_nivcsw - before.ru_nivcsw);
            workers[0].usage_ok = 1;
        }
    } else {
        if (pthread_barrier_init(&barrier, NULL, (unsigned)(N + 1)) != 0) return 1;
        atomic_store_explicit(&go, 0, memory_order_relaxed);
        atomic_store_explicit(&stop, 0, memory_order_relaxed);

        for (int t = 0; t < N; t++) {
            workers[t].id = t;
            if (pthread_create(&threads[t], NULL, worker, &workers[t]) != 0) return 1;
        }

        wait_barrier();
        struct timespec start_ts;
        if (clock_gettime(CLOCK_MONOTONIC, &start_ts) != 0) return 1;
        start_time = (double)start_ts.tv_sec + (double)start_ts.tv_nsec / 1e9;
        alarm(60);
        atomic_store_explicit(&go, 1, memory_order_release);

        if (fairness) {
            struct timespec deadline = start_ts;
            long long add_ns = (long long)fair_ms * 1000000LL;
            deadline.tv_sec += (time_t)(add_ns / 1000000000LL);
            deadline.tv_nsec += (long)(add_ns % 1000000000LL);
            if (deadline.tv_nsec >= 1000000000L) {
                deadline.tv_sec += 1;
                deadline.tv_nsec -= 1000000000L;
            }
            int rc;
            do {
                rc = clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, &deadline, NULL);
            } while (rc == EINTR);
            if (rc != 0) return 1;
            atomic_store_explicit(&stop, 1, memory_order_release);
        }

        for (int t = 0; t < N; t++) {
            if (pthread_join(threads[t], NULL) != 0) return 1;
        }
        alarm(0);

        for (int t = 0; t < N; t++) {
            double dt = workers[t].end_time - start_time;
            if (dt > seconds) seconds = dt;
        }
    }

    uint64_t ops_total = 0;
    uint64_t ops_min = workers[0].ops;
    uint64_t ops_max = workers[0].ops;
    long double sum_squares = 0;
    double total_cpu = 0.0;
    long total_switches = 0;
    int all_usage_ok = 1;
    int ok = 1;

    for (int t = 0; t < N; t++) {
        uint64_t x = workers[t].ops;
        ops_total += x;
        if (x < ops_min) ops_min = x;
        if (x > ops_max) ops_max = x;
        sum_squares += (long double)x * x;

        if (!fairness) {
            uint64_t exp_c = iterations / (uint64_t)N + ((uint64_t)t < iterations % (uint64_t)N);
            if (x != exp_c) ok = 0;
        }
        if (workers[t].usage_ok) {
            total_cpu += workers[t].cpu_s;
            total_switches += workers[t].switches;
        } else {
            all_usage_ok = 0;
        }
        printf("THREAD,%d,%" PRIu64 "\n", t, x);
    }

    shared_t expected = {0};
    if (fairness) {
        shared_t one = {0};
        shared_work(&one, FAIR_SCORE, C_VAL);
        for (int j = 0; j < NBUCKETS; j++) expected.hist[j] = one.hist[j] * ops_total;
        expected.total = ops_total;
        if (ops_total > 0) expected.max_score = FAIR_SCORE;
        else ok = 0;
    } else if (!(ref_file && load_reference(ref_file, &expected))) {
        for (uint64_t i = 0; i < iterations; i++) {
            uint64_t h = private_work(i, W);
            shared_work(&expected, h, C_VAL);
        }
    }

    uint64_t expected_hist = 0, actual_hist = 0;
    int mismatch = 0;
    for (int j = 0; j < NBUCKETS; j++) {
        expected_hist += expected.hist[j];
        actual_hist += S.hist[j];
        if (expected.hist[j] != S.hist[j]) mismatch++;
    }
    if (S.total != expected.total || S.max_score != expected.max_score || mismatch != 0) ok = 0;

    char cpu_str[32] = "NA", sw_str[32] = "NA", ratio[32] = "NA", jain[32] = "NA";
    if (all_usage_ok) {
        snprintf(cpu_str, sizeof(cpu_str), "%.6f", total_cpu);
        snprintf(sw_str, sizeof(sw_str), "%ld", total_switches);
    }
    if (fairness && ops_total > 0) {
        if (ops_min == 0) strcpy(ratio, "inf");
        else snprintf(ratio, sizeof(ratio), "%.6f", (double)ops_max / (double)ops_min);
        long double J = (long double)ops_total * (long double)ops_total / ((long double)N * sum_squares);
        snprintf(jain, sizeof(jain), "%.9Lf", J);
    }

    printf("Time: %.6f s | CPU: %s s | CtxSw: %s | Mismatch: %d | Max/min: %s | Jain: %s | Status: %s\n",
           seconds, cpu_str, sw_str, mismatch, ratio, jain, ok ? "PASS" : "FAIL");

    printf("CSV,%s,%d,%s,%d,%.6f,%" PRIu64 ",%" PRIu64 ",%d\n",
           argv[2], N, F, run, seconds, ops_min, ops_max, ok);

    printf("METRICS,%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%d,%" PRIu64 ",%" PRIu64 ",%s,%s,%s,%s\n",
           ops_total, expected.total, S.total, expected_hist, actual_hist,
           mismatch, expected.max_score, S.max_score, cpu_str, sw_str, ratio, jain);

    if (!serial) pthread_barrier_destroy(&barrier);
    pthread_mutex_destroy(&mutex);
    return 0;
}
