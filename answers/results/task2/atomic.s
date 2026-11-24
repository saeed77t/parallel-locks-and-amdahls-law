	.file	"task2.c"
	.text
	.p2align 4
	.type	private_work, @function
private_work:
.LFB39:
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
.LFE39:
	.size	private_work, .-private_work
	.p2align 4
	.globl	peterson_lock
	.type	peterson_lock, @function
peterson_lock:
.LFB41:
	.cfi_startproc
	endbr64
	movl	$1, %eax
	movslq	%edi, %rcx
	leaq	occupied(%rip), %rdx
	movl	%eax, %esi
	xchgl	(%rdx,%rcx,4), %esi
	movl	%edi, %ecx
	xchgl	last(%rip), %ecx
	subl	%edi, %eax
	cltq
	leaq	(%rdx,%rax,4), %rdx
	jmp	.L16
	.p2align 4,,10
	.p2align 3
.L18:
	movl	last(%rip), %eax
	cmpl	%edi, %eax
	jne	.L14
.L16:
	movl	(%rdx), %eax
	cmpl	$1, %eax
	je	.L18
.L14:
	ret
	.cfi_endproc
.LFE41:
	.size	peterson_lock, .-peterson_lock
	.p2align 4
	.globl	worker
	.type	worker, @function
worker:
.LFB43:
	.cfi_startproc
	endbr64
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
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
	subq	$24, %rsp
	.cfi_def_cfa_offset 80
	movl	(%rdi), %ebp
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	.p2align 4,,10
	.p2align 3
.L20:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L20
	movslq	%ebp, %rbx
	movq	%rbx, 8(%rsp)
	cmpq	$19999999, %rbx
	ja	.L25
	leaq	occupied(%rip), %rax
	xorl	%r12d, %r12d
	leaq	S(%rip), %r14
	movabsq	$6364136223846793005, %r13
	movabsq	$1442695040888963407, %r15
	leaq	(%rax,%rbx,4), %rax
	movq	%rax, (%rsp)
	.p2align 4,,10
	.p2align 3
.L24:
	movl	W(%rip), %esi
	movq	%rbx, %rdi
	call	private_work
	movl	%ebp, %edi
	movq	%rax, %r10
	call	peterson_lock
	movq	%r10, %rdx
	movl	$64, %ecx
	.p2align 4,,10
	.p2align 3
.L22:
	imulq	%r13, %rdx
	addq	%r15, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, (%r14,%rsi,8)
	subl	$1, %ecx
	jne	.L22
	addq	$1, 512+S(%rip)
	cmpq	520+S(%rip), %r10
	jbe	.L23
	movq	%r10, 520+S(%rip)
.L23:
	movl	%r12d, %edi
	movq	(%rsp), %rax
	xchgl	(%rax), %edi
	addq	$2, %rbx
	cmpq	$19999999, %rbx
	jbe	.L24
	movl	$19999999, %eax
	subq	8(%rsp), %rax
	shrq	%rax
	addq	$1, %rax
.L21:
	movq	8(%rsp), %rdi
	leaq	operations(%rip), %rdx
	movq	%rax, (%rdx,%rdi,8)
	addq	$24, %rsp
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
.L25:
	.cfi_restore_state
	xorl	%eax, %eax
	jmp	.L21
	.cfi_endproc
.LFE43:
	.size	worker, .-worker
	.p2align 4
	.globl	peterson_unlock
	.type	peterson_unlock, @function
peterson_unlock:
.LFB42:
	.cfi_startproc
	endbr64
	movslq	%edi, %rdi
	leaq	occupied(%rip), %rdx
	xorl	%eax, %eax
	xchgl	(%rdx,%rdi,4), %eax
	ret
	.cfi_endproc
.LFE42:
	.size	peterson_unlock, .-peterson_unlock
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC2:
	.string	"Usage: %s W run\n"
.LC3:
	.string	"Invalid arguments\n"
.LC4:
	.string	"peterson_atomic"
.LC5:
	.string	"Lock: %s\n"
.LC6:
	.string	"Threads: %d\n"
.LC7:
	.string	"W: %d\n"
.LC8:
	.string	"C: %d\n"
.LC9:
	.string	"F: %.1f\n"
.LC10:
	.string	"Run: %d\n"
.LC11:
	.string	"Iterations: %lu\n"
.LC13:
	.string	"\n===== RESULTS =====\n"
.LC14:
	.string	"Time: %.6f seconds\n"
.LC15:
	.string	"Expected total: %lu\n"
