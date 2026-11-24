
#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdint.h>
#include <inttypes.h>
#include <time.h>

#include "benchmark.h"

#define C 64
#define CAL_ITERS 3000000ULL
#define TOTAL_ITERS 20000000ULL
#define HASH_SAMPLES 2048

int main(void) {

    struct timespec start, end;
    double seconds;

    volatile uint64_t sink = 0;
    uint64_t checksum = 0;


    // STEP 1: Measure private_work  inja -> W = 1
 
    clock_gettime(CLOCK_MONOTONIC, &start);

    for (uint64_t i = 0; i < CAL_ITERS; i++) {
        checksum ^= private_work(i, 1);
    }

    clock_gettime(CLOCK_MONOTONIC, &end);

    seconds = (double)(end.tv_sec - start.tv_sec)
            + (double)(end.tv_nsec - start.tv_nsec) / 1e9;

    double a = seconds / (double)CAL_ITERS;

    sink ^= checksum;

    // STEP 2: Measure shared_work so here -> mishe  C = 64


    uint64_t hashes[HASH_SAMPLES];

    for (int j = 0; j < HASH_SAMPLES; j++) {
        hashes[j] = private_work((uint64_t)j, 1);
    }

    shared_t sample = {0};

    clock_gettime(CLOCK_MONOTONIC, &start);

    for (uint64_t i = 0; i < CAL_ITERS; i++) {
        shared_work(&sample, hashes[i % HASH_SAMPLES], C);
    }

    clock_gettime(CLOCK_MONOTONIC, &end);

    seconds = (double)(end.tv_sec - start.tv_sec)
            + (double)(end.tv_nsec - start.tv_nsec) / 1e9;

    double tc = seconds / (double)CAL_ITERS;

    checksum = sample.total ^ sample.max_score;

    for (int j = 0; j < NBUCKETS; j++) {
        checksum ^= sample.hist[j];
    }

    sink ^= checksum;

    printf("Initial a = %.3f ns\n", a * 1e9);
    printf("Initial T_C = %.3f ns\n", tc * 1e9);

    
    // STEP 3: Test baraye f== 0.5 va 0.1 ! 
    

    const double targets[2] = {0.50, 0.10};
    const int W_values[2] = {1, 10};

    for (int k = 0; k < 2; k++) {

        double target = targets[k];
        int W = W_values[k];

        //W estimation ! 

        int estimated_W = (int)(
            tc * (1.0 - target) / (target * a) + 0.5
        );

        if (estimated_W < 1)
            estimated_W = 1;

        printf("\n============================\n");
        printf("Target F = %.2f\n", target);
        printf("Estimated W = %d\n", estimated_W);
        printf("Selected W = %d\n", W);

        // Measure private_work at selected W

        checksum = 0;

        clock_gettime(CLOCK_MONOTONIC, &start);

        for (uint64_t i = 0; i < CAL_ITERS; i++) {
            checksum ^= private_work(i, W);
        }

        clock_gettime(CLOCK_MONOTONIC, &end);

        seconds = (double)(end.tv_sec - start.tv_sec)
                + (double)(end.tv_nsec - start.tv_nsec) / 1e9;

        double tw = seconds / (double)CAL_ITERS;

        sink ^= checksum;

        // Prepare input hashes before timing shared_work

        for (int j = 0; j < HASH_SAMPLES; j++) {
            hashes[j] = private_work((uint64_t)j, W);
        }

        shared_t measured_shared = {0};

        clock_gettime(CLOCK_MONOTONIC, &start);

        for (uint64_t i = 0; i < CAL_ITERS; i++) {
            shared_work(
                &measured_shared,
                hashes[i % HASH_SAMPLES],
                C
            );
        }

        clock_gettime(CLOCK_MONOTONIC, &end);

        seconds = (double)(end.tv_sec - start.tv_sec)
                + (double)(end.tv_nsec - start.tv_nsec) / 1e9;

        double tC = seconds / (double)CAL_ITERS;

        checksum = measured_shared.total
                 ^ measured_shared.max_score;

        for (int j = 0; j < NBUCKETS; j++) {
            checksum ^= measured_shared.hist[j];
        }

        sink ^= checksum;

        // Calculate measured serial fraction

        double F_measured = tC / (tw + tC);

        printf("Private time = %.3f ns\n", tw * 1e9);
        printf("Shared time = %.3f ns\n", tC * 1e9);
        printf("Measured F = %.4f\n", F_measured);

        if (F_measured < target - 0.05 ||
            F_measured > target + 0.05) {

            printf("CALIBRATION WARNING: Adjust W!\n");
        }

   
        // STEP 4: make a serial refrence bencmrk

        shared_t S = {0};

        clock_gettime(CLOCK_MONOTONIC, &start);

        for (uint64_t i = 0; i < TOTAL_ITERS; i++) {

            uint64_t h = private_work(i, W);

            shared_work(&S, h, C);
        }

        clock_gettime(CLOCK_MONOTONIC, &end);

        double serial_seconds =
            (double)(end.tv_sec - start.tv_sec)
            + (double)(end.tv_nsec - start.tv_nsec) / 1e9;

        // Check correctness

        uint64_t hist_sum = 0;

        for (int j = 0; j < NBUCKETS; j++) {
            hist_sum += S.hist[j];
        }

        int ok = (
            S.total == TOTAL_ITERS &&
            hist_sum == TOTAL_ITERS * C
        );

        printf("\nSerial time = %.6f seconds\n",
               serial_seconds);

        printf("Total = %" PRIu64 "\n", S.total);

        printf("Histogram sum = %" PRIu64 "\n",
               hist_sum);

        printf("Max score = %" PRIu64 "\n",
               S.max_score);

        printf("Correctness = %s\n",
               ok ? "PASS" : "FAIL");

        if (serial_seconds < 2.0) {
            printf("TIME WARNING: Increase TOTAL_ITERS!\n");
        }

        // One CSV-formatted result line

        printf(
            "CSV,%.2f,%d,%d,%.6f,%.6f,%d\n",
            target,
            W,
            C,
            F_measured,
            serial_seconds,
            ok
        );
    }

    printf("\nSink = %" PRIu64 "\n", sink);

    return 0;
}
