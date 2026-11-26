	.file	"task2.c"
	.text
	.p2align 4
	.type	private_work, @function
private_work:
.LFB74:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rcx
	movl	%esi, %r8d
	movabsq	$-7046029254386353131, %rbx
	movabsq	$-4658895280553007687, %r11
	movabsq	$-7723592293110705685, %r10
	subq	$80, %rsp
	.cfi_def_cfa_offset 96
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %r9
	leaq	64(%rsp), %rsi
	movq	%r9, %rdi
	.p2align 4,,10
	.p2align 3
.L2:
	addq	%rbx, %rcx
	addq	$8, %rdi
	movq	%rcx, %rdx
	shrq	$30, %rdx
	xorq	%rcx, %rdx
	imulq	%r11, %rdx
	movq	%rdx, %rax
	shrq	$27, %rax
	xorq	%rdx, %rax
	imulq	%r10, %rax
	movq	%rax, %rdx
	shrq	$31, %rdx
	xorq	%rdx, %rax
	movq	%rax, -8(%rdi)
	cmpq	%rdi, %rsi
	jne	.L2
	movabsq	$1469598103934665603, %rax
	testl	%r8d, %r8d
	jle	.L1
	movabsq	$1099511628211, %rdi
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.L5:
	movq	%r9, %rdx
	.p2align 4,,10
	.p2align 3
.L4:
	movzbl	(%rdx), %ecx
	addq	$1, %rdx
	xorq	%rcx, %rax
	imulq	%rdi, %rax
	cmpq	%rdx, %rsi
	jne	.L4
	addl	$1, %r10d
	cmpl	%r10d, %r8d
	jne	.L5
