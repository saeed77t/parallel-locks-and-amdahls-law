#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <inttypes.h>
#include <time.h>
#include <math.h>

#include "benchmark.h"

#define C_VAL        64
#define HASH_SAMPLES 2048
#define MAX_W_SCAN   12

static volatile uint64_t sink = 0;

static double now_seconds(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        exit(EXIT_FAILURE);
    }
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

static double measure_private(int W, uint64_t cal_iters) {
    uint64_t checksum = 0;
    double start = now_seconds();
    for (uint64_t i = 0; i < cal_iters; i++) {
        checksum ^= private_work(i, W);
    }
    double elapsed = now_seconds() - start;
    sink ^= checksum;
    return elapsed / (double)cal_iters;
}

static double measure_shared(int W, uint64_t cal_iters) {
    uint64_t hashes[HASH_SAMPLES];
    for (int j = 0; j < HASH_SAMPLES; j++) {
        hashes[j] = private_work((uint64_t)j, W);
    }

    shared_t sample = {0};
    double start = now_seconds();
    for (uint64_t i = 0; i < cal_iters; i++) {
        shared_work(&sample, hashes[i % HASH_SAMPLES], C_VAL);
    }
    double elapsed = now_seconds() - start;

    uint64_t checksum = sample.total ^ sample.max_score;
    for (int j = 0; j < NBUCKETS; j++) {
        checksum ^= sample.hist[j];
    }
    sink ^= checksum;
    return elapsed / (double)cal_iters;
}

static int cmp_double(const void *a, const void *b) {
    double da = *(const double *)a;
    double db = *(const double *)b;
    return (da > db) - (da < db);
}

static double median_of(const double *vals, int n) {
    double buf[32];
    for (int i = 0; i < n; i++) buf[i] = vals[i];
    qsort(buf, (size_t)n, sizeof(double), cmp_double);
    if (n % 2 == 1) return buf[n / 2];
    return 0.5 * (buf[n / 2 - 1] + buf[n / 2]);
}

int main(int argc, char **argv) {
    uint64_t total_iters = 16000000ULL;
    uint64_t cal_iters   = 2000000ULL;
    int reps             = 3;

    if (argc >= 2) total_iters = strtoull(argv[1], NULL, 10);
    if (argc >= 3) cal_iters   = strtoull(argv[2], NULL, 10);
    if (argc >= 4) reps        = atoi(argv[3]);

    if (total_iters == 0 || cal_iters == 0 || reps < 1 || reps > 32) {
        fprintf(stderr, "Usage: %s [total_iters [cal_iters [reps]]]\n", argv[0]);
        return 1;
    }

    printf("Task 1a Calibration: C=%d, CAL_ITERS=%" PRIu64 ", TOTAL_ITERS=%" PRIu64 ", REPS=%d\n",
           C_VAL, cal_iters, total_iters, reps);

    /* STEP 1: Dynamic scan of W = 0 .. MAX_W_SCAN */
    double med_tw[MAX_W_SCAN + 1];
    double med_tc[MAX_W_SCAN + 1];
    double med_f[MAX_W_SCAN + 1];

    for (int W = 0; W <= MAX_W_SCAN; W++) {
        double tw_arr[32], tc_arr[32];
        for (int r = 1; r <= reps; r++) {
            double tw = measure_private(W, cal_iters);
            double tc = measure_shared(W, cal_iters);
            double f  = tc / (tw + tc);
            tw_arr[r - 1] = tw;
            tc_arr[r - 1] = tc;
            printf("CAL,%d,%d,%d,%.3f,%.3f,%.6f\n",
                   W, r, C_VAL, tw * 1e9, tc * 1e9, f);
        }
        med_tw[W] = median_of(tw_arr, reps);
        med_tc[W] = median_of(tc_arr, reps);
        med_f[W]  = med_tc[W] / (med_tw[W] + med_tc[W]);
        printf("CALSUM,%d,%d,%.3f,%.3f,%.6f\n",
               W, C_VAL, med_tw[W] * 1e9, med_tc[W] * 1e9, med_f[W]);
    }

    /* STEP 2: Formula estimate and dynamic selection of W50 & W10 */
    double a = med_tw[1];
    double tc1 = med_tc[1];
    const double targets[2] = {0.50, 0.10};
    int selected_W[2] = {1, 9};

    for (int k = 0; k < 2; k++) {
        double target = targets[k];
        int estimated_W = (int)(tc1 * (1.0 - target) / (target * a) + 0.5);
        if (estimated_W < 1) estimated_W = 1;

        int best_W = 1;
        double best_err = fabs(med_f[1] - target);
        for (int W = 1; W <= MAX_W_SCAN; W++) {
            double err = fabs(med_f[W] - target);
            if (err < best_err) {
                best_err = err;
                best_W = W;
            }
        }
        selected_W[k] = best_W;

        printf("\n=== Target F = %.2f ===\n", target);
        printf("Initial a = %.3f ns, T_C = %.3f ns, Estimated W = %d, Selected W = %d\n",
               a * 1e9, tc1 * 1e9, estimated_W, best_W);
        printf("Measured F = %.4f (|err| = %.4f)\n", med_f[best_W], best_err);
        if (best_err > 0.05) {
            printf("CALIBRATION WARNING: |F_measured - target| > 0.05!\n");
        }
    }

    printf("CALIBRATED,W50=%d,W10=%d,F50=%.6f,F10=%.6f,ITERS=%" PRIu64 "\n",
           selected_W[0], selected_W[1],
           med_f[selected_W[0]], med_f[selected_W[1]], total_iters);

    /* STEP 3: Serial reference runs at selected W50 and W10 */
    for (int k = 0; k < 2; k++) {
        double target = targets[k];
        int W = selected_W[k];
        for (int run = 1; run <= reps; run++) {
            shared_t S = {0};
            double start = now_seconds();
            for (uint64_t i = 0; i < total_iters; i++) {
                uint64_t h = private_work(i, W);
                shared_work(&S, h, C_VAL);
            }
            double serial_seconds = now_seconds() - start;

            uint64_t hist_sum = 0;
            for (int j = 0; j < NBUCKETS; j++) hist_sum += S.hist[j];
            int ok = (S.total == total_iters && hist_sum == total_iters * C_VAL);

            printf("Serial W=%d run=%d | Time=%.6f s | Total=%" PRIu64
                   " | HistSum=%" PRIu64 " | Status=%s\n",
                   W, run, serial_seconds, S.total, hist_sum, ok ? "PASS" : "FAIL");
            printf("CSV,%.1f,%d,%d,%d,%.6f,%.6f,%d\n",
                   target, W, C_VAL, run, med_f[W], serial_seconds, ok);
        }
    }

    printf("\nSink = %" PRIu64 "\n", sink);
    return 0;
}
