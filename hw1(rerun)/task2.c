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
#include <unistd.h>
#include <signal.h>
#include <sys/resource.h>

#include "benchmark.h"

#ifdef USE_PAUSE
#include <immintrin.h>
#define SPIN_HINT() _mm_pause()
#else
#define SPIN_HINT() ((void)0)
#endif

#ifndef DEFAULT_TOTAL_ITERS
#define DEFAULT_TOTAL_ITERS 16000000ULL
#endif

#define N_THREADS 2
#define C_VAL     64

/* 0 = Plain, 1 = Volatile, 2 = Atomic (memory_order_seq_cst) */
#ifndef VARIANT
#define VARIANT 2
#endif

#if VARIANT == 0
int occupied[2] = {0, 0};
int last = 0;
#define LOCK_NAME "peterson_plain"
#elif VARIANT == 1
volatile int occupied[2] = {0, 0};
volatile int last = 0;
#define LOCK_NAME "peterson_volatile"
#elif VARIANT == 2
atomic_int occupied[2] = {0, 0};
atomic_int last = 0;
#define LOCK_NAME "peterson_atomic"
#else
#error "Invalid VARIANT (expected 0, 1, or 2)"
#endif

static shared_t S = {0};
static int W = 1;
static uint64_t iterations = DEFAULT_TOTAL_ITERS;
static pthread_barrier_t barrier;
static atomic_int go = 0;

typedef struct {
    int id;
    uint64_t ops;
    double end_time;
    double cpu_s;
    long switches;
    int usage_ok;
} worker_t;

static worker_t workers[N_THREADS];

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

/* SPIN_HINT() only inside VARIANT == 2 so plain/volatile preserve exact compiler/CPU behavior */
void peterson_lock(int id) {
    int other = 1 - id;
#if VARIANT == 2
    atomic_store_explicit(&occupied[id], 1, memory_order_seq_cst);
    atomic_store_explicit(&last, id, memory_order_seq_cst);
    while (atomic_load_explicit(&occupied[other], memory_order_seq_cst) == 1 &&
           atomic_load_explicit(&last, memory_order_seq_cst) == id) {
        SPIN_HINT();
    }
#else
    occupied[id] = 1;
    last = id;
    while (occupied[other] == 1 && last == id) {
    }
#endif
}

void peterson_unlock(int id) {
#if VARIANT == 2
    atomic_store_explicit(&occupied[id], 0, memory_order_seq_cst);
#else
    occupied[id] = 0;
#endif
}