.LC16:
	.string	"Actual total: %lu\n"
.LC17:
	.string	"Expected histogram: %lu\n"
.LC18:
	.string	"Actual histogram: %lu\n"
.LC19:
	.string	"Mismatched buckets: %d\n"
.LC20:
	.string	"Expected max: %lu\n"
.LC21:
	.string	"Actual max: %lu\n"
.LC22:
	.string	"Thread 0 operations: %lu\n"
.LC23:
	.string	"Thread 1 operations: %lu\n"
.LC25:
	.string	"CPU time: %.6f seconds\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC27:
	.string	"Task clock (fallback): %.3f ms\n"
	.align 8
.LC28:
	.string	"Voluntary context switches: %ld\n"
	.align 8
.LC29:
	.string	"Involuntary context switches: %ld\n"
	.section	.rodata.str1.1
.LC30:
	.string	"Total context switches: %ld\n"
.LC31:
	.string	"Resource usage unavailable\n"
.LC32:
	.string	"Correctness: PASS\n"
.LC33:
	.string	"Correctness: FAIL\n"
	.section	.rodata.str1.8
	.align 8
.LC34:
	.string	"CSV,%s,%d,%.1f,%d,%.6f,%lu,%lu,%d\n"
	.align 8
.LC35:
	.string	"DETAIL,%s,%d,%d,%lu,%lu,%lu,%lu,%d,%lu,%lu,%d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB44:
	.cfi_startproc
	endbr64
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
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
	movq	%rsi, %rbx
	subq	$968, %rsp
	.cfi_def_cfa_offset 1024
	movq	%fs:40, %rax
	movq	%rax, 952(%rsp)
	xorl	%eax, %eax
	cmpl	$3, %edi
	je	.L33
	movq	(%rsi), %rdx
	movl	$1, %edi
	leaq	.LC2(%rip), %rsi
	call	__printf_chk@PLT
	movl	$1, 4(%rsp)
