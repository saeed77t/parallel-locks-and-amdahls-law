
#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <inttypes.h>
#include <time.h>
#include <math.h>

#include "benchmark.h"

#define C 64
#define CAL_ITERS 300000ULL
#define TOTAL_ITERS 20000000ULL
#define HASH_SAMPLES 2048

static volatile uint64_t sink = 0;


// PART A: Read the current time in seconds

static double now_seconds(void) {
    struct timespec ts;

    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        exit(EXIT_FAILURE);
    }

    return (double)ts.tv_sec
         + (double)ts.tv_nsec / 1000000000.0;
}

// PART B: Measure private_work

static double measure_private(int W) {
    uint64_t checksum = 0;

    double start = now_seconds();

    for (uint64_t i = 0; i < CAL_ITERS; i++) {
        checksum ^= private_work(i, W);
    }

    double elapsed = now_seconds() - start;

    sink ^= checksum;

    return elapsed / (double)CAL_ITERS;
}

// PART C: Measure shared_work

static double measure_shared(int W) {
    uint64_t hashes[HASH_SAMPLES];

    for (int i = 0; i < HASH_SAMPLES; i++) {
        hashes[i] = private_work((uint64_t)i, W);
    }

    shared_t S = {0};

    double start = now_seconds();

    for (uint64_t i = 0; i < CAL_ITERS; i++) {
        shared_work(&S, hashes[i % HASH_SAMPLES], C);
    }

    double elapsed = now_seconds() - start;

    uint64_t checksum = S.total ^ S.max_score;

    for (int j = 0; j < NBUCKETS; j++) {
        checksum ^= S.hist[j];
    }

    sink ^= checksum;

    return elapsed / (double)CAL_ITERS;
}

// PART D: Find W for a target serial fraction

static int calibrate(double target) {
    double a = measure_private(1);
    double tc = measure_shared(1);

    int W = (int)(
        tc * (1.0 - target) / (target * a) + 0.5
    );

    if (W < 1)
        W = 1;

    printf("\nTarget F = %.2f\n", target);
    printf("Initial W = %d\n", W);

    for (int attempt = 0; attempt < 12; attempt++) {
        double tw = measure_private(W);
        tc = measure_shared(W);

        double F = tc / (tw + tc);

        printf(
            "W = %d, T_private = %.3f ns, "
            "T_shared = %.3f ns, F = %.4f\n",
            W, tw * 1e9, tc * 1e9, F
        );

        if (fabs(F - target) <= 0.05) {
            printf("Calibration accepted.\n");
            return W;
        }

        double next =
            W * ((1.0 - target) / target) * (tc / tw);

        int next_W = (int)(next + 0.5);

        if (F > target && next_W <= W)
            next_W = W + 1;

        if (F < target && next_W >= W)
            next_W = W - 1;

        if (next_W < 1)
            next_W = 1;

        if (next_W == W)
            break;

        W = next_W;
    }

    printf("Calibration NOT verified. Adjust W and rerun.\n");

    return W;
}

// PART E: Run the serial reference benchmark

static void run_serial(int W) {
    shared_t S = {0};

    double start = now_seconds();

    for (uint64_t i = 0; i < TOTAL_ITERS; i++) {
        uint64_t h = private_work(i, W);
        shared_work(&S, h, C);
    }

    double elapsed = now_seconds() - start;

    uint64_t hist_sum = 0;

    for (int j = 0; j < NBUCKETS; j++) {
        hist_sum += S.hist[j];
    }

    int ok =
        (S.total == TOTAL_ITERS) &&
        (hist_sum == TOTAL_ITERS * C);

    printf("\nSerial benchmark: W = %d\n", W);
    printf("Time = %.6f seconds\n", elapsed);
    printf("Total = %" PRIu64 "\n", S.total);
    printf("Histogram sum = %" PRIu64 "\n", hist_sum);
    printf("Max score = %" PRIu64 "\n", S.max_score);
    printf("Correctness = %s\n", ok ? "PASS" : "FAIL");

    if (elapsed < 2.0) {
        printf("WARNING: Serial runtime is below 2 seconds.\n");
    }
}

// PART F: Start the program


int main(void) {

    int W50 = 1;
    int W10 = 10;

    // Experiment 1: F = 0.5

    double tw = measure_private(W50);
    double tc = measure_shared(W50);
    double F = tc / (tw + tc);

    printf("\nTarget F = 0.50\n");
    printf("Fixed W = %d\n", W50);
    printf("Measured F = %.4f\n", F);

    run_serial(W50);

    // Experiment 2: F = 0.1

    tw = measure_private(W10);
    tc = measure_shared(W10);
    F = tc / (tw + tc);

    printf("\nTarget F = 0.10\n");
    printf("Fixed W = %d\n", W10);
    printf("Measured F = %.4f\n", F);

    run_serial(W10);

    printf("\nSink = %" PRIu64 "\n", sink);

    return 0;
}
