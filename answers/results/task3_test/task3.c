#define _POSIX_C_SOURCE 200809L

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


// 1. Spin hint

#ifdef USE_PAUSE

#include <immintrin.h>
#define SPIN_HINT() _mm_pause()

#else

#define SPIN_HINT() ((void)0)

#endif


#define C 64
#define MAX_THREADS 256

#define FAIR_SCORE 1469598103934665603ULL


// 2. Lock types
enum
{
    TAS,
    TTAS,
    BACKOFF,
    TICKET,
    MUTEX
};

const char *lock_names[] =
{
    "tas",
    "ttas",
    "backoff",
    "ticket",
    "mutex"
};

int lock_id;


// 3. Lock variables

atomic_flag tas_flag = ATOMIC_FLAG_INIT;

atomic_int ttas_flag = 0;

atomic_int backoff_flag = 0;

atomic_uint next_ticket = 0;

atomic_uint now_serving = 0;

pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;


// 4. Acquire a lock

void take_lock(void)
{
    switch (lock_id)
    {
        // TAS implemontation  ! here todo: initation goees
     

        case TAS:

            while (
                atomic_flag_test_and_set_explicit(
                    &tas_flag,
                    memory_order_acquire
                )
            )
            {
                SPIN_HINT();
            }

            break;


        // TTAS


        case TTAS:

            while (1)
            {
                while (
                    atomic_load_explicit(
                        &ttas_flag,
                        memory_order_relaxed
                    ) == 1
                )
                {
                    SPIN_HINT();
                }

                if (
                    atomic_exchange_explicit(
                        &ttas_flag,
                        1,
                        memory_order_acquire
                    ) == 0
                )
                {
                    break;
                }

                SPIN_HINT();
            }

            break;



        // TTAS + Backoff
        case BACKOFF:
        {
            int delay = 16;

            while (1)
            {
                while (
                    atomic_load_explicit(
                        &backoff_flag,
                        memory_order_relaxed
                    ) == 1
                )
                {
                    SPIN_HINT();
                }

                if (
                    atomic_exchange_explicit(
                        &backoff_flag,
                        1,
                        memory_order_acquire
                    ) == 0
                )
                {
                    break;
                }

                for (int j = 0; j < delay; j++)
                {
                    SPIN_HINT();
                }

                if (delay < 1024)
                {
                    delay *= 2;
                }
            }

            break;
        }



        // Ticket lock

        case TICKET:
        {
            unsigned int my_ticket =
                atomic_fetch_add_explicit(
                    &next_ticket,
                    1,
                    memory_order_relaxed
                );

            while (
                atomic_load_explicit(
                    &now_serving,
                    memory_order_acquire
                ) != my_ticket
            )
            {
                SPIN_HINT();
            }

            break;
        }


     
        // pthread mutex lock :D OOOKAAAY , deghat mikoni ?
        case MUTEX:

            if (pthread_mutex_lock(&mutex) != 0)
            {
                abort();
            }

            break;
    }
}



// 5. Release a lock
void release_lock(void)
{
    switch (lock_id)
    {
        case TAS:

            atomic_flag_clear_explicit(
                &tas_flag,
                memory_order_release
            );

            break;


        case TTAS:

            atomic_store_explicit(
                &ttas_flag,
                0,
                memory_order_release
            );

            break;


        case BACKOFF:

            atomic_store_explicit(
                &backoff_flag,
                0,
                memory_order_release
            );

            break;


        case TICKET:

            atomic_fetch_add_explicit(
                &now_serving,
                1,
                memory_order_release
            );

            break;


        case MUTEX:

            if (pthread_mutex_unlock(&mutex) != 0)
            {
                abort();
            }

            break;
    }
}



// 6. Shared benchmark variables
shared_t S = {0};

int N;
int W;
int fairness;

uint64_t iterations;

uint64_t counts[MAX_THREADS] = {0};

pthread_barrier_t barrier;

atomic_int go = 0;

atomic_int stop = 0;



// 7. Worker function

void *worker(void *arg)
{
    int id = *(int *)arg;

    uint64_t count = 0;

    pthread_barrier_wait(&barrier);

    while (atomic_load(&go) == 0)
    {
        SPIN_HINT();
    }


    // Fairness experiment: approximately 1 second(s) !

    if (fairness)
    {
        while (atomic_load(&stop) == 0)
        {
            take_lock();

            shared_work(&S, FAIR_SCORE, C);

            release_lock();

            count++;
        }
    }


    // Fixed-work experiment

    else
    {
        for (
            uint64_t i = id;
            i < iterations;
            i += N
        )
        {
            uint64_t h = private_work(i, W);

            take_lock();

            shared_work(&S, h, C);

            release_lock();

            count++;
        }
    }

    counts[id] = count;

    return NULL;
}


// 8. Timeout handler