.L32:
	movq	952(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L61
	movl	4(%rsp), %eax
	addq	$968, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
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
.L33:
	.cfi_restore_state
	movq	8(%rsi), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	16(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, W(%rip)
	call	strtol@PLT
	movq	%rax, 8(%rsp)
	movq	%rax, %rdi
	movl	%eax, %r12d
	movl	W(%rip), %eax
	cmpl	$1, %eax
	setne	%cl
	cmpl	$10, %eax
	setne	%dl
	testb	%dl, %cl
	jne	.L56
	testl	%edi, %edi
	jle	.L56
	subl	$1, %eax
	je	.L52
	movsd	.LC1(%rip), %xmm3
	movsd	%xmm3, 16(%rsp)
.L37:
	movl	$1, %eax
	xorl	%esi, %esi
	movl	$3, %edx
	salq	$32, %rax
	leaq	barrier(%rip), %rdi
	movq	%rax, 392(%rsp)
	call	pthread_barrier_init@PLT
	testl	%eax, %eax
	jne	.L39
	leaq	worker(%rip), %r14
	xorl	%esi, %esi
	leaq	392(%rsp), %rcx
	leaq	400(%rsp), %rdi
	movq	%r14, %rdx
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L39
	leaq	396(%rsp), %rcx
	leaq	408(%rsp), %rdi
	movq	%r14, %rdx
	xorl	%esi, %esi
	call	pthread_create@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L39
	leaq	.LC4(%rip), %rdx
	leaq	.LC5(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	$2, %edx
	leaq	.LC6(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movl	W(%rip), %edx
	leaq	.LC7(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movl	$64, %edx
	leaq	.LC8(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movsd	16(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC9(%rip), %rsi
	movl	$1, %eax
	call	__printf_chk@PLT
	movl	%r12d, %edx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC10(%rip), %rsi
	leaq	240(%rsp), %r12
	call	__printf_chk@PLT
	movl	$20000000, %edx
	leaq	.LC11(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	movl	%ebp, %eax
	leaq	96(%rsp), %rdi
	movl	$36, %ecx
	rep stosl
	movq	%r12, %rdi
	leaq	96(%rsp), %rsi
	movq	%rcx, %rbx
	movl	$36, %ecx
	rep stosl
	xorl	%edi, %edi
	call	getrusage@PLT
	leaq	64(%rsp), %rsi
	movl	$1, %edi
	movl	%eax, %ebp
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L39
	movl	$60, %edi
	call	alarm@PLT
	movl	$1, %eax
	xchgl	go(%rip), %eax
	xorl	%esi, %esi
	movq	400(%rsp), %rdi
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L39
	movq	408(%rsp), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L39
	leaq	80(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, 4(%rsp)
	testl	%eax, %eax
	je	.L62
.L39:
	movl	$1, 4(%rsp)
	jmp	.L32
.L56:
	leaq	.LC3(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	$1, 4(%rsp)
	jmp	.L32
.L52:
	movsd	.LC0(%rip), %xmm4
	movsd	%xmm4, 16(%rsp)
	jmp	.L37
.L62:
	movabsq	$6364136223846793005, %r13
	xorl	%edi, %edi
	movabsq	$1442695040888963407, %r15
	call	alarm@PLT
	xorl	%edi, %edi
	movq	%r12, %rsi
	leaq	416(%rsp), %r12
	call	getrusage@PLT
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movq	%r12, %rdi
	orl	%ebp, %eax
	movl	$66, %ecx
	movl	W(%rip), %ebp
	sete	%al
	xorl	%r14d, %r14d
	movzbl	%al, %eax
	movl	%eax, 32(%rsp)
	movq	88(%rsp), %rax
	subq	72(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	movq	80(%rsp), %rax
	subq	64(%rsp), %rax
	divsd	.LC12(%rip), %xmm0
	cvtsi2sdq	%rax, %xmm1
	movq	%rbx, %rax
	rep stosq
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 24(%rsp)
	.p2align 4,,10
	.p2align 3
.L41:
	movl	%ebp, %esi
	movq	%r14, %rdi
	call	private_work
	movl	$64, %ecx
	movq	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L40:
	imulq	%r13, %rdx
	addq	%r15, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, 416(%rsp,%rsi,8)
	subl	$1, %ecx
	jne	.L40
	addq	$1, %r14
	cmpq	%rax, %rbx
	cmovb	%rax, %rbx
	cmpq	$20000000, %r14
	jne	.L41
	xorl	%ebp, %ebp
	xorl	%eax, %eax
	xorl	%r10d, %r10d
	xorl	%r11d, %r11d
	leaq	S(%rip), %rsi
	.p2align 4,,10
	.p2align 3
.L43:
	movq	(%r12,%rax), %rdx
	movq	(%rsi,%rax), %rcx
	addq	%rdx, %r10
	addq	%rcx, %r11
	cmpq	%rdx, %rcx
	setne	%dl
	addq	$8, %rax
	movzbl	%dl, %edx
	addl	%edx, %ebp
	cmpq	$512, %rax
	jne	.L43
	movq	512+S(%rip), %rax
	xorl	%r12d, %r12d
	testl	%ebp, %ebp
	jne	.L44
	xorl	%r12d, %r12d
	cmpq	$20000000, %rax
	sete	%r12b
.L44:
	movq	operations(%rip), %rdx
	xorl	%ecx, %ecx
	cmpq	%rbx, 520+S(%rip)
	cmovne	%ecx, %r12d
	movq	8+operations(%rip), %rax
	cmpq	$10000000, %rdx
	je	.L63
	xorl	%r12d, %r12d
.L46:
	cmpq	%rax, %rdx
	movq	%rax, %rdi
	movq	%r10, 56(%rsp)
	leaq	.LC13(%rip), %rsi
	cmovbe	%rdx, %rdi
	cmovnb	%rdx, %rax
	movq	%r11, 48(%rsp)
	movq	%rax, 40(%rsp)
	movq	%rdi, %r13
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movsd	24(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC14(%rip), %rsi
	movl	$1, %eax
	call	__printf_chk@PLT
	movl	$20000000, %edx
	leaq	.LC15(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	512+S(%rip), %rdx
	leaq	.LC16(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	56(%rsp), %rdx
	leaq	.LC17(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	48(%rsp), %rdx
	leaq	.LC18(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movl	%ebp, %edx
	leaq	.LC19(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	%rbx, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC20(%rip), %rsi
	call	__printf_chk@PLT
	movq	520+S(%rip), %rdx
	leaq	.LC21(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	operations(%rip), %rdx
	leaq	.LC22(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	8+operations(%rip), %rdx
	xorl	%eax, %eax
	leaq	.LC23(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	cmpl	$0, 32(%rsp)
	movq	48(%rsp), %r11
	movq	56(%rsp), %r10
	je	.L47
	movq	368(%rsp), %rax
	subq	224(%rsp), %rax
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movq	%rax, %r14
	movq	376(%rsp), %rax
	movl	$1, %edi
	subq	232(%rsp), %rax
	movq	%rax, %r15
	movq	248(%rsp), %rax
	subq	104(%rsp), %rax
	leaq	.LC25(%rip), %rsi
	cvtsi2sdq	%rax, %xmm0
	movsd	.LC24(%rip), %xmm2
	movq	240(%rsp), %rax
	subq	96(%rsp), %rax
	cvtsi2sdq	%rax, %xmm1
	movq	264(%rsp), %rax
	subq	120(%rsp), %rax
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rax, %xmm1
	movq	256(%rsp), %rax
	subq	112(%rsp), %rax
	divsd	%xmm2, %xmm1
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rax, %xmm2
	movl	$1, %eax
	addsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 32(%rsp)
	call	__printf_chk@PLT
	movsd	32(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC27(%rip), %rsi
	mulsd	.LC26(%rip), %xmm0
	movl	$1, %eax
	call	__printf_chk@PLT
	movq	%r14, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC28(%rip), %rsi
	addq	%r15, %r14
	call	__printf_chk@PLT
	movq	%r15, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC29(%rip), %rsi
	call	__printf_chk@PLT
	movq	%r14, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC30(%rip), %rsi
	call	__printf_chk@PLT
	movq	48(%rsp), %r11
	movq	56(%rsp), %r10
.L48:
	movq	%r10, 48(%rsp)
	movq	%r11, 32(%rsp)
	cmpl	$1, %r12d
	je	.L64
	leaq	.LC33(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	48(%rsp), %r10
	movq	32(%rsp), %r11
.L50:
	movq	%r11, 32(%rsp)
	movq	%r13, %r9
	movl	$2, %ecx
	leaq	.LC4(%rip), %rdx
	movq	%r10, 48(%rsp)
	movl	$1, %edi
	movl	$2, %eax
	leaq	.LC34(%rip), %rsi
	pushq	%r12
	.cfi_def_cfa_offset 1032
	pushq	48(%rsp)
	.cfi_def_cfa_offset 1040
	movq	24(%rsp), %r14
	movsd	40(%rsp), %xmm1
	movsd	32(%rsp), %xmm0
	movl	%r14d, %r8d
	call	__printf_chk@PLT
	movl	%r12d, (%rsp)
	movl	%r14d, %r8d
	xorl	%eax, %eax
	pushq	520+S(%rip)
	.cfi_def_cfa_offset 1048
	movl	W(%rip), %ecx
	movl	$20000000, %r9d
	leaq	.LC4(%rip), %rdx
	pushq	%rbx
	.cfi_def_cfa_offset 1056
	leaq	.LC35(%rip), %rsi
	movl	$1, %edi
	pushq	%rbp
	.cfi_def_cfa_offset 1064
	movq	72(%rsp), %r11
	pushq	%r11
	.cfi_def_cfa_offset 1072
	movq	96(%rsp), %r10
	pushq	%r10
	.cfi_def_cfa_offset 1080
	pushq	512+S(%rip)
	.cfi_def_cfa_offset 1088
	call	__printf_chk@PLT
	addq	$64, %rsp
	.cfi_def_cfa_offset 1024
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	jmp	.L32
.L47:
	leaq	.LC31(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	movq	%r10, 48(%rsp)
	movq	%r11, 32(%rsp)
	call	__printf_chk@PLT
	movq	48(%rsp), %r10
	movq	32(%rsp), %r11
	jmp	.L48
.L63:
	cmpq	$10000000, %rax
	cmovne	%ecx, %r12d
	jmp	.L46
.L64:
	leaq	.LC32(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	32(%rsp), %r11
	movq	48(%rsp), %r10
	jmp	.L50
.L61:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE44:
	.size	main, .-main
	.globl	operations
	.bss
	.align 16
	.type	operations, @object
	.size	operations, 16
operations:
	.zero	16
	.globl	go
	.align 4
	.type	go, @object
	.size	go, 4
go:
	.zero	4
	.globl	barrier
	.align 32
	.type	barrier, @object
	.size	barrier, 32
barrier:
	.zero	32
	.globl	W
	.align 4
	.type	W, @object
	.size	W, 4
W:
	.zero	4
	.globl	S
	.align 32
	.type	S, @object
	.size	S, 528
S:
	.zero	528
	.globl	last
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
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	0
	.long	1071644672
	.align 8
.LC1:
	.long	-1717986918
	.long	1069128089
	.align 8
.LC12:
	.long	0
	.long	1104006501
	.align 8
.LC24:
	.long	0
	.long	1093567616
	.align 8
.LC26:
	.long	0
	.long	1083129856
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
