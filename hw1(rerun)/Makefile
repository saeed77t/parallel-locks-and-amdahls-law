CC      := gcc
CFLAGS  := -std=c11 -O2 -Wall -Wextra -pthread
PAUSE   := -DUSE_PAUSE
BIN_DIR := build
ASM_DIR := results/asm

ITERS   ?= 16000000

BINS := \
	$(BIN_DIR)/task1a \
	$(BIN_DIR)/task1b \
	$(BIN_DIR)/task2_plain \
	$(BIN_DIR)/task2_volatile \
	$(BIN_DIR)/task2_atomic \
	$(BIN_DIR)/task3_pause \
	$(BIN_DIR)/task3_nopause \
	$(BIN_DIR)/task4_bench \
	$(BIN_DIR)/task5_bench

.PHONY: all assembly sweep plots test clean

all: $(BINS)

$(BIN_DIR):
	mkdir -p "$(BIN_DIR)"

$(BIN_DIR)/task1a: task1a.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $< -o "$@" -lm

$(BIN_DIR)/task1b: task1b.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) -DDEFAULT_TOTAL_ITERS=$(ITERS)ULL $< -o "$@"

$(BIN_DIR)/task2_plain: task2.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $(PAUSE) -DVARIANT=0 -DDEFAULT_TOTAL_ITERS=$(ITERS)ULL $< -o "$@"

$(BIN_DIR)/task2_volatile: task2.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $(PAUSE) -DVARIANT=1 -DDEFAULT_TOTAL_ITERS=$(ITERS)ULL $< -o "$@"

$(BIN_DIR)/task2_atomic: task2.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $(PAUSE) -DVARIANT=2 -DDEFAULT_TOTAL_ITERS=$(ITERS)ULL $< -o "$@"

$(BIN_DIR)/task3_pause: task3.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $(PAUSE) $< -o "$@"

$(BIN_DIR)/task3_nopause: task3.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $< -o "$@"

$(BIN_DIR)/task4_bench: task4.c benchmark.h | $(BIN_DIR)
	$(CC) $(CFLAGS) $(PAUSE) $< -o "$@"

$(BIN_DIR)/task5_bench: task5.c | $(BIN_DIR)
	$(CC) $(CFLAGS) $(PAUSE) $< -o "$@"

assembly:
	mkdir -p "$(ASM_DIR)"
	$(CC) $(CFLAGS) -S task1a.c -o "$(ASM_DIR)/task1a.s"
	$(CC) $(CFLAGS) $(PAUSE) -DVARIANT=0 -S task2.c -o "$(ASM_DIR)/task2_plain.s"
	$(CC) $(CFLAGS) $(PAUSE) -DVARIANT=1 -S task2.c -o "$(ASM_DIR)/task2_volatile.s"
	$(CC) $(CFLAGS) $(PAUSE) -DVARIANT=2 -S task2.c -o "$(ASM_DIR)/task2_atomic.s"
	$(CC) $(CFLAGS) $(PAUSE) -S task3.c -o "$(ASM_DIR)/task3_pause.s"
	$(CC) $(CFLAGS) -S task3.c -o "$(ASM_DIR)/task3_nopause.s"
	$(CC) $(CFLAGS) $(PAUSE) -S task4.c -o "$(ASM_DIR)/task4_pause.s"
	$(CC) $(CFLAGS) $(PAUSE) -S task5.c -o "$(ASM_DIR)/task5_pause.s"
	grep -n -C 12 "1099511628211" "$(ASM_DIR)/task4_pause.s" > "$(ASM_DIR)/private_work_inner_loop.s" || true
	grep -n "1099511628211" "$(ASM_DIR)/task1a.s" "$(ASM_DIR)/task4_pause.s" > "$(ASM_DIR)/hash_constant_check.txt" || true

sweep: all assembly
	bash ./run_task1a.sh
	bash ./run_task1b.sh
	bash ./run_task2.sh
	bash ./run_task3.sh
	bash ./run_task4.sh
	bash ./run_task5.sh

plots:
	python3 ./plots_task1a.py
	python3 ./plots_task1b.py
	python3 ./plots_task2.py
	python3 ./plots_task3.py
	python3 ./plots_task4.py
	python3 ./plots_task5.py

test: all assembly
	bash ./run_task1a.sh --test
	bash ./run_task1b.sh --test
	bash ./run_task2.sh --test
	bash ./run_task3.sh --test
	bash ./run_task4.sh --test
	bash ./run_task5.sh --test

clean:
	rm -rf "$(BIN_DIR)" *.o