static void *worker(void *arg) {
    worker_t *w = (worker_t *)arg;
    struct rusage before = {0}, after = {0};

    int rc = pthread_barrier_wait(&barrier);
    if (rc != 0 && rc != PTHREAD_BARRIER_SERIAL_THREAD) abort();

    while (atomic_load_explicit(&go, memory_order_acquire) == 0) {
        SPIN_HINT();
    }

    int u_ok = (getrusage(RUSAGE_THREAD, &before) == 0);
    uint64_t count = 0;

    for (uint64_t i = (uint64_t)w->id; i < iterations; i += N_THREADS) {
        uint64_t h = private_work(i, W);
        peterson_lock(w->id);
        shared_work(&S, h, C_VAL);
        peterson_unlock(w->id);
        count++;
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
    if (argc == 5 && strcmp(argv[1], "makeref") == 0) {
        int w_ref = atoi(argv[2]);
        uint64_t iters_ref = strtoull(argv[3], NULL, 10);
        const char *ref_path = argv[4];
        if (w_ref < 1 || iters_ref == 0) return 1;
        shared_t ref = {0};
        for (uint64_t i = 0; i < iters_ref; i++) {
            uint64_t h = private_work(i, w_ref);
            shared_work(&ref, h, C_VAL);
        }
        if (!save_reference(ref_path, &ref)) return 1;
        printf("Reference saved to %s (W=%d iters=%" PRIu64 ")\n", ref_path, w_ref, iters_ref);
        return 0;
    }

    if (argc < 3 || argc > 7) {
        fprintf(stderr, "Usage: %s W run [iterations [ref_file [F_label [timeout_s]]]]\n", argv[0]);
        return 1;
    }

    W = atoi(argv[1]);
    int run = atoi(argv[2]);
    iterations = (argc >= 4) ? strtoull(argv[3], NULL, 10) : DEFAULT_TOTAL_ITERS;
    const char *ref_file = (argc >= 5 && strcmp(argv[4], "-") != 0) ? argv[4] : NULL;
    const char *F_label = (argc >= 6) ? argv[5] : ((W <= 2) ? "0.5" : "0.1");
    unsigned int timeout_s = (argc >= 7) ? (unsigned int)atoi(argv[6]) : 60U;
    if (timeout_s == 0) timeout_s = 60U;

    if (W < 1 || run < 1 || iterations == 0) {
        fprintf(stderr, "Invalid arguments\n");
        return 1;
    }

    signal(SIGALRM, timeout_handler);

    pthread_t threads[N_THREADS];
    memset(workers, 0, sizeof(workers));
    if (pthread_barrier_init(&barrier, NULL, N_THREADS + 1) != 0) return 1;

    for (int t = 0; t < N_THREADS; t++) {
        workers[t].id = t;
        if (pthread_create(&threads[t], NULL, worker, &workers[t]) != 0) return 1;
    }

    printf("Lock: %s | Threads: %d | W: %d | C: %d | F: %s | Run: %d | Iters: %" PRIu64 "\n",
           LOCK_NAME, N_THREADS, W, C_VAL, F_label, run, iterations);
    fflush(stdout);

    int rc = pthread_barrier_wait(&barrier);
    if (rc != 0 && rc != PTHREAD_BARRIER_SERIAL_THREAD) abort();

    double start_time = now_seconds();
    alarm(timeout_s);
    atomic_store_explicit(&go, 1, memory_order_release);

    for (int t = 0; t < N_THREADS; t++) {
        if (pthread_join(threads[t], NULL) != 0) return 1;
    }
    alarm(0);

    double seconds = 0.0, total_cpu = 0.0;
    long total_switches = 0;
    int all_usage = 1;
    for (int t = 0; t < N_THREADS; t++) {
        double dt = workers[t].end_time - start_time;
        if (dt > seconds) seconds = dt;
        if (workers[t].usage_ok) {
            total_cpu += workers[t].cpu_s;
            total_switches += workers[t].switches;
        } else {
            all_usage = 0;
        }
    }

    shared_t expected = {0};
    if (!(ref_file && load_reference(ref_file, &expected))) {
        for (uint64_t i = 0; i < iterations; i++) {
            uint64_t h = private_work(i, W);
            shared_work(&expected, h, C_VAL);
        }
    }

    uint64_t actual_hist_sum = 0, expected_hist_sum = 0;
    int mismatched_buckets = 0;
    for (int j = 0; j < NBUCKETS; j++) {
        actual_hist_sum += S.hist[j];
        expected_hist_sum += expected.hist[j];
        if (S.hist[j] != expected.hist[j]) mismatched_buckets++;
    }

    int ok = 1;
    if (S.total != expected.total || mismatched_buckets != 0 || S.max_score != expected.max_score) ok = 0;
    if (workers[0].ops != (iterations + 1) / 2 || workers[1].ops != iterations / 2) ok = 0;

    uint64_t ops_min = workers[0].ops < workers[1].ops ? workers[0].ops : workers[1].ops;
    uint64_t ops_max = workers[0].ops > workers[1].ops ? workers[0].ops : workers[1].ops;

    printf("Time: %.6f s | Expected: %" PRIu64 " | Actual: %" PRIu64
           " | Mismatched buckets: %d | CPU: %.6f s | CtxSw: %ld | Status: %s\n",
           seconds, expected.total, S.total, mismatched_buckets,
           all_usage ? total_cpu : -1.0, all_usage ? total_switches : -1L,
           ok ? "PASS" : "FAIL");

    printf("CSV,%s,%d,%s,%d,%.6f,%" PRIu64 ",%" PRIu64 ",%d\n",
           LOCK_NAME, N_THREADS, F_label, run, seconds, ops_min, ops_max, ok);

    printf("DETAIL,%s,%d,%s,%d,%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%d,%" PRIu64 ",%" PRIu64 ",%d\n",
           LOCK_NAME, W, F_label, run, expected.total, S.total,
           expected_hist_sum, actual_hist_sum, mismatched_buckets,
           expected.max_score, S.max_score, ok);

    pthread_barrier_destroy(&barrier);
    return 0;
}
