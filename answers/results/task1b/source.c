
#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <inttypes.h>
#include <pthread.h>
#include <stdatomic.h>
#include <time.h>
#include <unistd.h>

#include "benchmark.h"

// We can override this for small testing runs.
#ifndef TOTAL_ITERS
#define TOTAL_ITERS 20000000ULL
#endif

// =============================================
// PART A: Shared structure for the race experiment
// =============================================

typedef struct {

    volatile uint64_t hist[NBUCKETS];

    volatile uint64_t total;

    volatile uint64_t max_score;

} volatile_shared_t;


// =============================================
// PART B: Shared work WITHOUT a lock
// =============================================

// Same calculations as the professor's shared_work.
// The only difference is volatile access to shared data.
// This function is deliberately NOT thread-safe.

static void shared_work_no_lock(
    volatile_shared_t *S,
    uint64_t h,
    int C
) {

    uint64_t x = h;

    for (int k = 0; k < C; k++) {

        x = x * 6364136223846793005ULL
              + 1442695040888963407ULL;

        S->hist[x >> 58]++;
    }

    S->total++;

    if (h > S->max_score) {
        S->max_score = h;
    }
}


// =============================================
// PART C: Arguments for each thread
// =============================================

typedef struct {

    int tid;
    int N;
    int W;
    int C;

    volatile_shared_t *S;

    pthread_barrier_t *ready;

    atomic_int *go;

    uint64_t attempts;

} worker_arg_t;


// =============================================
// PART D: Thread function
// =============================================

static void *worker(void *ptr) {

    worker_arg_t *a = (worker_arg_t *)ptr;

    // Wait until every thread is ready.
    int rc = pthread_barrier_wait(a->ready);

    if (rc != 0 &&
        rc != PTHREAD_BARRIER_SERIAL_THREAD) {
        abort();
    }

    // Wait for main() to start the timer.
    while (
        atomic_load_explicit(
            a->go,
            memory_order_acquire
        ) == 0
    ) {
    }

    uint64_t count = 0;

    // Divide records between threads:
    // tid, tid + N, tid + 2N, ...

    for (
        uint64_t i = (uint64_t)a->tid;
        i < TOTAL_ITERS;
        i += (uint64_t)a->N
    ) {

        uint64_t h = private_work(i, a->W);

        // INTENTIONAL RACE: NO LOCK!
        shared_work_no_lock(a->S, h, a->C);

        count++;
    }

    a->attempts = count;

    return NULL;
}


// =============================================
// PART E: Main program
// =============================================

