#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <inttypes.h>
#include <pthread.h>
#include <stdatomic.h>
#include <time.h>
#include <unistd.h>
#include <sys/resource.h>

#include "benchmark.h"

#ifndef TOTAL_ITERS
#define TOTAL_ITERS 20000000ULL
#endif

#define N 2
#define C 64

// 0 = Plain
// 1 = Volatile
// 2 = Atomic

#ifndef VARIANT
#define VARIANT 2
#endif


// 1. Peterson lock variables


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

#error Invalid variant

#endif



// 2. Shared variables


shared_t S = {0};

int W;

pthread_barrier_t barrier;

atomic_int go = 0;

uint64_t operations[N] = {0, 0};



// 3. Acquire Peterson lock

void peterson_lock(int id)
{
    int other = 1 - id;

#if VARIANT == 2

    atomic_store_explicit(
        &occupied[id], 1, memory_order_seq_cst
    );

    atomic_store_explicit(
        &last, id, memory_order_seq_cst
    );

    while (
        atomic_load_explicit(
            &occupied[other], memory_order_seq_cst
        ) == 1
        &&
        atomic_load_explicit(
            &last, memory_order_seq_cst
        ) == id
    )
    {
    }

#else

    occupied[id] = 1;

    last = id;

    while (occupied[other] == 1 && last == id)
    {
    }

#endif
}



// 4. Release Peterson lock

void peterson_unlock(int id)
{
#if VARIANT == 2

    atomic_store_explicit(
        &occupied[id], 0, memory_order_seq_cst
    );

#else

    occupied[id] = 0;

#endif
}


==
// 5. Thread function

void *worker(void *arg)
{
    int id = *(int *)arg;

    pthread_barrier_wait(&barrier);

    while (atomic_load(&go) == 0)
    {
    }

    uint64_t count = 0;

    for (uint64_t i = id; i < TOTAL_ITERS; i += N)
    {
        // Private work

        uint64_t h = private_work(i, W);

        // Acquire lock

        peterson_lock(id);

        // Critical section

        shared_work(&S, h, C);

        // Release lock

        peterson_unlock(id);

        count++;
    }

    operations[id] = count;

    return NULL;
}



// 6. Main function

