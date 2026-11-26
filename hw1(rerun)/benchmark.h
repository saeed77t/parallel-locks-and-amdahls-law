#ifndef BENCHMARK_H
#define BENCHMARK_H

#include <stdint.h>

#define NBUCKETS 64

typedef struct {
    uint64_t hist[NBUCKETS];   /* shared histogram: 512 bytes = 8 cache lines */
    uint64_t total;            /* number of records processed */
    uint64_t max_score;        /* largest record score seen */
} shared_t;

/* Deterministic SplitMix64 generator */
static inline uint64_t splitmix64(uint64_t *s) {
    uint64_t z = (*s += 0x9E3779B97F4A7C15ULL);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}

/* PARALLEL PART: build record i (64 bytes) and hash it W times (thread-local only) */
static uint64_t private_work(uint64_t i, int W) {
    uint64_t rec[8], seed = i;
    for (int j = 0; j < 8; j++) {
        rec[j] = splitmix64(&seed);
    }

    const uint8_t *p = (const uint8_t *)rec;
    uint64_t h = 1469598103934665603ULL;

    for (int r = 0; r < W; r++) {
        for (int j = 0; j < 64; j++) {
            h ^= p[j];
            h *= 1099511628211ULL;
        }
    }

    return h;
}

/* SERIAL PART: add record score into shared table under lock */
static void shared_work(shared_t *S, uint64_t h, int C) {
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

#endif /* BENCHMARK_H */
