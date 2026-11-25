#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <inttypes.h>
#include <string.h>
#include <errno.h>
#include <pthread.h>
#include <stdatomic.h>
#include <time.h>
#include <sched.h>
#include <sys/resource.h>
#include <unistd.h>
#include <signal.h>

/* 1. Spin hint */
#ifdef USE_PAUSE
#include <immintrin.h>
#define SPIN_HINT() _mm_pause()
#else
#define SPIN_HINT() ((void)0)
#endif

#define MAX_THREADS 256

/* 2. Lock types for Task 5a */
enum {
    LOCK_TAS = 0,
    LOCK_TTAS,
    LOCK_BACKOFF,
    LOCK_TICKET,
    LOCK_MUTEX
};

static const char *lock_names[5] = {
    "tas",
    "ttas",
    "backoff",
    "ticket",
    "mutex"
};

static int lock_id = LOCK_TICKET;

/* 3. Lock variables (64-byte aligned so lock state is isolated from control flags) */
_Alignas(64) static atomic_flag tas_flag = ATOMIC_FLAG_INIT;
_Alignas(64) static atomic_int ttas_flag = 0;
_Alignas(64) static atomic_int backoff_flag = 0;

typedef struct {
    _Atomic uint64_t next_ticket;
    _Atomic uint64_t now_serving;
} ticket_lock_t;

_Alignas(64) static ticket_lock_t ticket_lock = {0, 0};
_Alignas(64) static pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;

static void take_lock(void) {
    switch (lock_id) {
        case LOCK_TAS:
            while (atomic_flag_test_and_set_explicit(
                       &tas_flag, memory_order_acquire)) {
                SPIN_HINT();
            }
            break;

        case LOCK_TTAS:
            while (1) {
                while (atomic_load_explicit(
                           &ttas_flag, memory_order_relaxed) == 1) {
                    SPIN_HINT();
                }
                if (atomic_exchange_explicit(
                        &ttas_flag, 1, memory_order_acquire) == 0) {
                    break;
                }
            }
            break;

        case LOCK_BACKOFF: {
            int delay = 16;
            while (1) {
                while (atomic_load_explicit(
                           &backoff_flag, memory_order_relaxed) == 1) {
                    SPIN_HINT();
                }
                if (atomic_exchange_explicit(
                        &backoff_flag, 1, memory_order_acquire) == 0) {
                    break;
                }
                for (int j = 0; j < delay; j++) {
                    SPIN_HINT();
                }
                if (delay < 1024) {
                    delay *= 2;
                }
            }
            break;
        }

        case LOCK_TICKET: {
            uint64_t my_ticket = atomic_fetch_add_explicit(
                &ticket_lock.next_ticket, 1, memory_order_relaxed);
            while (atomic_load_explicit(
                       &ticket_lock.now_serving, memory_order_acquire) != my_ticket) {
                SPIN_HINT();
            }
            break;
        }

        case LOCK_MUTEX:
            if (pthread_mutex_lock(&mutex) != 0) {
                abort();
            }
            break;
    }
}

static void release_lock(void) {
    switch (lock_id) {
        case LOCK_TAS:
            atomic_flag_clear_explicit(&tas_flag, memory_order_release);
            break;

        case LOCK_TTAS:
            atomic_store_explicit(&ttas_flag, 0, memory_order_release);
            break;

        case LOCK_BACKOFF:
            atomic_store_explicit(&backoff_flag, 0, memory_order_release);
            break;

        case LOCK_TICKET:
            atomic_fetch_add_explicit(
                &ticket_lock.now_serving, 1, memory_order_release);
            break;

        case LOCK_MUTEX:
            if (pthread_mutex_unlock(&mutex) != 0) {
                abort();
            }
            break;
    }
}

/* 4. Shared benchmark state (control flags isolated on their own cache lines) */
_Alignas(64) static uint64_t handoff_counter = 0;
_Alignas(64) static atomic_int go = 0;
_Alignas(64) static atomic_int stop = 0;

static volatile uint64_t *fs_counters = NULL;
static size_t fs_stride = 1;
static uint64_t fs_iters = 0;

