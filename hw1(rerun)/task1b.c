#define _POSIX_C_SOURCE 200809L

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

#include "benchmark.h"

#ifndef DEFAULT_TOTAL_ITERS
#define DEFAULT_TOTAL_ITERS 16000000ULL
#endif

typedef struct {
    volatile uint64_t hist[NBUCKETS];
    volatile uint64_t total;
    volatile uint64_t max_score;
} volatile_shared_t;

static void shared_work_no_lock(volatile_shared_t *S, uint64_t h, int C) {
    uint64_t x = h;
    for (int k = 0; k < C; k++) {
        x = x * 6364136223846793005ULL + 1442695040888963407ULL;
        S->hist[x >> 58]++;
    }
    S->total++;
    if (h > S->max_score) {
        S->max_score = h;
    }
}

typedef struct {
    int tid;
    int N;
    int W;
    int C;
    uint64_t iterations;
    volatile_shared_t *S;
    pthread_barrier_t *ready;
    atomic_int *go;
    uint64_t attempts;
} worker_arg_t;

static void *worker(void *ptr) {
    worker_arg_t *a = (worker_arg_t *)ptr;

    int rc = pthread_barrier_wait(a->ready);
    if (rc != 0 && rc != PTHREAD_BARRIER_SERIAL_THREAD) abort();

    while (atomic_load_explicit(a->go, memory_order_acquire) == 0) {
    }

    uint64_t count = 0;
    for (uint64_t i = (uint64_t)a->tid; i < a->iterations; i += (uint64_t)a->N) {
        uint64_t h = private_work(i, a->W);
        /* INTENTIONAL RACE: NO LOCK */
        shared_work_no_lock(a->S, h, a->C);
        count++;
    }

    a->attempts = count;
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

int main(int argc, char **argv) {
    if (argc == 6 && strcmp(argv[1], "makeref") == 0) {
        int W = atoi(argv[2]);
        int C = atoi(argv[3]);
        uint64_t iters = strtoull(argv[4], NULL, 10);
        const char *ref_path = argv[5];
        if (W < 1 || C < 1 || C > 64 || iters == 0) return 1;
        shared_t ref = {0};
        for (uint64_t i = 0; i < iters; i++) {
            uint64_t h = private_work(i, W);
            shared_work(&ref, h, C);
        }
        if (!save_reference(ref_path, &ref)) return 1;
        printf("Reference saved to %s (W=%d C=%d iters=%" PRIu64 ")\n", ref_path, W, C, iters);
        return 0;
    }

    if (argc < 5 || argc > 8) {
        fprintf(stderr, "Usage: %s N W C run [iterations [ref_file [F_label]]]\n", argv[0]);
        return 1;
    }

    int N = atoi(argv[1]);
    int W = atoi(argv[2]);
    int C = atoi(argv[3]);
    int run = atoi(argv[4]);
    uint64_t iters = (argc >= 6) ? strtoull(argv[5], NULL, 10) : DEFAULT_TOTAL_ITERS;
    const char *ref_file = (argc >= 7 && strcmp(argv[6], "-") != 0) ? argv[6] : NULL;
    const char *F_label = (argc >= 8) ? argv[7] : ((C == 64 && W == 1) ? "0.5" : ((C == 64 && W >= 8) ? "0.1" : "NA"));

    if (N < 2 || N > 64 || W < 1 || C < 1 || C > 64 || run < 1 || iters == 0) {
        fprintf(stderr, "Invalid arguments.\n");
        return 1;
    }

    signal(SIGALRM, timeout_handler);

    shared_t expected = {0};
    if (!(ref_file && load_reference(ref_file, &expected))) {
        for (uint64_t i = 0; i < iters; i++) {
            uint64_t h = private_work(i, W);
            shared_work(&expected, h, C);
        }
    }

    volatile_shared_t actual = {0};
    pthread_t *threads = calloc((size_t)N, sizeof(*threads));
    worker_arg_t *args = calloc((size_t)N, sizeof(*args));
    if (!threads || !args) {
        perror("calloc");
        return 1;
    }

    pthread_barrier_t ready;
    if (pthread_barrier_init(&ready, NULL, (unsigned)N + 1) != 0) return 1;
    atomic_int go = ATOMIC_VAR_INIT(0);

    for (int t = 0; t < N; t++) {
        args[t].tid = t;
        args[t].N = N;
        args[t].W = W;
        args[t].C = C;
        args[t].iterations = iters;
        args[t].S = &actual;
        args[t].ready = &ready;
        args[t].go = &go;
        if (pthread_create(&threads[t], NULL, worker, &args[t]) != 0) return 1;
    }

    int rc = pthread_barrier_wait(&ready);
    if (rc != 0 && rc != PTHREAD_BARRIER_SERIAL_THREAD) abort();

    struct timespec start, end;
    clock_gettime(CLOCK_MONOTONIC, &start);
    alarm(60);
    atomic_store_explicit(&go, 1, memory_order_release);

    for (int t = 0; t < N; t++) {
        if (pthread_join(threads[t], NULL) != 0) return 1;
    }
    alarm(0);
    clock_gettime(CLOCK_MONOTONIC, &end);

    double elapsed = (double)(end.tv_sec - start.tv_sec)
                   + (double)(end.tv_nsec - start.tv_nsec) / 1e9;

    uint64_t actual_hist_sum = 0, expected_hist_sum = 0;
    int mismatched_buckets = 0;
    for (int j = 0; j < NBUCKETS; j++) {
        expected_hist_sum += expected.hist[j];
        actual_hist_sum += actual.hist[j];
        if (expected.hist[j] != actual.hist[j]) mismatched_buckets++;
    }

    int ok = (expected.total == actual.total)
          && (expected_hist_sum == actual_hist_sum)
          && (expected.max_score == actual.max_score)
          && (mismatched_buckets == 0);

    uint64_t ops_min = args[0].attempts, ops_max = args[0].attempts;
    for (int t = 0; t < N; t++) {
        if (args[t].attempts < ops_min) ops_min = args[t].attempts;
        if (args[t].attempts > ops_max) ops_max = args[t].attempts;
    }

    printf("TASK 1b NO LOCK | N=%d W=%d C=%d F=%s run=%d | Expected=%" PRIu64
           " Actual=%" PRIu64 " | ExpHist=%" PRIu64 " ActHist=%" PRIu64
           " | Time=%.6f s | Status=%s\n",
           N, W, C, F_label, run, expected.total, actual.total,
           expected_hist_sum, actual_hist_sum, elapsed, ok ? "PASS" : "FAIL");

    printf("CSV,no_lock,%d,%s,%d,%.6f,%" PRIu64 ",%" PRIu64 ",%d\n",
           N, F_label, run, elapsed, ops_min, ops_max, ok);

    printf("DETAIL,%d,%d,%d,%s,%d,%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%d,%d\n",
           N, W, C, F_label, run, expected.total, actual.total,
           expected_hist_sum, actual_hist_sum, mismatched_buckets, ok);

    pthread_barrier_destroy(&ready);
    free(threads);
    free(args);
    return 0;
}
