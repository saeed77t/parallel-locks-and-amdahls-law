# Parallel Locks, Contention, Cache Effects, and Amdahl's Law (HW1)

An experimental systems study in **C11 + POSIX Threads (`pthreads`)** investigating data races, compiler/CPU memory-ordering hazards in Peterson's algorithm, mutual-exclusion lock designs (`TAS`, `TTAS`, `TTAS + Exponential Backoff`, `Ticket Lock`, `pthread_mutex_t`), strong scaling against Amdahl's Law and the Karp-Flatt metric, cache-hierarchy lock hand-off latency, and 64-byte false sharing.

---

## Table of Contents

1. [Repository Layout](#1-repository-layout)
2. [Hardware & Execution Environment](#2-hardware--execution-environment)
3. [Build System, Compiler Flags & Usage](#3-build-system-compiler-flags--usage)
4. [Code Architecture & Function Reference](#4-code-architecture--function-reference)
5. [Experimental Results & Analysis](#5-experimental-results--analysis)
   - [Task 1a — Calibration & Serial Baseline](#task-1a--calibration--serial-baseline)
   - [Task 1b — Baseline Race Without a Lock](#task-1b--baseline-race-without-a-lock)
   - [Task 2 — Peterson's 2-Thread Lock (`plain`, `volatile`, `atomic`)](#task-2--petersons-2-thread-lock-plain-volatile-atomic)
   - [Task 3 — Lock Zoo (`TAS`, `TTAS`, `Backoff`, `Ticket`, `Mutex`)](#task-3--lock-zoo-tas-ttas-backoff-ticket-mutex)
   - [Task 4 — Strong-Scaling Amdahl Sweep](#task-4--strong-scaling-amdahl-sweep)
   - [Task 5 — Cache Hierarchy Hand-Off & False Sharing](#task-5--cache-hierarchy-hand-off--false-sharing)
6. [Pre-Task-4 Predictions vs. Reality](#6-pre-task-4-predictions-vs-reality)

---

## 1. Repository Layout

| Path | Description |
|---|---|
| [`hw1(rerun)/`](hw1%28rerun%29/) | **Primary clean modular suite** with `Makefile`, C11 sources (`benchmark.h`, `task1a.c`–`task5.c`), automated `taskset`-pinned runners (`run_task1a.sh`–`run_task5.sh`), IEEE-style Matplotlib plotters (`plots_task1a.py`–`plots_task5.py`), preserved pre-Task-4 [`predictions.txt`](hw1%28rerun%29/predictions.txt), and full [`results/`](hw1%28rerun%29/results/). |
| [`answers/`](answers/) | Earlier experimental scripts, initial C prototypes, raw logs, and draft notes (`myreport.txt`, `Predictions_Beofre_task4.txt`). |
| [`lesson1.c`](lesson1.c) | Initial warmup snippet. |

---

## 2. Hardware & Execution Environment

All benchmarks in [`hw1(rerun)/results/`](hw1%28rerun%29/results/) were compiled and executed inside an **Ubuntu 22.04 Docker container** (`gcc 11.4.0`, `x86_64`) running on the **WSL2 Linux kernel (`6.18.33.2-microsoft-standard-WSL2`)** over a Microsoft Hyper-V virtualization boundary:

| Property | Measured Value (`lscpu` / `lscpu -e` / `getconf`) |
|---|---|
| **CPU Model** | Intel Core i7-7700HQ @ 2.80 GHz (Kaby Lake, uniform cores — no P/E hybrid split) |
| **Topology** | **4 physical cores / 8 hardware threads (`H = 8`, `2H = 16`)**, 1 socket, 1 NUMA node (`CPU 0–7`) |
| **SMT Mapping** | Core 0: `(0,1)`, Core 1: `(2,3)`, Core 2: `(4,5)`, Core 3: `(6,7)` |
| **Caches** | L1d: 128 KiB (4×32 KiB, 64 B line), L1i: 128 KiB (4×32 KiB), L2: 1 MiB (4×256 KiB), L3: 6 MiB (shared) |
| **Governor & `perf`** | `scaling_governor` and hardware/software `perf` events are blocked inside the Docker/WSL2 boundary; per-thread CPU time and voluntary + involuntary context switches are measured via `getrusage(RUSAGE_THREAD)` (`RUSAGE_SELF` for serial baselines). |

**Topology-Aware CPU Pinning (`taskset -c`):**
- `N = 1`: `0` (single logical CPU)
- `N = 2`: `0,2` (two distinct physical cores — avoids SMT sibling distortion)
- `N = 4`: `0,2,4,6` (all four physical cores, one thread per core)
- `N = 8 (H)` and `N = 16 (2H)`: `0,1,2,3,4,5,6,7` (all 8 hardware threads)
- **Task 5a placement masks**: SMT siblings `0,1` | Different cores (same socket) `0,2` | Different socket/NUMA `N/A` (single socket) | Unpinned (OS default)

---

## 3. Build System, Compiler Flags & Usage

From [`hw1(rerun)/`](hw1%28rerun%29/):

```bash
# 1. Compile all 9 binaries into build/ (0 warnings)
make

# 2. Extract GCC -O2 assembly into results/asm/ & verify FNV-1a prime 1099511628211
make assembly

# 3. Run the complete Tasks 1a–5 parameter sweep (3 reps ordinary, 10 reps Task 2)
make sweep

# 4. Regenerate all summary CSVs, tables, and IEEE-style PNG/SVG/PDF plots
make plots

# Optional: fast smoke test isolated into results/task*_test/ & results/plots_test/
make test

# Remove compiled binaries
make clean
```

### Compiler Flags Justification
- `-std=c11`: Enables standardized `<stdatomic.h>` (`atomic_flag`, `atomic_int`, `_Atomic uint64_t`, `memory_order_*`) and `_Alignas(64)` cache-line isolation.
- `-O2`: Standard production optimization without `-ffast-math` (forbidden) and without eliminating `private_work` (protected via `volatile uint64_t sink`). Also exposes real `-O2` compiler reordering/hoisting hazards in Task 2.
- `-pthread`: Links POSIX threads (`pthread_create`, `pthread_barrier_t`, `pthread_mutex_t`) and sets thread-safe preprocessor macros.
- `-Wall -Wextra`: Enforces clean diagnostics across all 9 compiled binaries (0 warnings).
- `-DUSE_PAUSE`: Expands `SPIN_HINT()` to `_mm_pause()` (`rep nop` on x86-64) via `<immintrin.h>` to mitigate SMT pipeline stalls and memory-order violations during spinning; omitted intentionally in `build/task3_nopause` to measure its impact.
- `-lm`: Links `fabs()` for $W$-selection in `task1a`.

---

## 4. Code Architecture & Function Reference

### [`benchmark.h`](hw1%28rerun%29/benchmark.h) — Core Deterministic Workload
- `shared_t`: Unpadded shared state containing `uint64_t hist[64]`, `uint64_t total`, and `uint64_t max_score` (`528` bytes total — intentionally spans multiple 64-byte cache lines).
- `splitmix64(uint64_t *s)`: Deterministic 64-bit PRNG advancing `*s` by `0x9E3779B97F4A7C15ULL` and mixing high/low bits.
- `private_work(uint64_t i, int W)`: Generates a per-iteration token via `splitmix64`, then runs `W` rounds of FNV-1a 64-bit byte hashing (`offset=1469598103934665603ULL`, `prime=1099511628211ULL`) over the 8-byte token. Uses a `volatile uint64_t sink` accumulator so `-O2` cannot dead-code-eliminate the loop.
- `shared_work(shared_t *S, uint64_t h, int C)`: Advances a 64-bit LCG (`6364136223846793005ULL * x + 1442695040888963407ULL`) `C` times (`C = 64`), increments `S->hist[x >> 58]`, increments `S->total`, and updates `S->max_score = max(S->max_score, h)`.

### [`task1a.c`](hw1%28rerun%29/task1a.c), [`run_task1a.sh`](hw1%28rerun%29/run_task1a.sh), [`plots_task1a.py`](hw1%28rerun%29/plots_task1a.py)
- `now_seconds()`, `measure_private(W, cal_iters)`, `measure_shared(W, cal_iters)`, `median_of()`: Scans `W = 0..12` across 3 repetitions (`2,000,000` iterations each) to measure $T_{\text{private}}(W)$, $T_{\text{shared}}(64)$, and the serial critical fraction:
  $$F_{\text{measured}}(W) = \frac{T_{\text{shared}}}{T_{\text{private}}(W) + T_{\text{shared}}}$$
- Selects `W50` and `W10` minimizing $|F_{\text{measured}} - F_{\text{target}}|$, writes `results/task1a/calibrated_W.env` (`W50=1`, `W10=9`), runs 3 serial baselines of `16,000,000` iterations for each $F$ on `taskset -c 0`, and verifies `T_serial >= 2.0 s`.

### [`task1b.c`](hw1%28rerun%29/task1b.c), [`run_task1b.sh`](hw1%28rerun%29/run_task1b.sh), [`plots_task1b.py`](hw1%28rerun%29/plots_task1b.py)
- `volatile_shared_t` & `shared_work_no_lock()`: Same layout and logic as `shared_t`/`shared_work`, with `volatile` fields to prevent compiler caching while intentionally omitting synchronization.
- `save_reference()` / `load_reference()`: Generates and compares deterministic serial reference outputs (`results/refs/ref_W*_C*.txt`).
- Sweeps all 4 `(W, C)` combinations (`W ∈ {1, 9}`, `C ∈ {64, 16}`) across `N ∈ {2, 4, 8}` (`36` runs) with `taskset` pinning and quantifies lost increments and histogram sum corruption.

### [`task2.c`](hw1%28rerun%29/task2.c), [`run_task2.sh`](hw1%28rerun%29/run_task2.sh), [`plots_task2.py`](hw1%28rerun%29/plots_task2.py)
- Compiles one source into three binaries via `-DVARIANT={0,1,2}`:
  - `task2_plain` (`VARIANT=0`): Plain `int occupied[2]` and `int last`.
  - `task2_volatile` (`VARIANT=1`): `volatile int occupied[2]` and `volatile int last`.
  - `task2_atomic` (`VARIANT=2`): C11 `atomic_int occupied[2]` and `atomic_int last` with `memory_order_seq_cst` plus `SPIN_HINT()`.
- `peterson_lock(int id)` / `peterson_unlock(int id)`: Standard 2-thread Peterson entry/exit protocol using `_Alignas(64)` isolation between `occupied[0]`, `occupied[1]`, and `last`.
- Runs 10 repetitions at `N = 2`, `W = 1` (`F = 0.5`), `16,000,000` total iterations with a `60 s` `SIGALRM` timeout guard (`timeout_handler`).

### [`task3.c`](hw1%28rerun%29/task3.c), [`run_task3.sh`](hw1%28rerun%29/run_task3.sh), [`plots_task3.py`](hw1%28rerun%29/plots_task3.py)
- Implements 5 cache-line-isolated (`_Alignas(64)`) locks in `take_lock()` / `release_lock()`:
  1. `tas`: `atomic_flag_test_and_set_explicit(..., memory_order_acquire)` + `SPIN_HINT()`.
  2. `ttas`: Relaxed read-spin (`atomic_load_explicit(..., memory_order_relaxed)`) before `atomic_exchange_explicit(..., memory_order_acquire)`.
  3. `backoff`: TTAS with exponential `SPIN_HINT()` delay (`16` to `1024`) plus `__asm__ volatile("" ::: "memory")` so `-O2` cannot delete the delay loop when `-DUSE_PAUSE` is absent.
  4. `ticket`: 64-bit `_Atomic uint64_t next_ticket` and `now_serving` on separate 64-byte cache lines (`atomic_fetch_add_explicit(..., memory_order_relaxed)` + `acquire` polling + `release` increment).
  5. `mutex`: `pthread_mutex_lock` / `pthread_mutex_unlock`.
- Benchmarks **3a** uncontended cost (`N=1, F=0.1`), **3b** 1-second fairness (`W=0, N ∈ {8, 16}`, logging per-thread operation counts into `thread_counts.csv` and computing Jain's Fairness Index $J$ and `max/min`), and **TTAS `PAUSE` vs. No-Pause** (`F=0.1, N ∈ {8, 16}`).

### [`task4.c`](hw1%28rerun%29/task4.c), [`run_task4.sh`](hw1%28rerun%29/run_task4.sh), [`plots_task4.py`](hw1%28rerun%29/plots_task4.py)
- Runs the full strong-scaling sweep across all 5 locks × `F ∈ {0.5, 0.1}` × `N ∈ {1, 2, 4, 8, 16}` (`150` parallel runs + `6` serial baselines), `taskset`-pinned with `60 s` timeout guards.
- Computes speedup $S(N) = T_{\text{serial}} / T_{\text{lock}}(N)$, hardware-capped Amdahl bounds ($N_{\text{eff}} = \min(N, H)$), Karp-Flatt serial fraction $e(N) = \frac{1/S(N) - 1/N}{1 - 1/N}$ for $2 \le N \le H$, and `getrusage(RUSAGE_THREAD)` worker CPU time and context switches.

### [`task5.c`](hw1%28rerun%29/task5.c), [`run_task5.sh`](hw1%28rerun%29/run_task5.sh), [`plots_task5.py`](hw1%28rerun%29/plots_task5.py)
- `run_handoff()`: 2-thread Ticket-lock ping-pong for `1.0 s` (`W = 0`) measuring `ns/handoff` and observed CPU IDs (`sched_getcpu()`) across `smt_siblings` (`0,1`), `diff_cores` (`0,2`), and `unpinned`.
- `run_false_sharing()`: Lock-free `200,000,000` increments per thread across `N ∈ {2, 4, 8}` comparing `packed` (`stride = 1`, 8 B apart on one 64 B cache line) vs. `padded` (`stride = line_size / 8 = 8`, 64 B apart), reporting both `per_thread_ns_per_inc` and `agg_ns_per_inc`.

---

## 5. Experimental Results & Analysis

### Task 1a — Calibration & Serial Baseline

Scanning `W = 0..12` shows `private_work` scaling linearly at ~80–85 ns per `W` step while `shared_work(64)` remains nearly flat (~80–91 ns):

| `W` | `T_private` (ns) | `T_shared(64)` (ns) | `F_measured` | Role |
|---:|---:|---:|---:|---|
| 0 | 12.048 | 80.013 | 0.8691 | Baseline overhead |
| **1** | **82.517** | **89.355** | **0.5199** | **Selected `W50` (`F ≈ 0.5`)** |
| 2 | 157.707 | 89.124 | 0.3611 | — |
| 4 | 321.242 | 82.462 | 0.2043 | — |
| 8 | 647.044 | 88.747 | 0.1206 | — |
| **9** | **723.247** | **83.880** | **0.1039** | **Selected `W10` (`F ≈ 0.1`)** |
| 10 | 788.911 | 81.235 | 0.0934 | — |
| 12 | 1027.866 | 88.888 | 0.0796 | — |

- **Serial Reference (`16,000,000` iterations):**
  - `W = 1` (`F_meas = 0.5199`): median **`2.9171 s`** (`2.9111–2.9217 s`)
  - `W = 9` (`F_meas = 0.1039`): median **`13.1923 s`** (`12.9957–13.2178 s`)
- **Assembly Verification (`results/asm/hash_constant_check.txt`):** Both `task1a.s` and `task4_pause.s` emit `movabsq $1099511628211, %rdi` with the FNV-1a `.L4` inner loop (`movzbl`, `addq $1`, `xorq`, `imulq %rdi, %rax`) intact — confirming `-O2` did not eliminate `private_work`.

![Task 1a Calibration](hw1%28rerun%29/results/plots/task1a_calibration.png)

---

### Task 1b — Baseline Race Without a Lock

Running `shared_work_no_lock` without mutual exclusion fails **`36 / 36` runs** (`ok = 0`), losing both `S.total` updates and `S.hist` counts via read-modify-write collisions:

| `(W, C)` | `N = 2` Total Loss | `N = 4` Total Loss | `N = 8` Total Loss | `N = 8` Hist Loss |
|---|---:|---:|---:|---:|
| **`W=1, C=64` (`F≈0.5`)** | 22.01% | 64.46% | **67.10%** | 56.30% |
| **`W=1, C=16` (smaller `C`)** | 37.32% | 69.60% | **78.90%** | 40.63% |
| **`W=9, C=64` (`F≈0.1`)** | 0.46% | 37.12% | **54.21%** | 37.32% |
| **`W=9, C=16` (smaller `C`)** | 0.31% | 7.83% | **27.33%** | 6.40% |

**Why does `W=1, C=16` lose *more* `S.total` than `W=1, C=64`?**
Because `S->total++` happens once per critical section while the `C` histogram updates take most of the critical section time. Shrinking `C` from `64` to `16` makes threads hit `S->total++` much more frequently per second, intensifying collisions on `S->total`'s cache line (`78.9%` vs. `67.1%` lost at `N=8`). Meanwhile, increasing `W` from `1` to `9` drops `N=2` collisions from `22.0%` to `0.46%`, yet at `N=4, 8` the overlap probability still explodes (`37.1%` and `54.2%` loss).

![Task 1b Race Errors](hw1%28rerun%29/results/plots/task1b_race_errors.png)

---

### Task 2 — Peterson's 2-Thread Lock (`plain`, `volatile`, `atomic`)

Running 10 repetitions at `N = 2, W = 1 (F = 0.5), 16,000,000` iterations cleanly separates compiler hazards from correct synchronization:

| Variant | Pass Rate | Median Time (s) | Elapsed Ratio (`T_ser / T_var`) | `S.total` Loss | Failure Mechanism (Verified in `results/asm/`) |
|---|---:|---:|---:|---:|---|
| **`plain` (`int`)** | **0 / 10** (10 timeouts) | `> 60.0 s` | `HANG` | — | GCC `-O2` hoists `occupied[other]`/`last` out of the `while` loop into a literal infinite branch: `.L42: jmp .L42` (`task2_plain.s`). |
| **`volatile`** | **0 / 10** (10 races) | `3.1766 s` | `INVALID (0.92x)` | **Exactly 50.0%** (`8,000,000` / `16M`) | `volatile` prevents spin-loop hoisting, **but** lacks compiler memory clobbers and CPU `StoreLoad` fences. Worse, because `S.total` is non-volatile, GCC hoists `S.total` into register `48(%rsp) + %r15` across the entire loop and stores it once after the loop exits (`.L29: movq %rax, 512+S(%rip)` in `task2_volatile.s`), causing the second thread to overwrite the first thread's `8,000,000` increments! Even with `S` volatile, x86 TSO's store buffer still permits `StoreLoad` reordering (`occupied[id]=1` buffered while reading `occupied[other]==0`), letting both threads enter concurrently. |
| **`atomic` (`seq_cst`)** | **10 / 10 PASS** | `3.2184 s` | **0.906x** (valid) | **0.0%** (`0` bucket/max mismatches) | `memory_order_seq_cst` emits locked `xchgl` barriers on `occupied[id]` and `last`, acting as full compiler + hardware `StoreLoad` fences. At `N=2, F=0.5`, each critical section takes ~89 ns, so cross-core cache-line ping-pong on `occupied[0]`, `occupied[1]`, `last`, and `S` makes `T_atomic` slightly slower than serial (`0.906x` vs. Amdahl bound `1.316x`). |

![Task 2 Peterson](hw1%28rerun%29/results/plots/task2_peterson.png)

---

### Task 3 — Lock Zoo (`TAS`, `TTAS`, `Backoff`, `Ticket`, `Mutex`)

- **Why `acquire` / `release` suffice (no `seq_cst` needed):** Mutual exclusion only requires a happens-before edge from Thread A's `release` (unlock) to Thread B's subsequent `acquire` (lock), guaranteeing all writes inside A's critical section are visible before B's critical section starts. Global total-store-ordering (`seq_cst`) across unrelated threads is unnecessary.
- **3a — Uncontended $\Delta$ Cost (`N = 1, F = 0.1`, `T_serial = 13.0061 s`):**

| Lock | Median Time (s) | Est. $\Delta$ Cost / Op vs. Serial (ns) | Relative Speed |
|---|---:|---:|---|
| **`tas`** | 13.0808 | **4.67 ns** | Fastest uncontended (`xchgb`) |
| **`ttas`** | 13.2208 | **13.42 ns** | Extra relaxed read before `xchgl` |
| **`ticket`** | 13.3451 | **21.18 ns** | `lock xaddq` + `now_serving` load + `lock addq` release |
| **`backoff`** | 13.3556 | **21.84 ns** | Larger register/loop setup |
| **`mutex`** | 13.3573 | **21.95 ns** | Fast user-space `futex` path + PLT call (`pthread_mutex_lock@PLT`) |

- **3b — Fairness (`W = 0`, 1 s, `N ∈ {8, 16}`):**
  - At `N = H = 8`, **Ticket** achieves near-perfect FIFO fairness (**`J = 0.999997`**, `max/min = 1.006`), followed by **Mutex** (`0.9996`), **Backoff** (`0.9927`), **TTAS** (`0.9880`), and **TAS** (`0.7831`, `max/min = 6.24` due to cache-line-owning core bias).
  - At **`N = 2H = 16`** (2× oversubscription), **Ticket collapses** (`J = 0.5085`, `max/min = 39.47x`, throughput crashes from `1.35M` to `5,413` ops/s!). Inspecting `results/task3/thread_counts.csv` reveals **8 threads completed `745–750` ops while the other 8 completed only `19–20` ops**: whenever a thread holding the next ticket is preempted by the OS scheduler, every other spinning thread stalls behind it for an entire OS quantum. **Mutex** stays fair (`J = 0.9955`, `2.15M` ops/s) because the kernel sleeps waiters and schedules runnable threads cleanly.

- **Effect of `SPIN_HINT()` (`_mm_pause()`) on TTAS at `F = 0.1`:**
  - `N = 8 (H)`: `4.645 s` (no pause) $\to$ **`4.571 s`** (`-DUSE_PAUSE`, `2.845x` vs. `2.800x`).
  - `N = 16 (2H)`: `9.072 s` (no pause, `69.83 s` CPU) $\to$ **`8.620 s`** (`-DUSE_PAUSE`, `67.03 s` CPU, `1.509x` vs. `1.434x`) — `rep nop` reduces SMT execution-unit contention and branch/memory-order misprediction pipeline flushes.

![Task 3 Lock Zoo](hw1%28rerun%29/results/plots/task3_lock_zoo.png)

---

### Task 4 — Strong-Scaling Amdahl Sweep

#### Snapshot at $N = H = 8$

**High Contention ($F = 0.5, W = 1, T_{\text{serial}} = 2.7751\text{ s}$, Amdahl cap at $H=8$: target `1.778x`, measured `1.724x`):**

| Lock | Median Time (s) | Speedup $S(8)$ | Karp-Flatt $e(8)$ | Context Switches | Worker CPU (ms, `getrusage`) | Status |
|---|---:|---:|---:|---:|---:|---|
| **`backoff`** | **2.1093** | **1.316x** | **0.7258** | 3,439 | 14,995.6 | 3/3 PASS |
| **`ttas`** | 4.3703 | 0.635x | 1.6569 | 7,722 | 33,611.8 | 3/3 PASS |
| **`tas`** | 5.7785 | 0.480x | 2.2369 | 6,198 | 44,505.4 | 3/3 PASS |
| **`mutex`** | 8.9123 | 0.311x | 3.5275 | 1,133,487 | 47,353.0 | 3/3 PASS |
| **`ticket`** | 10.3274 | 0.269x | 4.1102 | 12,945 | 80,805.8 | 3/3 PASS |

**Moderate Contention ($F = 0.1, W = 9, T_{\text{serial}} = 13.1924\text{ s}$, Amdahl cap at $H=8$: target `4.706x`, measured `4.631x`):**

| Lock | Median Time (s) | Speedup $S(8)$ | Karp-Flatt $e(8)$ | Context Switches | Worker CPU (ms, `getrusage`) | Status |
|---|---:|---:|---:|---:|---:|---|
| **`backoff`** | **4.1942** | **3.145x** | **0.2205** | 6,150 | 32,249.5 | 3/3 PASS |
| **`ttas`** | 4.5669 | 2.889x | 0.2528 | 6,822 | 34,681.7 | 3/3 PASS |
| **`tas`** | 5.5456 | 2.379x | 0.3376 | 8,483 | 43,137.9 | 3/3 PASS |
| **`ticket`** | 7.8359 | 1.684x | 0.5360 | 9,194 | 61,425.0 | 3/3 PASS |
| **`mutex`** | 10.3339 | 1.277x | 0.7524 | 1,058,262 | 59,228.8 | 3/3 PASS |

#### Full Scaling Behavior ($N = 1, 2, 4, 8, 16$) & Key Takeaways
1. **Is one lock best everywhere?** **No.**
   - Under low contention ($F=0.1, N \le 4$), `tas` (`3.442x`) and `ttas` (`3.426x`) slightly edge out `backoff` (`3.394x`) because `backoff`'s initial 16-`PAUSE` delay (Kaby Lake `PAUSE` is ~140 cycles) adds extra latency when contention is low.
   - Under high contention ($F=0.5, N \ge 4$) and larger thread counts ($F=0.1, N \ge 8$), **`backoff` dominates** (`1.351x` at $N=4$, `1.316x` at $N=8$ for $F=0.5$; `3.145x` at $N=8$ for $F=0.1$) because exponential spin delays slash cache-coherence invalidation storms (`RFO` traffic).
2. **Why do spinlocks fall below the Amdahl curve?** Amdahl's Law treats the parallel fraction $(1-F)$ as overhead-free and assumes zero queueing delay. In reality, cache-line bouncing on `S` and lock words, coherence traffic during spinning, and SMT core sharing ($N=8$ shares 4 physical execution engines) add non-zero serializing overhead, reflected directly by rising Karp-Flatt $e(N)$ (`0.060 -> 0.221` for `backoff` at $F=0.1$).
3. **Why does `backoff` beat `pthread_mutex_t` even at $N = 2H = 16$?**
   - At $N = 16$, **`backoff` achieves `0.844x` ($F=0.5$) and `1.850x` ($F=0.1$)** while **`mutex` drops to `0.307x` ($F=0.5$) and `1.221x` ($F=0.1$)**.
   - Why? Each critical section here is only **~84 ns**, whereas `pthread_mutex_t` triggers **`3,129,534` ($F=0.5$) and `2,561,466` ($F=0.1$) kernel `futex` context switches**. A multi-microsecond sleep/wake cycle is **10×–50× longer than the entire critical section**! Meanwhile, `ticket` hits **3/3 `60 s` timeouts** at $N=16$ for both $F=0.5$ and $F=0.1$ due to strict-FIFO lock-holder preemption convoys.

| Speedup ($F = 0.5$) | Speedup ($F = 0.1$) |
|---|---|
| ![Task 4 Speedup F=0.5](hw1%28rerun%29/results/plots/task4_speedup_F0p5.png) | ![Task 4 Speedup F=0.1](hw1%28rerun%29/results/plots/task4_speedup_F0p1.png) |

| Karp-Flatt Overhead $e(N)$ | Oversubscription & Context Switches |
|---|---|
| ![Task 4 Karp-Flatt](hw1%28rerun%29/results/plots/task4_karp_flatt.png) | ![Task 4 Oversubscription](hw1%28rerun%29/results/plots/task4_oversubscription_ctxsw.png) |

---

### Task 5 — Cache Hierarchy Hand-Off & False Sharing

#### Task 5a — 2-Thread Ticket-Lock Hand-Off (`W = 0`, 1 s)

| Placement | `taskset -c` | Coherence Path | Median Ops (1 s) | Latency / Hand-Off | Observed CPUs |
|---|---|---|---:|---:|---|
| **SMT siblings (same core)** | `0,1` | Shared L1d / L2 | 35,040,269 | **28.54 ns** | `0->0;1->1` |
| **Diff. cores (same socket)** | `0,2` | Shared L3 coherence | 22,052,008 | **45.35 ns** | `0->0;2->2` |
| **Unpinned (OS default)** | — | OS scheduled + migration | 14,465,375 | **69.14 ns** | `2->2;5->5` |
| **Diff. socket / NUMA** | `N/A` | Inter-socket | `N/A` | `N/A` | Single-socket host |

Pinning both threads to SMT siblings (`0,1`) keeps the `next_ticket`/`now_serving` cache lines inside the same physical core's private L1/L2 caches (**28.54 ns**), whereas cross-core hand-offs (`0,2`) must traverse the L3 ring interconnect (**45.35 ns**), and unpinned scheduling incurs migration/preemption overhead (**69.14 ns**).

#### Task 5b — False Sharing (`200,000,000` increments/thread, no lock)

| `N` | Packed Time (s) | Padded 64 B Time (s) | Packed `ns/inc` (per-thread / agg.) | Padded `ns/inc` (per-thread / agg.) | Speedup |
|---:|---:|---:|---:|---:|---:|
| **2** | 0.5482 | **0.3528** | 2.74 / 1.37 | 1.76 / 0.88 | **1.55x** |
| **4** | 0.7385 | **0.3451** | 3.69 / 0.92 | 1.73 / 0.43 | **2.14x** |
| **8 (`H`)** | 1.6413 | **0.4230** | 8.21 / 1.03 | 2.12 / 0.26 | **3.88x** |

Even with **zero locks**, packing `N` independent 8-byte counters contiguously places them on the same **64-byte cache line**, forcing MESI `Modified -> Invalid` ownership ping-pong on every single store (**3.88x slowdown at `N=8`**). Isolating each counter to its own 64-byte line eliminates coherence invalidations and scales nearly linearly until SMT saturation at `N=8`. This directly explains why `shared_t` in Tasks 1–4 and lock metadata in Task 3–4 must be cache-line padded to avoid hidden false-sharing penalties.

![Task 5 Cache Effects](hw1%28rerun%29/results/plots/task5_cache_effects.png)

---

## 6. Pre-Task-4 Predictions vs. Reality

The original unedited predictions made prior to running Task 4 are preserved in [`hw1(rerun)/predictions.txt`](hw1%28rerun%29/predictions.txt):

| Prediction Before Task 4 | Actual Observation in Docker Sweep | Outcome |
|---|---|---|
| Amdahl caps at $N=H=8$ (`1.78x` for $F=0.5$, `4.71x` for $F=0.1$), flattening/dropping for $N > H$. | Observed peak $S(8) = 1.316\times$ ($F=0.5$) and $3.145\times$ ($F=0.1$), dropping at $N=16$. | **Confirmed** |
| `backoff` wins high contention ($F=0.5$); `ttas`/`backoff` lead at $F=0.1$. | `backoff` won $F=0.5$ (`1.316x` at $N=8$) and $F=0.1$ at $N=8,16$; `tas`/`ttas` edged `backoff` at $F=0.1, N \le 4$. | **Confirmed** |
| `ticket` collapses under $N=2H=16$ oversubscription due to lock-holder preemption convoys. | `ticket` hit **3/3 `60 s` timeouts** at $N=16$ for both $F=0.5$ and $F=0.1$. | **Confirmed** |
| `pthread_mutex_t` would outperform `backoff` and `ttas` at $N=16$ by sleeping waiters. | **Refuted:** `backoff` (`1.850x` at $F=0.1$; `0.844x` at $F=0.5$) and `ttas` (`1.669x` / `0.348x`) beat `mutex` (`1.221x` / `0.307x`) because `2.56M–3.13M` `futex` context switches cost orders of magnitude more than the ~84 ns critical section. | **Refuted (important insight)** |