typedef struct {
    int id;
    int cpu_start;
    int cpu_end;
    uint64_t ops;
    double end_time;
    double cpu_s;
    long switches;
    int usage_ok;
} worker_t;

static worker_t workers[MAX_THREADS];
static pthread_barrier_t barrier;

/* 5. Timing & helper functions */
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

static void timeout_handler(int signal_number) {
    (void)signal_number;
    const char msg[] = "PARALLEL_TIMEOUT\n";
    ssize_t written = write(STDERR_FILENO, msg, sizeof(msg) - 1);
    (void)written;
    _exit(124);
}

/* 6. Worker for Task 5a: Lock hand-off (2 threads, W=0, short critical section) */
static void *worker_handoff(void *arg) {
    worker_t *w = (worker_t *)arg;
    struct rusage before = {0}, after = {0};
    uint64_t count = 0;

    wait_barrier();

    while (atomic_load_explicit(&go, memory_order_acquire) == 0) {
        SPIN_HINT();
    }

    w->cpu_start = sched_getcpu();
    int u_ok = (getrusage(RUSAGE_THREAD, &before) == 0);

    while (atomic_load_explicit(&stop, memory_order_relaxed) == 0) {
        take_lock();
        handoff_counter++;
        release_lock();
        count++;
    }

    w->end_time = now_seconds();
    w->cpu_end = sched_getcpu();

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

/* 7. Worker for Task 5b: False sharing (no lock, volatile counter[tid]++) */
static void *worker_false_sharing(void *arg) {
    worker_t *w = (worker_t *)arg;
    struct rusage before = {0}, after = {0};
    volatile uint64_t *my_counter = &fs_counters[(size_t)w->id * fs_stride];

    wait_barrier();

    while (atomic_load_explicit(&go, memory_order_acquire) == 0) {
        SPIN_HINT();
    }

    w->cpu_start = sched_getcpu();
    int u_ok = (getrusage(RUSAGE_THREAD, &before) == 0);

    for (uint64_t i = 0; i < fs_iters; i++) {
        (*my_counter)++;
    }

    w->end_time = now_seconds();
    w->cpu_end = sched_getcpu();

    if (u_ok && getrusage(RUSAGE_THREAD, &after) == 0) {
        w->cpu_s = usage_seconds(after) - usage_seconds(before);
        w->switches = (after.ru_nvcsw - before.ru_nvcsw)
                    + (after.ru_nivcsw - before.ru_nivcsw);
        w->usage_ok = 1;
    } else {
        w->usage_ok = 0;
    }

    w->ops = fs_iters;
    return NULL;
}

/* Format observed CPU placements safely for CSV (semicolon-separated) */
static void format_cpu_ids(int N, char *buf, size_t buf_size) {
    size_t pos = 0;
    buf[0] = '\0';
    for (int t = 0; t < N; t++) {
        int n = snprintf(buf + pos, buf_size - pos, "%s%d->%d",
                         (t > 0) ? ";" : "",
                         workers[t].cpu_start,
                         workers[t].cpu_end);
        if (n < 0 || (size_t)n >= buf_size - pos) {
            break;
        }
        pos += (size_t)n;
    }
}

/* 8. Run Task 5a: Lock hand-off cost */
static int run_handoff(const char *lock_name, double duration_s, int run) {
    const int N = 2;

    lock_id = -1;
    for (int j = 0; j < 5; j++) {
        if (strcmp(lock_name, lock_names[j]) == 0) {
            lock_id = j;
            break;
        }
    }
    if (lock_id < 0) {
        fprintf(stderr, "Unknown lock: %s\n", lock_name);
        return 1;
    }
    if (duration_s <= 0.0 || duration_s > 30.0) {
        fprintf(stderr, "Invalid duration: %f\n", duration_s);
        return 1;
    }

    handoff_counter = 0;
    atomic_store_explicit(&go, 0, memory_order_relaxed);
    atomic_store_explicit(&stop, 0, memory_order_relaxed);
    memset(workers, 0, sizeof(workers));

    if (pthread_barrier_init(&barrier, NULL, (unsigned int)(N + 1)) != 0) {
        return 1;
    }

    pthread_t threads[2];
    for (int t = 0; t < N; t++) {
        workers[t].id = t;
        if (pthread_create(&threads[t], NULL, worker_handoff, &workers[t]) != 0) {
            return 1;
        }
    }

    wait_barrier();

    struct timespec start_ts;
    if (clock_gettime(CLOCK_MONOTONIC, &start_ts) != 0) {
        return 1;
    }
    double start_time = (double)start_ts.tv_sec + (double)start_ts.tv_nsec / 1e9;

    alarm(60);
    atomic_store_explicit(&go, 1, memory_order_release);

    struct timespec deadline = start_ts;
    long long add_ns = (long long)(duration_s * 1e9);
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
    if (rc != 0) {
        return 1;
    }

    atomic_store_explicit(&stop, 1, memory_order_release);

    for (int t = 0; t < N; t++) {
        if (pthread_join(threads[t], NULL) != 0) {
            return 1;
        }
    }
    alarm(0);
    pthread_barrier_destroy(&barrier);

    double seconds = 0.0;
    double total_cpu_s = 0.0;
    long total_switches = 0;
    int all_usage_ok = 1;

    for (int t = 0; t < N; t++) {
        double dt = workers[t].end_time - start_time;
        if (dt > seconds) seconds = dt;
        if (workers[t].usage_ok) {
            total_cpu_s += workers[t].cpu_s;
            total_switches += workers[t].switches;
        } else {
            all_usage_ok = 0;
        }
    }

    uint64_t ops_total = workers[0].ops + workers[1].ops;
    int ok = (ops_total > 0 && handoff_counter == ops_total);
    double ns_per_handoff = (ops_total > 0) ? ((seconds * 1e9) / (double)ops_total) : 0.0;

    char cpu_ids[128];
    format_cpu_ids(N, cpu_ids, sizeof(cpu_ids));

    char cpu_str[32] = "NA";
    char sw_str[32] = "NA";
    if (all_usage_ok) {
        snprintf(cpu_str, sizeof(cpu_str), "%.6f", total_cpu_s);
        snprintf(sw_str, sizeof(sw_str), "%ld", total_switches);
    }

    printf("Task5a | Lock=%s | Run=%d | Time=%.6f s | Ops=%" PRIu64
           " (T0=%" PRIu64 ", T1=%" PRIu64 ") | ns/handoff=%.3f | CPUs=%s | Status=%s\n",
           lock_name, run, seconds, ops_total,
           workers[0].ops, workers[1].ops,
           ns_per_handoff, cpu_ids, ok ? "PASS" : "FAIL");

    printf("CSV5A,%s,%d,%d,%.6f,%" PRIu64 ",%" PRIu64 ",%" PRIu64 ",%.3f,%s,%s,%s,%d\n",
           lock_name, N, run, seconds, ops_total,
           workers[0].ops, workers[1].ops,
           ns_per_handoff, cpu_str, sw_str, cpu_ids, ok);

    return ok ? 0 : 2;
}

/* 9. Run Task 5b: False sharing (packed vs. padded) */
static int run_false_sharing(int padded, int N, uint64_t iters, int run) {
    if (N < 1 || N > MAX_THREADS || iters == 0) {
        fprintf(stderr, "Invalid parameters for Task 5b.\n");
        return 1;
    }

    long line_size = sysconf(_SC_LEVEL1_DCACHE_LINESIZE);
    if (line_size < (long)sizeof(uint64_t) || (line_size % (long)sizeof(uint64_t)) != 0) {
        line_size = 64;
    }

    fs_stride = padded ? (size_t)(line_size / (long)sizeof(uint64_t)) : 1;
    fs_iters = iters;

    size_t total_elems = (size_t)N * fs_stride;
    size_t alloc_bytes = total_elems * sizeof(uint64_t);
    if (alloc_bytes < (size_t)line_size) {
        alloc_bytes = (size_t)line_size;
    }

    void *raw_mem = NULL;
    if (posix_memalign(&raw_mem, (size_t)line_size, alloc_bytes) != 0) {
        perror("posix_memalign");
        return 1;
    }
    memset(raw_mem, 0, alloc_bytes);
    fs_counters = (volatile uint64_t *)raw_mem;

    atomic_store_explicit(&go, 0, memory_order_relaxed);
    memset(workers, 0, sizeof(workers));

    if (pthread_barrier_init(&barrier, NULL, (unsigned int)(N + 1)) != 0) {
        free(raw_mem);
        return 1;
    }

    pthread_t threads[MAX_THREADS];
    for (int t = 0; t < N; t++) {
        workers[t].id = t;
        if (pthread_create(&threads[t], NULL, worker_false_sharing, &workers[t]) != 0) {
            free(raw_mem);
            return 1;
        }
    }

    wait_barrier();
    double start_time = now_seconds();
    alarm(60);
    atomic_store_explicit(&go, 1, memory_order_release);

    for (int t = 0; t < N; t++) {
        if (pthread_join(threads[t], NULL) != 0) {
            free(raw_mem);
            return 1;
        }
    }
    alarm(0);
    pthread_barrier_destroy(&barrier);

    double seconds = 0.0;
    double total_cpu_s = 0.0;
    long total_switches = 0;
    int all_usage_ok = 1;
    int ok = 1;

    for (int t = 0; t < N; t++) {
        double dt = workers[t].end_time - start_time;
        if (dt > seconds) seconds = dt;
        if (workers[t].usage_ok) {
            total_cpu_s += workers[t].cpu_s;
            total_switches += workers[t].switches;
        } else {
            all_usage_ok = 0;
        }
        if (fs_counters[(size_t)t * fs_stride] != iters) {
            ok = 0;
        }
    }

    double ns_per_inc = (seconds * 1e9) / (double)iters;
    const char *variant = padded ? "padded" : "packed";

    char cpu_ids[512];
    format_cpu_ids(N, cpu_ids, sizeof(cpu_ids));

    char cpu_str[32] = "NA";
    char sw_str[32] = "NA";
    if (all_usage_ok) {
        snprintf(cpu_str, sizeof(cpu_str), "%.6f", total_cpu_s);
        snprintf(sw_str, sizeof(sw_str), "%ld", total_switches);
    }

    printf("Task5b | Variant=%s | N=%d | Line=%ld B | Iters=%" PRIu64
           " | Run=%d | Time=%.6f s | ns/inc=%.3f | CPUs=%s | Status=%s\n",
           variant, N, line_size, iters, run,
           seconds, ns_per_inc, cpu_ids, ok ? "PASS" : "FAIL");

    printf("CSV5B,%s,%d,%ld,%" PRIu64 ",%d,%.6f,%.3f,%s,%s,%s,%d\n",
           variant, N, line_size, iters, run,
           seconds, ns_per_inc, cpu_str, sw_str, cpu_ids, ok);

    free(raw_mem);
    fs_counters = NULL;
    return ok ? 0 : 2;
}

int main(int argc, char *argv[]) {
    if (argc < 5) {
        fprintf(stderr,
                "Usage:\n"
                "  %s handoff <lock> <duration_s> <run>\n"
                "  %s packed  <N> <iters_per_thread> <run>\n"
                "  %s padded  <N> <iters_per_thread> <run>\n",
                argv[0], argv[0], argv[0]);
        return 1;
    }

    signal(SIGALRM, timeout_handler);

    int ret = 1;
    if (strcmp(argv[1], "handoff") == 0) {
        ret = run_handoff(argv[2], strtod(argv[3], NULL), atoi(argv[4]));
    } else if (strcmp(argv[1], "packed") == 0) {
        ret = run_false_sharing(0, atoi(argv[2]), strtoull(argv[3], NULL, 10), atoi(argv[4]));
    } else if (strcmp(argv[1], "padded") == 0) {
        ret = run_false_sharing(1, atoi(argv[2]), strtoull(argv[3], NULL, 10), atoi(argv[4]));
    } else {
        fprintf(stderr, "Unknown mode: %s\n", argv[1]);
        ret = 1;
    }

    pthread_mutex_destroy(&mutex);
    return ret;
}