int main(int argc, char *argv[])
{
    // Read command-line arguments

    if (argc != 3)
    {
        printf("Usage: %s W run\n", argv[0]);
        return 1;
    }

    W = atoi(argv[1]);

    int run = atoi(argv[2]);

    if ((W != 1 && W != 10) || run < 1)
    {
        printf("Invalid arguments\n");
        return 1;
    }

    double F;

    if (W == 1)
    {
        F = 0.5;
    }
    else
    {
        F = 0.1;
    }


    // Create threads

    pthread_t threads[N];

    int ids[N] = {0, 1};

    if (pthread_barrier_init(&barrier, NULL, N + 1) != 0)
    {
        return 1;
    }

    for (int t = 0; t < N; t++)
    {
        if (pthread_create(
            &threads[t], NULL, worker, &ids[t]
        ) != 0)
        {
            return 1;
        }
    }


    // Print experiment information

    printf("Lock: %s\n", LOCK_NAME);
    printf("Threads: %d\n", N);
    printf("W: %d\n", W);
    printf("C: %d\n", C);
    printf("F: %.1f\n", F);
    printf("Run: %d\n", run);
    printf("Iterations: %" PRIu64 "\n",
           (uint64_t)TOTAL_ITERS);

    fflush(stdout);


    // Synchronize threads

    pthread_barrier_wait(&barrier);


    // Start timing

    struct timespec start, end;

    struct rusage before = {0};
    struct rusage after = {0};

    int usage_ok = getrusage(RUSAGE_SELF, &before) == 0;

    if (clock_gettime(CLOCK_MONOTONIC, &start) != 0)
    {
        return 1;
    }

    // Stop the process if parallel execution
    // exceeds 60 seconds.!!!!!!!!!!!!!!!!!!!!!!!!

    alarm(60);

    atomic_store(&go, 1);


    // Wait for threads to finish

    for (int t = 0; t < N; t++)
    {
        if (pthread_join(threads[t], NULL) != 0)
        {
            return 1;
        }
    }


    // Stop timing

    if (clock_gettime(CLOCK_MONOTONIC, &end) != 0)
    {
        return 1;
    }

    alarm(0);

    if (getrusage(RUSAGE_SELF, &after) != 0)
    {
        usage_ok = 0;
    }

    double seconds =
        (double)(end.tv_sec - start.tv_sec)
        +
        (double)(end.tv_nsec - start.tv_nsec) / 1e9;


    // 7. Serial reference
    shared_t expected = {0};

    for (uint64_t i = 0; i < TOTAL_ITERS; i++)
    {
        uint64_t h = private_work(i, W);

        shared_work(&expected, h, C);
    }



    // 8. Correctness check

    uint64_t actual_hist_sum = 0;

    uint64_t expected_hist_sum = 0;

    int mismatched_buckets = 0;

    for (int j = 0; j < NBUCKETS; j++)
    {
        actual_hist_sum += S.hist[j];

        expected_hist_sum += expected.hist[j];

        if (S.hist[j] != expected.hist[j])
        {
            mismatched_buckets++;
        }
    }

    int ok = 1;

    if (S.total != expected.total)
    {
        ok = 0;
    }

    if (mismatched_buckets != 0)
    {
        ok = 0;
    }

    if (S.max_score != expected.max_score)
    {
        ok = 0;
    }

    if (operations[0] != (TOTAL_ITERS + 1) / 2 ||
        operations[1] != TOTAL_ITERS / 2)
    {
        ok = 0;
    }


    // 9. Minimum and maximum operations

    uint64_t ops_min = operations[0];

    uint64_t ops_max = operations[0];

    for (int t = 0; t < N; t++)
    {
        if (operations[t] < ops_min)
        {
            ops_min = operations[t];
        }

        if (operations[t] > ops_max)
        {
            ops_max = operations[t];
        }
    }



    // 10. Print results

    printf("\n===== RESULTS =====\n");

    printf("Time: %.6f seconds\n", seconds);

    printf("Expected total: %" PRIu64 "\n",
           expected.total);

    printf("Actual total: %" PRIu64 "\n",
           S.total);

    printf("Expected histogram: %" PRIu64 "\n",
           expected_hist_sum);

    printf("Actual histogram: %" PRIu64 "\n",
           actual_hist_sum);

    printf("Mismatched buckets: %d\n",
           mismatched_buckets);

    printf("Expected max: %" PRIu64 "\n",
           expected.max_score);

    printf("Actual max: %" PRIu64 "\n",
           S.max_score);

    printf("Thread 0 operations: %" PRIu64 "\n",
           operations[0]);

    printf("Thread 1 operations: %" PRIu64 "\n",
           operations[1]);


    // 11. CPU time and context switches

    if (usage_ok)
    {
        long voluntary =
            after.ru_nvcsw - before.ru_nvcsw;

        long involuntary =
            after.ru_nivcsw - before.ru_nivcsw;

        double user_time =
            (after.ru_utime.tv_sec - before.ru_utime.tv_sec)
            +
            (after.ru_utime.tv_usec - before.ru_utime.tv_usec)
            / 1e6;

        double system_time =
            (after.ru_stime.tv_sec - before.ru_stime.tv_sec)
            +
            (after.ru_stime.tv_usec - before.ru_stime.tv_usec)
            / 1e6;

        double cpu_time = user_time + system_time;

        printf("CPU time: %.6f seconds\n",
               cpu_time);

        printf("Task clock (fallback): %.3f ms\n",
               cpu_time * 1000);

        printf("Voluntary context switches: %ld\n",
               voluntary);

        printf("Involuntary context switches: %ld\n",
               involuntary);

        printf("Total context switches: %ld\n",
               voluntary + involuntary);
    }
    else
    {
        printf("Resource usage unavailable\n");
    }



    // 12. Final correctness result

    if (ok == 1)
    {
        printf("Correctness: PASS\n");
    }
    else
    {
        printf("Correctness: FAIL\n");
    }


    // Required CSV output

    printf(
        "CSV,%s,%d,%.1f,%d,%.6f,"
        "%" PRIu64 ",%" PRIu64 ",%d\n",
        LOCK_NAME,
        N,
        F,
        run,
        seconds,
        ops_min,
        ops_max,
        ok
    );


    // Detailed correctness results

    printf(
        "DETAIL,%s,%d,%d,"
        "%" PRIu64 ",%" PRIu64 ","
        "%" PRIu64 ",%" PRIu64 ","
        "%d,"
        "%" PRIu64 ",%" PRIu64 ",%d\n",
        LOCK_NAME,
        W,
        run,
        expected.total,
        S.total,
        expected_hist_sum,
        actual_hist_sum,
        mismatched_buckets,
        expected.max_score,
        S.max_score,
        ok
    );

    pthread_barrier_destroy(&barrier);

    return 0;
}