void timeout_handler(int signal_number)
{
    (void)signal_number;

    const char msg[] = "PARALLEL_TIMEOUT\n";

    (void)write(
        STDERR_FILENO,
        msg,
        sizeof(msg) - 1
    );

    _exit(124);
}




// 9. Time measurement functions

double elapsed(
    struct timespec start,
    struct timespec end
)
{
    return
        (double)(end.tv_sec - start.tv_sec)
        +
        (double)(end.tv_nsec - start.tv_nsec) / 1e9;
}


double usage_seconds(struct rusage r)
{
    return
        r.ru_utime.tv_sec
        +
        r.ru_utime.tv_usec / 1e6
        +
        r.ru_stime.tv_sec
        +
        r.ru_stime.tv_usec / 1e6;
}




int main(int argc, char *argv[])
{
    if (argc != 7)
    {
        fprintf(
            stderr,
            "Usage: %s mode lock N W run iterations\n",
            argv[0]
        );

        return 1;
    }


    // Select experiment mode

    int serial = strcmp(argv[1], "serial") == 0;

    fairness = strcmp(argv[1], "fair") == 0;

    if (
        !serial &&
        !fairness &&
        strcmp(argv[1], "fixed") != 0
    )
    {
        return 1;
    }


    // Select lock

    lock_id = -1;

    for (int j = 0; j < 5; j++)
    {
        if (strcmp(argv[2], lock_names[j]) == 0)
        {
            lock_id = j;
        }
    }


    // Read parameters

    N = atoi(argv[3]);

    W = atoi(argv[4]);

    int run = atoi(argv[5]);

    iterations = strtoull(argv[6], NULL, 10);


    // Validate parameters

    if (N < 1 || N > MAX_THREADS || run < 1)
    {
        return 1;
    }

    if (serial)
    {
        if (
            N != 1 ||
            strcmp(argv[2], "serial") != 0
        )
        {
            return 1;
        }
    }
    else if (lock_id < 0)
    {
        return 1;
    }

    if (fairness)
    {
        if (W != 0)
        {
            return 1;
        }
    }
    else if (
        (W != 1 && W != 10) ||
        iterations == 0
    )
    {
        return 1;
    }


    // Target serial fraction

    const char *F =
        fairness ? "NA" :
        (W == 1 ? "0.5" : "0.1");


    printf(
        "Mode=%s Lock=%s N=%d W=%d Run=%d\n",
        argv[1], argv[2], N, W, run
    );

    fflush(stdout);

    signal(SIGALRM, timeout_handler);


  
    // 11. Create worker threads

    pthread_t threads[MAX_THREADS];

    int ids[MAX_THREADS];

    if (!serial)
    {
        if (
            pthread_barrier_init(
                &barrier,
                NULL,
                N + 1
            ) != 0
        )
        {
            return 1;
        }

        for (int t = 0; t < N; t++)
        {
            ids[t] = t;

            if (
                pthread_create(
                    &threads[t],
                    NULL,
                    worker,
                    &ids[t]
                ) != 0
            )
            {
                return 1;
            }
        }

        pthread_barrier_wait(&barrier);
    }


    // 12. Start measurement

    struct timespec start, end;

    struct rusage before = {0};

    struct rusage after = {0};

    int usage_ok =
        getrusage(RUSAGE_SELF, &before) == 0;

    if (
        clock_gettime(
            CLOCK_MONOTONIC,
            &start
        ) != 0
    )
    {
        return 1;
    }

    alarm(60);


    // Serial execution: no lock

    if (serial)
    {
        for (uint64_t i = 0; i < iterations; i++)
        {
            uint64_t h = private_work(i, W);

            shared_work(&S, h, C);
        }

        counts[0] = iterations;
    }


    // Parallel execution

    else
    {
        atomic_store(&go, 1);

        if (fairness)
        {
            struct timespec deadline = start;

            deadline.tv_sec++;

            int rc;

            do
            {
                rc = clock_nanosleep(
                    CLOCK_MONOTONIC,
                    TIMER_ABSTIME,
                    &deadline,
                    NULL
                );

            } while (rc == EINTR);

            if (rc != 0)
            {
                return 1;
            }

            atomic_store(&stop, 1);
        }

        for (int t = 0; t < N; t++)
        {
            if (
                pthread_join(
                    threads[t],
                    NULL
                ) != 0
            )
            {
                return 1;
            }
        }
    }


    // Stop measurement

    if (
        clock_gettime(
            CLOCK_MONOTONIC,
            &end
        ) != 0
    )
    {
        return 1;
    }

    alarm(0);

    if (getrusage(RUSAGE_SELF, &after) != 0)
    {
        usage_ok = 0;
    }

    double seconds = elapsed(start, end);


  
    // 13. Count operation

    uint64_t ops_total = 0;

    uint64_t ops_min = counts[0];

    uint64_t ops_max = counts[0];

    long double sum_squares = 0;

    int ok = 1;

    for (int t = 0; t < N; t++)
    {
        uint64_t x = counts[t];

        ops_total += x;

        if (x < ops_min)
        {
            ops_min = x;
        }

        if (x > ops_max)
        {
            ops_max = x;
        }

        sum_squares += (long double)x * x;


        // Fixed-work operation count check

        if (!fairness)
        {
            uint64_t expected_count =
                iterations / N
                +
                ((uint64_t)t < iterations % N);

            if (x != expected_count)
            {
                ok = 0;
            }
        }

        printf(
            "THREAD,%d,%" PRIu64 "\n",
            t,
            x
        );
    }


    // 14. Correctness reference=

    shared_t expected = {0};

    if (fairness)
    {
        shared_t one = {0};

        shared_work(&one, FAIR_SCORE, C);

        for (int j = 0; j < NBUCKETS; j++)
        {
            expected.hist[j] =
                one.hist[j] * ops_total;
        }

        expected.total = ops_total;

        if (ops_total > 0)
        {
            expected.max_score = FAIR_SCORE;
        }
        else
        {
            ok = 0;
        }
    }
    else
    {
        for (uint64_t i = 0; i < iterations; i++)
        {
            uint64_t h = private_work(i, W);

            shared_work(&expected, h, C);
        }
    }


    
    // 15. Correctness check
    

    uint64_t expected_hist = 0;

    uint64_t actual_hist = 0;

    int mismatch = 0;

    for (int j = 0; j < NBUCKETS; j++)
    {
        expected_hist += expected.hist[j];

        actual_hist += S.hist[j];

        if (expected.hist[j] != S.hist[j])
        {
            mismatch++;
        }
    }

    if (
        S.total != expected.total ||
        S.max_score != expected.max_score ||
        mismatch != 0
    )
    {
        ok = 0;
    }


    
    // 16. Resource measurements
    

    char cpu[32] = "NA";

    char switches[32] = "NA";

    char ratio[32] = "NA";

    char jain[32] = "NA";

    if (usage_ok)
    {
        double cpu_time =
            usage_seconds(after)
            -
            usage_seconds(before);

        long context_switches =
            (after.ru_nvcsw - before.ru_nvcsw)
            +
            (after.ru_nivcsw - before.ru_nivcsw);

        snprintf(
            cpu,
            sizeof(cpu),
            "%.6f",
            cpu_time
        );

        snprintf(
            switches,
            sizeof(switches),
            "%ld",
            context_switches
        );
    }


    
    // 17. Fairness calculations
    

    if (fairness && ops_total > 0)
    {
        if (ops_min == 0)
        {
            strcpy(ratio, "inf");
        }
        else
        {
            snprintf(
                ratio,
                sizeof(ratio),
                "%.6f",
                (double)ops_max / ops_min
            );
        }

        long double J =
            (long double)ops_total * ops_total
            /
            (N * sum_squares);

        snprintf(
            jain,
            sizeof(jain),
            "%.9Lf",
            J
        );
    }


    
    // 18. Print 
    

    printf("Time: %.6f s\n", seconds);

    printf(
        "Expected total: %" PRIu64
        " Actual total: %" PRIu64 "\n",
        expected.total,
        S.total
    );

    printf(
        "Expected histogram: %" PRIu64
        " Actual histogram: %" PRIu64 "\n",
        expected_hist,
        actual_hist
    );

    printf(
        "Mismatched buckets: %d\n",
        mismatch
    );

    printf(
        "Expected max: %" PRIu64
        " Actual max: %" PRIu64 "\n",
        expected.max_score,
        S.max_score
    );

    printf(
        "CPU time (task-clock fallback, s): %s\n",
        cpu
    );

    printf(
        "Context switches: %s\n",
        switches
    );

    printf(
        "Max/min: %s\nJain: %s\n",
        ratio,
        jain
    );

    printf(
        "Correctness: %s\n",
        ok ? "PASS" : "FAIL"
    );


    // Standard CSV output

    printf(
        "CSV,%s,%d,%s,%d,%.6f,"
        "%" PRIu64 ",%" PRIu64 ",%d\n",
        argv[2],
        N,
        F,
        run,
        seconds,
        ops_min,
        ops_max,
        ok
    );


    // Additional metrics

    printf(
        "METRICS,"
        "%" PRIu64 ","
        "%" PRIu64 ","
        "%" PRIu64 ","
        "%" PRIu64 ","
        "%" PRIu64 ","
        "%d,"
        "%" PRIu64 ","
        "%" PRIu64 ","
        "%s,%s,%s,%s\n",
        ops_total,
        expected.total,
        S.total,
        expected_hist,
        actual_hist,
        mismatch,
        expected.max_score,
        S.max_score,
        cpu,
        switches,
        ratio,
        jain
    );


    // Free synchronization resources

    if (!serial)
    {
        pthread_barrier_destroy(&barrier);
    }

    pthread_mutex_destroy(&mutex);

    return 0;
}