.L1:
	movq	72(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L13
	addq	$80, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
.L13:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE74:
	.size	private_work, .-private_work
	.p2align 4
	.type	timeout_handler, @function
timeout_handler:
.LFB5554:
	.cfi_startproc
	endbr64
	pushq	%rax
	.cfi_def_cfa_offset 16
	popq	%rax
	.cfi_def_cfa_offset 8
	movl	$2, %edi
	movl	$17, %edx
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movdqa	.LC0(%rip), %xmm0
	movq	%fs:40, %rax
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rsi
	movl	$10, %eax
	movw	%ax, 16(%rsp)
	movaps	%xmm0, (%rsp)
	call	write@PLT
	movl	$124, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5554:
	.size	timeout_handler, .-timeout_handler
	.p2align 4
	.type	shared_work.constprop.0, @function
shared_work.constprop.0:
.LFB5559:
	.cfi_startproc
	movq	%rsi, %rax
	movl	$64, %edx
	movabsq	$6364136223846793005, %r9
	movabsq	$1442695040888963407, %r8
	.p2align 4,,10
	.p2align 3
.L18:
	imulq	%r9, %rax
	addq	%r8, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, (%rdi,%rcx,8)
	subl	$1, %edx
	jne	.L18
	addq	$1, 512(%rdi)
	cmpq	%rsi, 520(%rdi)
	jnb	.L17
	movq	%rsi, 520(%rdi)
.L17:
	ret
	.cfi_endproc
.LFE5559:
	.size	shared_work.constprop.0, .-shared_work.constprop.0
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"clock_gettime"
	.section	.text.unlikely,"ax",@progbits
.LCOLDB4:
	.text
.LHOTB4:
	.p2align 4
	.type	worker, @function
worker:
.LFB5553:
	.cfi_startproc
	endbr64
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	$18, %ecx
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$408, %rsp
	.cfi_def_cfa_offset 464
	movq	%rdi, 56(%rsp)
	leaq	96(%rsp), %rbp
	movq	%rbp, %rdi
	movq	%fs:40, %rax
	movq	%rax, 392(%rsp)
	xorl	%eax, %eax
	rep stosq
	leaq	240(%rsp), %rdi
	movl	$18, %ecx
	movq	%rdi, 72(%rsp)
	rep stosq
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	addl	$1, %eax
	cmpl	$1, %eax
	jbe	.L22
	jmp	.L44
	.p2align 4,,10
	.p2align 3
.L23:
	rep nop
.L22:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L23
	movq	%rbp, %rsi
	movl	$1, %edi
	call	getrusage@PLT
	movq	iterations(%rip), %rbx
	movl	%eax, 64(%rsp)
	movq	56(%rsp), %rax
	movq	%rbx, 24(%rsp)
	movslq	(%rax), %r10
	movl	%r10d, 68(%rsp)
	cmpq	%rbx, %r10
	jnb	.L34
	movl	$1, %ebp
	movl	W(%rip), %ebx
	movb	$0, 55(%rsp)
	xorl	%r12d, %r12d
	subl	%r10d, %ebp
	movq	%r12, %r13
	movq	%r10, %r12
	movabsq	$1442695040888963407, %r15
	movslq	%ebp, %rax
	movl	%ebx, 48(%rsp)
	movq	520+S(%rip), %rbx
	leaq	S(%rip), %r14
	movabsq	$6364136223846793005, %rbp
	movq	%rax, 32(%rsp)
	movq	512+S(%rip), %rax
	movq	%rbx, 16(%rsp)
	leaq	occupied(%rip), %rbx
	addq	$1, %rax
	movq	%rax, 40(%rsp)
	.p2align 4,,10
	.p2align 3
.L28:
	movl	48(%rsp), %esi
	movq	%r12, %rdi
	movq	%r10, 8(%rsp)
	call	private_work
	movq	8(%rsp), %r10
	movq	32(%rsp), %rdi
	movl	$1, (%rbx,%r10,4)
	cmpl	$1, (%rbx,%rdi,4)
	jne	.L45
.L42:
	jmp	.L42
	.p2align 4,,10
	.p2align 3
.L45:
	movq	%rax, %rdx
	movl	$64, %ecx
	.p2align 4,,10
	.p2align 3
.L26:
	imulq	%rbp, %rdx
	addq	%r15, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, (%r14,%rsi,8)
	subl	$1, %ecx
	jne	.L26
	movq	40(%rsp), %rdi
	leaq	(%rdi,%r13), %rdx
	cmpq	%rax, 16(%rsp)
	jnb	.L27
	movq	%rax, 16(%rsp)
	movb	$1, 55(%rsp)
.L27:
	movl	$0, (%rbx,%r10,4)
	addq	$1, %r13
	addq	$2, %r12
	cmpq	24(%rsp), %r12
	jb	.L28
	movl	68(%rsp), %ebx
	cmpb	$0, 55(%rsp)
	movq	%r13, %r12
	movq	%rdx, %rax
	movl	%ebx, last(%rip)
	je	.L29
	movq	16(%rsp), %rbx
	movq	%rbx, 520+S(%rip)
.L29:
	movq	%rax, 512+S(%rip)
.L24:
	leaq	80(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %ebx
	testl	%eax, %eax
	jne	.L47
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movq	56(%rsp), %rax
	cvtsi2sdq	80(%rsp), %xmm1
	cvtsi2sdq	88(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%rax)
	movl	64(%rsp), %eax
	testl	%eax, %eax
	je	.L48
.L32:
	movq	56(%rsp), %rax
	movl	%ebx, 40(%rax)
	movq	%r12, 8(%rax)
	movq	392(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L49
	addq	$408, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
.L48:
	.cfi_restore_state
	movq	72(%rsp), %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L32
	pxor	%xmm0, %xmm0
	movsd	.LC3(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	248(%rsp), %xmm0
	movq	56(%rsp), %rbx
	movq	368(%rsp), %rax
	cvtsi2sdq	96(%rsp), %xmm3
	subq	224(%rsp), %rax
	addq	376(%rsp), %rax
	cvtsi2sdq	240(%rsp), %xmm1
	subq	232(%rsp), %rax
	movq	%rax, 32(%rbx)
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	256(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	264(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	104(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	112(%rsp), %xmm3
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	120(%rsp), %xmm3
	divsd	%xmm2, %xmm3
	addsd	%xmm3, %xmm1
	subsd	%xmm1, %xmm0
	movsd	%xmm0, 24(%rbx)
	movl	$1, %ebx
	jmp	.L32
.L34:
	xorl	%r12d, %r12d
	jmp	.L24
.L47:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L49:
	call	__stack_chk_fail@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	worker.cold, @function
worker.cold:
.LFSB5553:
.L44:
	.cfi_def_cfa_offset 464
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	abort@PLT
	.cfi_endproc
.LFE5553:
	.text
	.size	worker, .-worker
	.section	.text.unlikely
	.size	worker.cold, .-worker.cold
.LCOLDE4:
	.text
.LHOTE4:
	.p2align 4
	.globl	peterson_lock
	.type	peterson_lock, @function
peterson_lock:
.LFB5551:
	.cfi_startproc
	endbr64
	leaq	occupied(%rip), %rdx
	movslq	%edi, %rax
	movl	%edi, last(%rip)
	movl	$1, (%rdx,%rax,4)
	movl	$1, %eax
	subl	%edi, %eax
	cltq
	cmpl	$1, (%rdx,%rax,4)
	jne	.L54
.L53:
	jmp	.L53
	.p2align 4,,10
	.p2align 3
.L54:
	ret
	.cfi_endproc
.LFE5551:
	.size	peterson_lock, .-peterson_lock
	.p2align 4
	.globl	peterson_unlock
	.type	peterson_unlock, @function
peterson_unlock:
.LFB5552:
	.cfi_startproc
	endbr64
	movslq	%edi, %rdi
	leaq	occupied(%rip), %rax
	movl	$0, (%rax,%rdi,4)
	ret
	.cfi_endproc
.LFE5552:
	.size	peterson_unlock, .-peterson_unlock
	.section	.rodata.str1.1
.LC6:
	.string	"PASS"
.LC7:
	.string	"FAIL"
.LC9:
	.string	"0.5"
.LC10:
	.string	"0.1"
.LC11:
	.string	"makeref"
.LC12:
	.string	"w"
.LC13:
	.string	"%lu %lu\n"
.LC14:
	.string	"%lu\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC15:
	.string	"Reference saved to %s (W=%d iters=%lu)\n"
	.align 8
.LC16:
	.string	"Usage: %s W run [iterations [ref_file [F_label [timeout_s]]]]\n"
	.section	.rodata.str1.1
.LC17:
	.string	"-"
.LC18:
	.string	"Invalid arguments\n"
.LC19:
	.string	"peterson_plain"
	.section	.rodata.str1.8
	.align 8
.LC20:
	.string	"Lock: %s | Threads: %d | W: %d | C: %d | F: %s | Run: %d | Iters: %lu\n"
	.section	.rodata.str1.1
.LC21:
	.string	"r"
.LC22:
	.string	"%lu %lu"
.LC23:
	.string	"%lu"
	.section	.rodata.str1.8
	.align 8
.LC24:
	.string	"Time: %.6f s | Expected: %lu | Actual: %lu | Mismatched buckets: %d | CPU: %.6f s | CtxSw: %ld | Status: %s\n"
	.align 8
.LC25:
	.string	"CSV,%s,%d,%s,%d,%.6f,%lu,%lu,%d\n"
	.align 8
.LC26:
	.string	"DETAIL,%s,%d,%s,%d,%lu,%lu,%lu,%lu,%d,%lu,%lu,%d\n"
	.section	.text.unlikely
.LCOLDB27:
	.section	.text.startup,"ax",@progbits
.LHOTB27:
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB5557:
	.cfi_startproc
	endbr64
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	%edi, %r15d
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	movq	%rsi, %r14
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$632, %rsp
	.cfi_def_cfa_offset 688
	movq	%fs:40, %rax
	movq	%rax, 616(%rsp)
	xorl	%eax, %eax
	cmpl	$5, %edi
	je	.L133
	leal	-3(%rdi), %eax
	cmpl	$4, %eax
	ja	.L134
	movq	8(%rsi), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	16(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, (%rsp)
	movl	%eax, W(%rip)
	call	strtol@PLT
	movl	%eax, %ebx
	cmpl	$3, %r15d
	jne	.L135
	movq	$16000000, iterations(%rip)
	movl	$16000000, %r12d
	xorl	%r13d, %r13d
.L68:
	cmpl	$3, (%rsp)
	leaq	.LC9(%rip), %rbp
	leaq	.LC10(%rip), %rax
	cmovge	%rax, %rbp
.L131:
	movl	$60, %r14d
.L71:
	testl	%ebx, %ebx
	setle	%al
	cmpl	$0, (%rsp)
	setle	%dl
	orb	%dl, %al
	jne	.L111
	testq	%r12, %r12
	jne	.L74
.L111:
	movq	stderr(%rip), %rdi
	leaq	.LC18(%rip), %rdx
	movl	$1, %esi
	xorl	%eax, %eax
	movl	$1, %r12d
	call	__fprintf_chk@PLT
.L56:
	movq	616(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L136
	addq	$632, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	movl	%r12d, %eax
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
.L134:
	.cfi_restore_state
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC16(%rip), %rdx
	movl	$1, %r12d
	call	__fprintf_chk@PLT
	jmp	.L56
.L133:
	movq	8(%rsi), %rbp
	leaq	.LC11(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	je	.L137
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rbp, %rdi
	call	strtol@PLT
	movq	16(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, (%rsp)
	movl	%eax, W(%rip)
	call	strtol@PLT
	movq	24(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, %ebx
	call	strtoull@PLT
	movq	%rax, iterations(%rip)
	movq	%rax, %r12
.L100:
	movq	32(%r14), %r13
	leaq	.LC17(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	movl	$0, %eax
	cmove	%rax, %r13
	cmpl	$5, %r15d
	jle	.L68
	movq	40(%r14), %rbp
	cmpl	$7, %r15d
	jne	.L131
	movq	48(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movl	$60, %edx
	testl	%eax, %eax
	cmovne	%eax, %edx
	movl	%edx, %r14d
	jmp	.L71
.L74:
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	leaq	workers(%rip), %r15
	call	signal@PLT
	xorl	%eax, %eax
	movl	$24, %ecx
	movq	%r15, %rdi
	rep stosl
	xorl	%esi, %esi
	movl	$3, %edx
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_init@PLT
	testl	%eax, %eax
	jne	.L77
	movq	%r15, %rcx
	xorl	%esi, %esi
	leaq	worker(%rip), %r15
	movl	$0, workers(%rip)
	leaq	64(%rsp), %rdi
	movq	%r15, %rdx
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L77
	xorl	%esi, %esi
	leaq	72(%rsp), %rdi
	leaq	48+workers(%rip), %rcx
	movq	%r15, %rdx
	movl	$1, 48+workers(%rip)
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L77
	pushq	%rcx
	.cfi_def_cfa_offset 696
	movl	W(%rip), %r8d
	movl	$64, %r9d
	movl	$2, %ecx
	pushq	iterations(%rip)
	.cfi_def_cfa_offset 704
	leaq	.LC19(%rip), %rdx
	movl	$1, %edi
	leaq	.LC20(%rip), %rsi
	pushq	%rbx
	.cfi_def_cfa_offset 712
	pushq	%rbp
	.cfi_def_cfa_offset 720
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	addq	$32, %rsp
	.cfi_def_cfa_offset 688
	call	fflush@PLT
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	addl	$1, %eax
	cmpl	$1, %eax
	ja	.L128
	leaq	48(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L138
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movl	%r14d, %edi
	cvtsi2sdq	48(%rsp), %xmm1
	cvtsi2sdq	56(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%rsp)
	call	alarm@PLT
	xorl	%esi, %esi
	movl	$1, go(%rip)
	movq	64(%rsp), %rdi
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L77
	movq	72(%rsp), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L77
	xorl	%edi, %edi
	call	alarm@PLT
	movsd	16+workers(%rip), %xmm0
	movl	40+workers(%rip), %eax
	movapd	%xmm0, %xmm3
	subsd	16(%rsp), %xmm3
	pxor	%xmm0, %xmm0
	maxsd	%xmm0, %xmm3
	movsd	%xmm3, (%rsp)
	testl	%eax, %eax
	jne	.L139
	movq	$0, 24(%rsp)
	movsd	%xmm0, 8(%rsp)
.L82:
	movsd	64+workers(%rip), %xmm0
	subsd	16(%rsp), %xmm0
	maxsd	(%rsp), %xmm0
	movl	88+workers(%rip), %edi
	movl	%edi, 16(%rsp)
	movsd	%xmm0, (%rsp)
	testl	%edi, %edi
	je	.L85
	movsd	8(%rsp), %xmm6
	movq	80+workers(%rip), %rcx
	movl	%eax, 16(%rsp)
	addsd	72+workers(%rip), %xmm6
	addq	%rcx, 24(%rsp)
	movsd	%xmm6, 8(%rsp)
.L85:
	leaq	80(%rsp), %r14
	movl	$66, %ecx
	xorl	%eax, %eax
	movq	%r14, %rdi
	rep stosq
	testq	%r13, %r13
	je	.L87
	movq	%r13, %rdi
	leaq	.LC21(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L87
	leaq	592(%rsp), %rax
	leaq	600(%rsp), %rcx
	movq	%r13, %rdi
	movq	%rax, 32(%rsp)
	movq	%rax, %rdx
	leaq	.LC22(%rip), %rsi
	xorl	%eax, %eax
	call	__isoc99_fscanf@PLT
	cmpl	$2, %eax
	jne	.L132
	movl	%ebx, 40(%rsp)
	movq	32(%rsp), %r15
	movq	%r14, %rbx
	jmp	.L92
.L90:
	addq	$8, %rbx
	cmpq	%rbx, %r15
	je	.L140
.L92:
	xorl	%eax, %eax
	movq	%rbx, %rdx
	leaq	.LC23(%rip), %rsi
	movq	%r13, %rdi
	call	__isoc99_fscanf@PLT
	subl	$1, %eax
	je	.L90
	movl	40(%rsp), %ebx
.L132:
	movq	%r13, %rdi
	call	fclose@PLT
.L87:
	xorl	%r13d, %r13d
	jmp	.L91
.L94:
	movl	W(%rip), %esi
	movq	%r13, %rdi
	addq	$1, %r13
	call	private_work
	movq	%r14, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L91:
	cmpq	%r13, iterations(%rip)
	ja	.L94
.L93:
	xorl	%r13d, %r13d
	xorl	%eax, %eax
	xorl	%r15d, %r15d
	xorl	%r10d, %r10d
	leaq	S(%rip), %rsi
	.p2align 4,,10
	.p2align 3
.L96:
	movq	(%r14,%rax), %rdx
	movq	(%rsi,%rax), %rcx
	addq	%rdx, %r15
	addq	%rcx, %r10
	cmpq	%rdx, %rcx
	setne	%dl
	addq	$8, %rax
	movzbl	%dl, %edx
	addl	%edx, %r13d
	cmpq	$512, %rax
	jne	.L96
	movq	512+S(%rip), %rdi
	movq	592(%rsp), %r11
	cmpq	%r11, %rdi
	jne	.L107
	testl	%r13d, %r13d
	je	.L141
.L107:
	xorl	%r14d, %r14d
.L97:
	movq	8+workers(%rip), %rax
	movq	56+workers(%rip), %rdx
	movq	iterations(%rip), %r8
	cmpq	%rdx, %rax
	movq	%rdx, %rcx
	cmovbe	%rax, %rcx
	movq	%rcx, 40(%rsp)
	movq	%rdx, %rcx
	cmovnb	%rax, %rcx
	movq	%rcx, 32(%rsp)
	leaq	1(%r8), %rcx
	shrq	%rcx
	cmpq	%rcx, %rax
	je	.L142
.L109:
	xorl	%r14d, %r14d
	leaq	.LC7(%rip), %rax
.L98:
	cmpl	$0, 16(%rsp)
	jne	.L99
	movsd	.LC8(%rip), %xmm7
	movq	$-1, 24(%rsp)
	movsd	%xmm7, 8(%rsp)
.L99:
	movq	%r10, 16(%rsp)
	movl	%r13d, %r8d
	movq	%rdi, %rcx
	leaq	.LC24(%rip), %rsi
	pushq	%rdx
	.cfi_def_cfa_offset 696
	movl	$1, %edi
	movq	%r11, %rdx
	pushq	%rax
	.cfi_def_cfa_offset 704
	movsd	24(%rsp), %xmm1
	movl	$2, %eax
	movq	40(%rsp), %r9
	movsd	16(%rsp), %xmm0
	call	__printf_chk@PLT
	movl	%r14d, (%rsp)
	movl	%ebx, %r9d
	movq	%rbp, %r8
	pushq	48(%rsp)
	.cfi_def_cfa_offset 712
	movl	$2, %ecx
	leaq	.LC19(%rip), %rdx
	leaq	.LC25(%rip), %rsi
	pushq	64(%rsp)
	.cfi_def_cfa_offset 720
	movl	$1, %edi
	movl	$1, %eax
	movsd	32(%rsp), %xmm0
	call	__printf_chk@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 688
	movl	%ebx, %r9d
	movq	%rbp, %r8
	pushq	%r14
	.cfi_def_cfa_offset 696
	movl	W(%rip), %ecx
	movl	$1, %edi
	xorl	%eax, %eax
	pushq	520+S(%rip)
	.cfi_def_cfa_offset 704
	leaq	.LC19(%rip), %rdx
	leaq	.LC26(%rip), %rsi
	pushq	616(%rsp)
	.cfi_def_cfa_offset 712
	pushq	%r13
	.cfi_def_cfa_offset 720
	movq	48(%rsp), %r10
	pushq	%r10
	.cfi_def_cfa_offset 728
	pushq	%r15
	.cfi_def_cfa_offset 736
	pushq	512+S(%rip)
	.cfi_def_cfa_offset 744
	pushq	648(%rsp)
	.cfi_def_cfa_offset 752
	call	__printf_chk@PLT
	addq	$64, %rsp
	.cfi_def_cfa_offset 688
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	jmp	.L56
.L77:
	movl	$1, %r12d
	jmp	.L56
.L137:
	movq	16(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	24(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, %rbx
	movl	%eax, %r13d
	call	strtoull@PLT
	movq	32(%r14), %rdi
	movq	%rax, (%rsp)
	movq	%rdi, 8(%rsp)
	testl	%ebx, %ebx
	jle	.L77
	testq	%rax, %rax
	je	.L77
	leaq	80(%rsp), %r14
	movl	$66, %ecx
	xorl	%eax, %eax
	movq	(%rsp), %rbp
	movq	%r14, %rdi
	xorl	%ebx, %ebx
	rep stosq
.L62:
	movq	%rbx, %rdi
	movl	%r13d, %esi
	addq	$1, %rbx
	call	private_work
	movq	%r14, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
	cmpq	%rbx, %rbp
	ja	.L62
	movq	8(%rsp), %rdi
	leaq	.LC12(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L77
	movq	600(%rsp), %r8
	movq	%rax, %rdi
	xorl	%eax, %eax
	movq	592(%rsp), %rcx
	leaq	.LC13(%rip), %rdx
	movl	$1, %esi
	leaq	592(%rsp), %r15
	call	__fprintf_chk@PLT
	leaq	.LC14(%rip), %rbx
	.p2align 4,,10
	.p2align 3
.L64:
	movq	(%r14), %rcx
	movq	%rbx, %rdx
	movl	$1, %esi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	addq	$8, %r14
	call	__fprintf_chk@PLT
	cmpq	%r14, %r15
	jne	.L64
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	(%rsp), %r8
	movq	8(%rsp), %rdx
	xorl	%eax, %eax
	movl	%r13d, %ecx
	leaq	.LC15(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	jmp	.L56
.L135:
	movq	24(%r14), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtoull@PLT
	movq	%rax, iterations(%rip)
	movq	%rax, %r12
	cmpl	$4, %r15d
	jg	.L100
	xorl	%r13d, %r13d
	jmp	.L68
.L139:
	addsd	24+workers(%rip), %xmm0
	movq	32+workers(%rip), %rax
	movq	%rax, 24(%rsp)
	movl	$1, %eax
	movsd	%xmm0, 8(%rsp)
	jmp	.L82
.L142:
	shrq	%r8
	cmpq	%rdx, %r8
	jne	.L109
	testl	%r14d, %r14d
	leaq	.LC7(%rip), %rax
	leaq	.LC6(%rip), %rdx
	cmovne	%rdx, %rax
	jmp	.L98
.L141:
	xorl	%r14d, %r14d
	movq	600(%rsp), %rax
	cmpq	%rax, 520+S(%rip)
	sete	%r14b
	jmp	.L97
.L140:
	movq	%r13, %rdi
	movl	40(%rsp), %ebx
	call	fclose@PLT
	jmp	.L93
.L136:
	call	__stack_chk_fail@PLT
.L138:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	main.cold, @function
main.cold:
.LFSB5557:
.L128:
	.cfi_def_cfa_offset 688
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	abort@PLT
	.cfi_endproc
.LFE5557:
	.section	.text.startup
	.size	main, .-main
	.section	.text.unlikely
	.size	main.cold, .-main.cold
.LCOLDE27:
	.section	.text.startup
.LHOTE27:
	.local	workers
	.comm	workers,96,32
	.local	go
	.comm	go,4,4
	.local	barrier
	.comm	barrier,32,32
	.data
	.align 8
	.type	iterations, @object
	.size	iterations, 8
iterations:
	.quad	16000000
	.align 4
	.type	W, @object
	.size	W, 4
W:
	.long	1
	.local	S
	.comm	S,528,32
	.globl	last
	.bss
	.align 4
	.type	last, @object
	.size	last, 4
last:
	.zero	4
	.globl	occupied
	.align 8
	.type	occupied, @object
	.size	occupied, 8
occupied:
	.zero	8
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	5495882810672693584
	.quad	6076850431274341471
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC2:
	.long	0
	.long	1104006501
	.align 8
.LC3:
	.long	0
	.long	1093567616
	.align 8
.LC8:
	.long	0
	.long	-1074790400
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