int main(int argc, char **argv) {

    // Command-line arguments: N W C run

    if (argc != 5) {

        fprintf(
            stderr,
            "Usage: %s N W C run\n"
            "Example: %s 2 1 64 1\n",
            argv[0],
            argv[0]
        );

        return 1;
    }

    int N = atoi(argv[1]);
    int W = atoi(argv[2]);
    int C = atoi(argv[3]);
    int run = atoi(argv[4]);

    // Validate arguments.
    if (
        N < 2 || N > 64 ||
        W < 1 ||
        C < 1 || C > 64 ||
        run < 1
    ) {

        fprintf(stderr, "Invalid arguments.\n");

        return 1;
    }

    // F labels from Task 1a calibration.
    // C=16 is NOT calibrated to the same target F.

    const char *F_label =
        (C == 64 && W == 1) ? "0.5" :
        (C == 64 && W == 10) ? "0.1" : "NA";


    // =========================================
    // STEP 1: Build the correct serial reference
    // =========================================

    shared_t expected = {0};

    for (uint64_t i = 0; i < TOTAL_ITERS; i++) {

        uint64_t h = private_work(i, W);

        shared_work(&expected, h, C);
    }


    // =========================================
    // STEP 2: Prepare shared parallel data
    // =========================================

    volatile_shared_t actual = {0};

    pthread_t *threads = calloc(
        (size_t)N,
        sizeof(*threads)
    );

    worker_arg_t *args = calloc(
        (size_t)N,
        sizeof(*args)
    );

    if (!threads || !args) {
        perror("calloc");
        return 1;
    }


    // =========================================
    // STEP 3: Initialize synchronization gate
    // =========================================

    pthread_barrier_t ready;

    if (
        pthread_barrier_init(
            &ready,
            NULL,
            (unsigned)N + 1
        ) != 0
    ) {

        fprintf(
            stderr,
            "Barrier initialization failed.\n"
        );

        return 1;
    }

    atomic_int go = ATOMIC_VAR_INIT(0);


    // =========================================
    // STEP 4: Create N worker threads
    // =========================================

    for (int t = 0; t < N; t++) {

        args[t].tid = t;
        args[t].N = N;
        args[t].W = W;
        args[t].C = C;

        args[t].S = &actual;
        args[t].ready = &ready;
        args[t].go = &go;

        args[t].attempts = 0;

        if (
            pthread_create(
                &threads[t],
                NULL,
                worker,
                &args[t]
            ) != 0
        ) {

            fprintf(
                stderr,
                "pthread_create failed for thread %d\n",
                t
            );

            exit(1);
        }
    }


    // =========================================
    // STEP 5: Start parallel timing
    // =========================================

    int rc = pthread_barrier_wait(&ready);

    if (
        rc != 0 &&
        rc != PTHREAD_BARRIER_SERIAL_THREAD
    ) {
        abort();
    }

    struct timespec start, end;

    if (
        clock_gettime(CLOCK_MONOTONIC, &start) != 0
    ) {
        perror("clock_gettime");
        exit(1);
    }

    // Stop this process if the timed region
    // takes approximately 60 seconds.
    alarm(60);

    // Release all worker threads.
    atomic_store_explicit(
        &go,
        1,
        memory_order_release
    );


    // =========================================
    // STEP 6: Wait for threads to finish
    // =========================================

    for (int t = 0; t < N; t++) {

        if (pthread_join(threads[t], NULL) != 0) {

            fprintf(stderr, "pthread_join failed.\n");

            exit(1);
        }
    }

    alarm(0);

    if (
        clock_gettime(CLOCK_MONOTONIC, &end) != 0
    ) {
        perror("clock_gettime");
        exit(1);
    }

    double elapsed =
        (double)(end.tv_sec - start.tv_sec)
        + (double)(end.tv_nsec - start.tv_nsec) / 1e9;


    // =========================================
    // STEP 7: Compare results
    // =========================================

    uint64_t actual_hist_sum = 0;
    uint64_t expected_hist_sum = 0;

    int mismatched_buckets = 0;

    for (int j = 0; j < NBUCKETS; j++) {

        expected_hist_sum += expected.hist[j];

        actual_hist_sum += actual.hist[j];

        if (expected.hist[j] != actual.hist[j]) {
            mismatched_buckets++;
        }
    }

    int ok =
        (expected.total == actual.total) &&
        (expected_hist_sum == actual_hist_sum) &&
        (expected.max_score == actual.max_score) &&
        (mismatched_buckets == 0);


    // =========================================
    // STEP 8: Count operations per thread
    // =========================================

    uint64_t ops_min = args[0].attempts;
    uint64_t ops_max = args[0].attempts;

    uint64_t total_attempts = 0;

    for (int t = 0; t < N; t++) {

        if (args[t].attempts < ops_min) {
            ops_min = args[t].attempts;
        }

        if (args[t].attempts > ops_max) {
            ops_max = args[t].attempts;
        }

        total_attempts += args[t].attempts;
    }


    // =========================================
    // STEP 9: Print human-readable results
    // =========================================

    printf("\nTASK 1b -- NO LOCK\n");

    printf(
        "N=%d W=%d C=%d run=%d F_label=%s\n",
        N, W, C, run, F_label
    );

    printf(
        "Attempted operations = %" PRIu64 "\n",
        total_attempts
    );

    printf(
        "Expected total      = %" PRIu64 "\n",
        expected.total
    );

    printf(
        "Actual total        = %" PRIu64 "\n",
        (uint64_t)actual.total
    );

    printf(
        "Expected histogram  = %" PRIu64 "\n",
        expected_hist_sum
    );

    printf(
        "Actual histogram    = %" PRIu64 "\n",
        actual_hist_sum
    );

    printf(
        "Expected max_score  = %" PRIu64 "\n",
        expected.max_score
    );

    printf(
        "Actual max_score    = %" PRIu64 "\n",
        (uint64_t)actual.max_score
    );

    printf(
        "Mismatched buckets  = %d / %d\n",
        mismatched_buckets,
        NBUCKETS
    );

    printf(
        "Parallel time       = %.6f seconds\n",
        elapsed
    );

    printf(
        "Correctness         = %s\n",
        ok ? "PASS" : "FAIL (race observed)"
    );


    // =========================================
    // STEP 10: CSV output for the homework
    // =========================================

    printf(
        "CSV,no_lock,%d,%s,%d,%.6f,"
        "%" PRIu64 ",%" PRIu64 ",%d\n",
        N,
        F_label,
        run,
        elapsed,
        ops_min,
        ops_max,
        ok
    );

    printf(
        "DETAIL,%d,%d,%d,%s,%d,"
        "%" PRIu64 ",%" PRIu64 ","
        "%" PRIu64 ",%" PRIu64 ",%d,%d\n",
        N, W, C, F_label, run,
        expected.total,
        (uint64_t)actual.total,
        expected_hist_sum,
        actual_hist_sum,
        mismatched_buckets,
        ok
    );


    // =========================================
    // STEP 11: Clean up
    // =========================================

    pthread_barrier_destroy(&ready);

    free(threads);
    free(args);

    // A race-induced mismatch is an experimental
    // result, not a program execution error.
    return 0;
}
