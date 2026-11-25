	.file	"task3.c"
	.text
	.p2align 4
	.type	private_work, @function
private_work:
.LFB48:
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
.LFE48:
	.size	private_work, .-private_work
	.p2align 4
	.globl	timeout_handler
	.type	timeout_handler, @function
timeout_handler:
.LFB5526:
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
.LFE5526:
	.size	timeout_handler, .-timeout_handler
	.p2align 4
	.type	shared_work.constprop.0, @function
shared_work.constprop.0:
.LFB5530:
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
.LFE5530:
	.size	shared_work.constprop.0, .-shared_work.constprop.0
	.section	.text.unlikely,"ax",@progbits
.LCOLDB1:
	.text
.LHOTB1:
	.p2align 4
	.globl	take_lock
	.type	take_lock, @function
take_lock:
.LFB5523:
	.cfi_startproc
	endbr64
	cmpl	$4, lock_id(%rip)
	ja	.L56
	movl	lock_id(%rip), %eax
	leaq	.L24(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L24:
	.long	.L47-.L24
	.long	.L48-.L24
	.long	.L37-.L24
	.long	.L25-.L24
	.long	.L23-.L24
	.text
	.p2align 4,,10
	.p2align 3
.L56:
	ret
	.p2align 4,,10
	.p2align 3
.L37:
	movl	$16, %edx
	movl	$1, %ecx
.L26:
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L32
.L58:
	movl	%ecx, %eax
	xchgl	backoff_flag(%rip), %eax
	testl	%eax, %eax
	je	.L56
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L33:
	rep nop
	addl	$1, %eax
	cmpl	%eax, %edx
	jne	.L33
	leal	(%rdx,%rdx), %eax
	cmpl	$1024, %edx
	cmovl	%eax, %edx
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	jne	.L58
.L32:
	rep nop
	jmp	.L26
	.p2align 4,,10
	.p2align 3
.L48:
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L27:
	movl	ttas_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L30
	movl	%edx, %eax
	xchgl	ttas_flag(%rip), %eax
	testl	%eax, %eax
	je	.L59
.L30:
	rep nop
	jmp	.L27
	.p2align 4,,10
	.p2align 3
.L47:
	movl	$1, %edx
	jmp	.L28
	.p2align 4,,10
	.p2align 3
.L29:
	rep nop
.L28:
	movl	%edx, %eax
	xchgb	tas_flag(%rip), %al
	testb	%al, %al
	jne	.L29
	ret
	.p2align 4,,10
	.p2align 3
.L23:
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_lock@PLT
	testl	%eax, %eax
	jne	.L54
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L25:
	movl	$1, %edx
	lock xaddl	%edx, next_ticket(%rip)
	jmp	.L35
	.p2align 4,,10
	.p2align 3
.L36:
	rep nop
.L35:
	movl	now_serving(%rip), %eax
	cmpl	%edx, %eax
	jne	.L36
	ret
	.p2align 4,,10
	.p2align 3
.L59:
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	take_lock.cold, @function
take_lock.cold:
.LFSB5523:
.L54:
	.cfi_def_cfa_offset 16
	call	abort@PLT
	.cfi_endproc
.LFE5523:
	.text
	.size	take_lock, .-take_lock
	.section	.text.unlikely
	.size	take_lock.cold, .-take_lock.cold
.LCOLDE1:
	.text
.LHOTE1:
	.section	.text.unlikely
.LCOLDB2:
	.text
.LHOTB2:
	.p2align 4
	.globl	release_lock
	.type	release_lock, @function
release_lock:
.LFB5524:
	.cfi_startproc
	endbr64
	cmpl	$4, lock_id(%rip)
	ja	.L73
	movl	lock_id(%rip), %eax
	leaq	.L63(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L63:
	.long	.L67-.L63
	.long	.L66-.L63
	.long	.L65-.L63
	.long	.L64-.L63
	.long	.L62-.L63
	.text
.L73:
	ret
	.p2align 4,,10
	.p2align 3
.L64:
	lock addl	$1, now_serving(%rip)
	ret
	.p2align 4,,10
	.p2align 3
.L62:
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_unlock@PLT
	testl	%eax, %eax
	jne	.L71
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L67:
	movb	$0, tas_flag(%rip)
	ret
	.p2align 4,,10
	.p2align 3
.L66:
	movl	$0, ttas_flag(%rip)
	ret
	.p2align 4,,10
	.p2align 3
.L65:
	movl	$0, backoff_flag(%rip)
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	release_lock.cold, @function
release_lock.cold:
.LFSB5524:
.L71:
	.cfi_def_cfa_offset 16
	call	abort@PLT
	.cfi_endproc
.LFE5524:
	.text
	.size	release_lock, .-release_lock
	.section	.text.unlikely
	.size	release_lock.cold, .-release_lock.cold
.LCOLDE2:
	.text
.LHOTE2:
	.p2align 4
	.globl	worker
	.type	worker, @function
worker:
.LFB5525:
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
	movl	(%rdi), %r12d
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	jmp	.L76
	.p2align 4,,10
	.p2align 3
.L77:
	rep nop
.L76:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L77
	movl	fairness(%rip), %eax
	testl	%eax, %eax
	je	.L94
	xorl	%ebx, %ebx
	leaq	S(%rip), %r13
	movabsq	$1469598103934665603, %rbp
	movabsq	$6364136223846793005, %r15
	movabsq	$1442695040888963407, %r14
	movl	stop(%rip), %eax
	testl	%eax, %eax
	jne	.L95
	.p2align 4,,10
	.p2align 3
.L82:
	call	take_lock
	movl	$64, %edx
	movq	%rbp, %rax
	.p2align 4,,10
	.p2align 3
.L80:
	imulq	%r15, %rax
	addq	%r14, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, 0(%r13,%rcx,8)
	subl	$1, %edx
	jne	.L80
	addq	$1, 512+S(%rip)
	movabsq	$1469598103934665602, %rax
	cmpq	%rax, 520+S(%rip)
	ja	.L81
	movq	%rbp, 520+S(%rip)
.L81:
	call	release_lock
	addq	$1, %rbx
	movl	stop(%rip), %eax
	testl	%eax, %eax
	je	.L82
.L95:
	movslq	%r12d, %rax
	movq	%rax, 8(%rsp)
.L83:
	movq	8(%rsp), %rdi
	leaq	counts(%rip), %rax
	movq	%rbx, (%rax,%rdi,8)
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
	.p2align 4,,10
	.p2align 3
.L94:
	.cfi_restore_state
	movslq	%r12d, %rax
	xorl	%ebx, %ebx
	cmpq	iterations(%rip), %rax
	movq	%rax, 8(%rsp)
	movq	%rax, %r12
	jnb	.L83
	leaq	S(%rip), %rbp
	movabsq	$6364136223846793005, %r14
	movabsq	$1442695040888963407, %r13
	.p2align 4,,10
	.p2align 3
.L86:
	movl	W(%rip), %esi
	movq	%r12, %rdi
	call	private_work
	movq	%rax, %r15
	call	take_lock
	movq	%r15, %rdx
	movl	$64, %ecx
	.p2align 4,,10
	.p2align 3
.L84:
	imulq	%r14, %rdx
	addq	%r13, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, 0(%rbp,%rsi,8)
	subl	$1, %ecx
	jne	.L84
	addq	$1, 512+S(%rip)
	cmpq	520+S(%rip), %r15
	jbe	.L85
	movq	%r15, 520+S(%rip)
.L85:
	call	release_lock
	movslq	N(%rip), %rax
	addq	$1, %rbx
	addq	%rax, %r12
	cmpq	%r12, iterations(%rip)
	ja	.L86
	jmp	.L83
	.cfi_endproc
.LFE5525:
	.size	worker, .-worker
	.p2align 4
	.globl	elapsed
	.type	elapsed, @function
elapsed:
.LFB5527:
	.cfi_startproc
	endbr64
	subq	%rdi, %rdx
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	subq	%rsi, %rcx
	cvtsi2sdq	%rdx, %xmm1
	cvtsi2sdq	%rcx, %xmm0
	divsd	.LC3(%rip), %xmm0
	addsd	%xmm1, %xmm0
	ret
	.cfi_endproc
.LFE5527:
	.size	elapsed, .-elapsed
	.p2align 4
	.globl	usage_seconds
	.type	usage_seconds, @function
usage_seconds:
.LFB5528:
	.cfi_startproc
	endbr64
	pxor	%xmm0, %xmm0
	movsd	.LC4(%rip), %xmm2
	pxor	%xmm1, %xmm1
	cvtsi2sdq	16(%rsp), %xmm0
	cvtsi2sdq	8(%rsp), %xmm1
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	24(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	32(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	ret
	.cfi_endproc
.LFE5528:
	.size	usage_seconds, .-usage_seconds
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC5:
	.string	"0.1"
.LC6:
	.string	"NA"
.LC7:
	.string	"0.5"
.LC9:
	.string	"PASS"
.LC10:
	.string	"FAIL"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC11:
	.string	"Usage: %s mode lock N W run iterations\n"
	.section	.rodata.str1.1
.LC12:
	.string	"serial"
.LC13:
	.string	"fair"
.LC14:
	.string	"fixed"
	.section	.rodata.str1.8
	.align 8
.LC15:
	.string	"Mode=%s Lock=%s N=%d W=%d Run=%d\n"
	.section	.rodata.str1.1
.LC17:
	.string	"THREAD,%d,%lu\n"
.LC18:
	.string	"%.6f"
.LC19:
	.string	"%ld"
.LC20:
	.string	"%.9Lf"
.LC21:
	.string	"Time: %.6f s\n"
	.section	.rodata.str1.8
	.align 8
.LC22:
	.string	"Expected total: %lu Actual total: %lu\n"
	.align 8
.LC23:
	.string	"Expected histogram: %lu Actual histogram: %lu\n"
	.section	.rodata.str1.1
.LC24:
	.string	"Mismatched buckets: %d\n"
	.section	.rodata.str1.8
	.align 8
.LC25:
	.string	"Expected max: %lu Actual max: %lu\n"
	.align 8
.LC26:
	.string	"CPU time (task-clock fallback, s): %s\n"
	.section	.rodata.str1.1
.LC27:
	.string	"Context switches: %s\n"
.LC28:
	.string	"Max/min: %s\nJain: %s\n"
.LC29:
	.string	"Correctness: %s\n"
	.section	.rodata.str1.8
	.align 8
.LC30:
	.string	"CSV,%s,%d,%s,%d,%.6f,%lu,%lu,%d\n"
	.align 8
.LC31:
	.string	"METRICS,%lu,%lu,%lu,%lu,%lu,%d,%lu,%lu,%s,%s,%s,%s\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB5529:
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
	subq	$4096, %rsp
	.cfi_def_cfa_offset 4152
	orq	$0, (%rsp)
	subq	$616, %rsp
	.cfi_def_cfa_offset 4768
	movq	%fs:40, %rax
	movq	%rax, 4696(%rsp)
	xorl	%eax, %eax
	movq	%rsi, %rbx
	cmpl	$7, %edi
	jne	.L191
	movq	8(%rsi), %r12
	leaq	.LC12(%rip), %r13
	movq	%r13, %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	leaq	.LC13(%rip), %rsi
	movq	%r12, %rdi
	movl	%eax, %ebp
	call	strcmp@PLT
	xorl	%edx, %edx
	testl	%eax, %eax
	sete	%dl
	movl	%edx, fairness(%rip)
	testl	%ebp, %ebp
	je	.L101
	testl	%eax, %eax
	jne	.L192
.L101:
	movq	16(%rbx), %r14
	xorl	%r12d, %r12d
	movl	$-1, lock_id(%rip)
	leaq	lock_names(%rip), %r15
.L103:
	movq	(%r15,%r12,8), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L102
	movl	%r12d, lock_id(%rip)
.L102:
	addq	$1, %r12
	cmpq	$5, %r12
	jne	.L103
	movq	24(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	32(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, N(%rip)
	call	strtol@PLT
	movq	40(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, W(%rip)
	call	strtol@PLT
	movq	48(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, %r12
	call	strtoull@PLT
	movl	N(%rip), %r15d
	movq	%rax, iterations(%rip)
	movq	%rax, %r14
	leal	-1(%r15), %eax
	cmpl	$255, %eax
	ja	.L190
	testl	%r12d, %r12d
	jle	.L190
	testl	%ebp, %ebp
	je	.L193
	cmpl	$0, lock_id(%rip)
	js	.L190
.L106:
	cmpl	$0, fairness(%rip)
	movl	W(%rip), %r9d
	je	.L107
	testl	%r9d, %r9d
	jne	.L190
	leaq	.LC6(%rip), %rax
	movq	%rax, 24(%rsp)
.L108:
	movq	16(%rbx), %rcx
	movq	8(%rbx), %rdx
	pushq	%rdi
	.cfi_def_cfa_offset 4776
	movl	%r15d, %r8d
	pushq	%r12
	.cfi_def_cfa_offset 4784
	leaq	.LC15(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	call	__sysv_signal@PLT
	popq	%r8
	.cfi_def_cfa_offset 4776
	popq	%r9
	.cfi_def_cfa_offset 4768
	testl	%ebp, %ebp
	je	.L109
	movl	N(%rip), %eax
	xorl	%esi, %esi
	leaq	barrier(%rip), %rdi
	leal	1(%rax), %edx
	call	pthread_barrier_init@PLT
	testl	%eax, %eax
	jne	.L190
	leaq	1488(%rsp), %r14
	xorl	%r15d, %r15d
	leaq	worker(%rip), %r13
	jmp	.L110
.L111:
	movl	%r15d, (%r14)
	leaq	2512(%rsp,%r15,8), %rdi
	movq	%r14, %rcx
	xorl	%esi, %esi
	movq	%r13, %rdx
	addq	$1, %r15
	addq	$4, %r14
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L190
.L110:
	cmpl	%r15d, N(%rip)
	jg	.L111
	leaq	barrier(%rip), %rdi
	leaq	288(%rsp), %r14
	call	pthread_barrier_wait@PLT
	xorl	%eax, %eax
	leaq	144(%rsp), %rdi
	movl	$36, %ecx
	rep stosl
	movl	$36, %ecx
	movq	%r14, %rdi
	leaq	144(%rsp), %rsi
	rep stosl
	xorl	%edi, %edi
	call	getrusage@PLT
	leaq	112(%rsp), %rsi
	movl	$1, %edi
	movl	%eax, (%rsp)
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L190
	movl	$60, %edi
	call	alarm@PLT
	movl	$1, %eax
	xchgl	go(%rip), %eax
	cmpl	$0, fairness(%rip)
	je	.L146
	movdqa	112(%rsp), %xmm4
	leaq	128(%rsp), %r15
	movaps	%xmm4, 128(%rsp)
	addq	$1, 128(%rsp)
.L115:
	xorl	%ecx, %ecx
	movq	%r15, %rdx
	movl	$1, %esi
	movl	$1, %edi
	call	clock_nanosleep@PLT
	cmpl	$4, %eax
	je	.L115
	testl	%eax, %eax
	jne	.L190
	movl	$1, %eax
	xchgl	stop(%rip), %eax
.L146:
	xorl	%r15d, %r15d
.L117:
	cmpl	%r15d, N(%rip)
	jle	.L114
	movq	2512(%rsp,%r15,8), %rdi
	xorl	%esi, %esi
	addq	$1, %r15
	call	pthread_join@PLT
	testl	%eax, %eax
	je	.L117
.L190:
	movl	$1, %r10d
.L98:
	movq	4696(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L194
	addq	$4712, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	movl	%r10d, %eax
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
.L191:
	.cfi_restore_state
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC11(%rip), %rdx
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %r10d
	jmp	.L98
.L192:
	leaq	.LC14(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L101
	jmp	.L190
.L193:
	cmpl	$1, %r15d
	jne	.L190
	movq	16(%rbx), %rdi
	movq	%r13, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L106
	jmp	.L190
.L107:
	cmpl	$1, %r9d
	setne	%dl
	cmpl	$10, %r9d
	setne	%al
	testb	%al, %dl
	jne	.L190
	testq	%r14, %r14
	je	.L190
	cmpl	$1, %r9d
	leaq	.LC5(%rip), %rdx
	leaq	.LC7(%rip), %rax
	cmovne	%rdx, %rax
	movq	%rax, 24(%rsp)
	jmp	.L108
.L109:
	movl	%ebp, %eax
	leaq	144(%rsp), %rdi
	movl	$36, %ecx
	leaq	288(%rsp), %r14
	leaq	144(%rsp), %rsi
	rep stosl
	movl	$36, %ecx
	movq	%r14, %rdi
	rep stosl
	xorl	%edi, %edi
	call	getrusage@PLT
	leaq	112(%rsp), %rsi
	movl	$1, %edi
	movl	%eax, (%rsp)
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L190
	movl	$60, %edi
	xorl	%r13d, %r13d
	leaq	S(%rip), %r15
	call	alarm@PLT
	jmp	.L143
.L113:
	movl	W(%rip), %esi
	movq	%r13, %rdi
	addq	$1, %r13
	call	private_work
	movq	%r15, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L143:
	movq	iterations(%rip), %rax
	cmpq	%r13, %rax
	ja	.L113
	movq	%rax, counts(%rip)
.L114:
	leaq	128(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	movl	%eax, 16(%rsp)
	jne	.L190
	xorl	%edi, %edi
	leaq	.LC17(%rip), %r13
	call	alarm@PLT
	movq	%r14, %rsi
	xorl	%edi, %edi
	leaq	counts(%rip), %r14
	call	getrusage@PLT
	orl	(%rsp), %eax
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	sete	%al
	movl	16(%rsp), %r10d
	xorl	%r15d, %r15d
	xorl	%r11d, %r11d
	movzbl	%al, %eax
	fldz
	movl	%ebp, 40(%rsp)
	movq	%r11, %rbp
	movl	%eax, 32(%rsp)
	movq	136(%rsp), %rax
	subq	120(%rsp), %rax
	movq	%r12, 64(%rsp)
	cvtsi2sdq	%rax, %xmm0
	movq	128(%rsp), %rax
	subq	112(%rsp), %rax
	divsd	.LC3(%rip), %xmm0
	cvtsi2sdq	%rax, %xmm1
	movq	counts(%rip), %rax
	movq	%rbx, 80(%rsp)
	movq	%r15, %rbx
	movl	$1, 104(%rsp)
	fstpt	(%rsp)
	movq	%rax, %r12
	movq	%rax, %r15
	addsd	%xmm1, %xmm0
	movl	%r10d, 72(%rsp)
	movsd	%xmm0, 56(%rsp)
	jmp	.L119
.L122:
	movq	(%r14,%rbx,8), %rcx
	addq	%rcx, %rbp
	cmpq	%rcx, %r12
	movq	%rcx, 16(%rsp)
	fildq	16(%rsp)
	cmova	%rcx, %r12
	cmpq	%rcx, %r15
	cmovb	%rcx, %r15
	testq	%rcx, %rcx
	jns	.L120
	fadds	.LC16(%rip)
.L120:
	fmul	%st(0), %st
	fldt	(%rsp)
	faddp	%st, %st(1)
	fstpt	(%rsp)
	testl	%edx, %edx
	jne	.L121
	movslq	%eax, %rdi
	movq	iterations(%rip), %rax
	xorl	%edx, %edx
	divq	%rdi
	cmpq	%rbx, %rdx
	seta	%dl
	movzbl	%dl, %edx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpq	%rdx, %rcx
	cmove	104(%rsp), %eax
	movl	%eax, 104(%rsp)
.L121:
	movl	%r8d, %edx
	movq	%r13, %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	addq	$1, %rbx
.L119:
	movl	N(%rip), %eax
	movl	fairness(%rip), %edx
	movl	%ebx, %r8d
	cmpl	%ebx, %eax
	jg	.L122
	leaq	432(%rsp), %r8
	xorl	%eax, %eax
	movq	%rbp, %r11
	xorl	%r13d, %r13d
	movl	$66, %ecx
	movq	%r8, %rdi
	movq	%r12, 48(%rsp)
	movl	40(%rsp), %ebp
	rep stosq
	movq	%r15, 88(%rsp)
	movq	64(%rsp), %r12
	movl	72(%rsp), %r10d
	movq	80(%rsp), %rbx
	testl	%edx, %edx
	jne	.L195
	movq	%rbx, 16(%rsp)
	movq	%r11, %r15
	movq	%r13, %rbx
	movq	%r8, %r14
	movl	%r10d, %r13d
	jmp	.L123
.L127:
	movl	W(%rip), %esi
	movq	%rbx, %rdi
	addq	$1, %rbx
	call	private_work
	movq	%r14, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L123:
	cmpq	%rbx, iterations(%rip)
	ja	.L127
	movq	16(%rsp), %rbx
	movq	%r15, %r11
	movl	%r13d, %r10d
	movq	%r14, %r8
.L126:
	xorl	%r13d, %r13d
	xorl	%eax, %eax
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	leaq	S(%rip), %rsi
	.p2align 4,,10
	.p2align 3
.L129:
	movq	(%rsi,%rax), %rdx
	movq	(%r8,%rax), %rcx
	addq	%rdx, %r15
	addq	%rcx, %r14
	cmpq	%rdx, %rcx
	setne	%dl
	addq	$8, %rax
	movzbl	%dl, %edx
	addl	%edx, %r13d
	cmpq	$512, %rax
	jne	.L129
	movq	944(%rsp), %rax
	movq	952(%rsp), %rcx
	cmpq	%rax, 512+S(%rip)
	movq	%rax, 40(%rsp)
	movq	%rcx, 16(%rsp)
	je	.L196
.L151:
	movl	$0, 104(%rsp)
.L130:
	pxor	%xmm0, %xmm0
	cmpl	$0, 32(%rsp)
	movq	$16718, 4560(%rsp)
	movq	$0, 4568(%rsp)
	movq	$16718, 4592(%rsp)
	movq	$0, 4600(%rsp)
	movq	$16718, 4624(%rsp)
	movq	$0, 4632(%rsp)
	movq	$16718, 4656(%rsp)
	movq	$0, 4664(%rsp)
	movaps	%xmm0, 4576(%rsp)
	movaps	%xmm0, 4608(%rsp)
	movaps	%xmm0, 4640(%rsp)
	movaps	%xmm0, 4672(%rsp)
	jne	.L183
	leaq	4560(%rsp), %rax
	movq	%rax, 80(%rsp)
	leaq	4592(%rsp), %rax
	movq	%rax, 64(%rsp)
.L132:
	cmpl	$0, fairness(%rip)
	je	.L189
	testq	%r11, %r11
	jne	.L185
.L189:
	leaq	4624(%rsp), %rax
	movq	%rax, 32(%rsp)
	leaq	4656(%rsp), %rax
	movq	%rax, 72(%rsp)
.L133:
	movsd	56(%rsp), %xmm0
	leaq	.LC21(%rip), %rsi
	movl	$1, %edi
	movl	$1, %eax
	movl	%r10d, 96(%rsp)
	movq	%r11, (%rsp)
	call	__printf_chk@PLT
	movq	40(%rsp), %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	movq	512+S(%rip), %rcx
	leaq	.LC22(%rip), %rsi
	call	__printf_chk@PLT
	movq	%r15, %rcx
	movq	%r14, %rdx
	movl	$1, %edi
	leaq	.LC23(%rip), %rsi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	%r13d, %edx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC24(%rip), %rsi
	call	__printf_chk@PLT
	movq	16(%rsp), %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	movq	520+S(%rip), %rcx
	leaq	.LC25(%rip), %rsi
	call	__printf_chk@PLT
	movq	80(%rsp), %rdx
	leaq	.LC26(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	64(%rsp), %rdx
	leaq	.LC27(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	72(%rsp), %rcx
	movq	32(%rsp), %rdx
	xorl	%eax, %eax
	leaq	.LC28(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	cmpl	$0, 104(%rsp)
	leaq	.LC10(%rip), %rax
	leaq	.LC9(%rip), %rdx
	cmove	%rax, %rdx
	leaq	.LC29(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	16(%rbx), %rdx
	movl	%r12d, %r9d
	movl	N(%rip), %ecx
	pushq	%rax
	.cfi_def_cfa_offset 4776
	movl	112(%rsp), %eax
	leaq	.LC30(%rip), %rsi
	movl	$1, %edi
	pushq	%rax
	.cfi_def_cfa_offset 4784
	movl	$1, %eax
	pushq	104(%rsp)
	.cfi_def_cfa_offset 4792
	pushq	72(%rsp)
	.cfi_def_cfa_offset 4800
	movsd	88(%rsp), %xmm0
	movq	56(%rsp), %r8
	call	__printf_chk@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 4768
	xorl	%eax, %eax
	movq	%r14, %r9
	pushq	72(%rsp)
	.cfi_def_cfa_offset 4776
	movq	512+S(%rip), %r8
	movl	$1, %edi
	leaq	.LC31(%rip), %rsi
	pushq	40(%rsp)
	.cfi_def_cfa_offset 4784
	pushq	80(%rsp)
	.cfi_def_cfa_offset 4792
	pushq	104(%rsp)
	.cfi_def_cfa_offset 4800
	pushq	520+S(%rip)
	.cfi_def_cfa_offset 4808
	pushq	56(%rsp)
	.cfi_def_cfa_offset 4816
	pushq	%r13
	.cfi_def_cfa_offset 4824
	pushq	%r15
	.cfi_def_cfa_offset 4832
	movq	104(%rsp), %rcx
	movq	64(%rsp), %rdx
	call	__printf_chk@PLT
	addq	$64, %rsp
	.cfi_def_cfa_offset 4768
	testl	%ebp, %ebp
	movl	96(%rsp), %r10d
	jne	.L197
.L142:
	leaq	mutex(%rip), %rdi
	movl	%r10d, (%rsp)
	call	pthread_mutex_destroy@PLT
	movl	(%rsp), %r10d
	jmp	.L98
.L196:
	cmpq	%rcx, 520+S(%rip)
	jne	.L151
	testl	%r13d, %r13d
	jne	.L151
	jmp	.L130
.L183:
	pxor	%xmm0, %xmm0
	movsd	.LC4(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	296(%rsp), %xmm0
	leaq	4560(%rsp), %rax
	movq	416(%rsp), %r9
	movl	$32, %ecx
	movq	%rax, %rdi
	movq	%rax, 80(%rsp)
	movl	$1, %edx
	subq	272(%rsp), %r9
	movl	$32, %esi
	movl	$1, %eax
	movl	%r10d, 96(%rsp)
	addq	424(%rsp), %r9
	cvtsi2sdq	288(%rsp), %xmm1
	subq	280(%rsp), %r9
	leaq	.LC18(%rip), %r8
	movq	%r11, 72(%rsp)
	divsd	%xmm2, %xmm0
	movq	%r9, 32(%rsp)
	cvtsi2sdq	144(%rsp), %xmm3
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	304(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	312(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	152(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	160(%rsp), %xmm3
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	168(%rsp), %xmm3
	divsd	%xmm2, %xmm3
	addsd	%xmm3, %xmm1
	subsd	%xmm1, %xmm0
	call	__snprintf_chk@PLT
	movq	32(%rsp), %r9
	movl	$32, %ecx
	xorl	%eax, %eax
	leaq	4592(%rsp), %rdi
	movl	$1, %edx
	movl	$32, %esi
	leaq	.LC19(%rip), %r8
	movq	%rdi, 64(%rsp)
	call	__snprintf_chk@PLT
	movl	96(%rsp), %r10d
	movq	72(%rsp), %r11
	jmp	.L132
.L197:
	leaq	barrier(%rip), %rdi
	movl	%r10d, (%rsp)
	call	pthread_barrier_destroy@PLT
	movl	(%rsp), %r10d
	jmp	.L142
.L195:
	leaq	960(%rsp), %rdi
	movl	$66, %ecx
	movq	%r8, 16(%rsp)
	movabsq	$1469598103934665603, %rsi
	rep stosq
	leaq	960(%rsp), %rdi
	call	shared_work.constprop.0
	movq	16(%rsp), %r8
	xorl	%eax, %eax
.L124:
	movq	(%rdi,%rax), %rdx
	imulq	%r11, %rdx
	movq	%rdx, (%r8,%rax)
	addq	$8, %rax
	cmpq	$512, %rax
	jne	.L124
	movq	%r11, 944(%rsp)
	testq	%r11, %r11
	je	.L150
	movabsq	$1469598103934665603, %rax
	movq	%rax, 952(%rsp)
	jmp	.L126
.L185:
	cmpq	$0, 48(%rsp)
	jne	.L134
	leaq	4624(%rsp), %rax
	movl	$6712937, 4624(%rsp)
	movq	%rax, 32(%rsp)
.L135:
	movq	%r11, 72(%rsp)
	fildq	72(%rsp)
	testq	%r11, %r11
	jns	.L140
	fadds	.LC16(%rip)
.L140:
	fmul	%st(0), %st
	movl	%r10d, 108(%rsp)
	movl	$32, %ecx
	xorl	%eax, %eax
	fildl	N(%rip)
	movq	%r11, 96(%rsp)
	leaq	4656(%rsp), %rdi
	movl	$32, %esi
	movq	%rdi, 72(%rsp)
	leaq	.LC20(%rip), %r8
	fldt	(%rsp)
	pushq	%rdx
	.cfi_def_cfa_offset 4776
	pushq	%rdx
	.cfi_def_cfa_offset 4784
	movl	$1, %edx
	fmulp	%st, %st(1)
	fdivrp	%st, %st(1)
	fstpt	(%rsp)
	call	__snprintf_chk@PLT
	popq	%rcx
	.cfi_def_cfa_offset 4776
	popq	%rsi
	.cfi_def_cfa_offset 4768
	movl	108(%rsp), %r10d
	movq	96(%rsp), %r11
	jmp	.L133
.L150:
	movl	$0, 104(%rsp)
	jmp	.L126
.L134:
	movq	88(%rsp), %rax
	testq	%rax, %rax
	js	.L136
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L137:
	movq	48(%rsp), %rax
	testq	%rax, %rax
	js	.L138
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rax, %xmm1
.L139:
	divsd	%xmm1, %xmm0
	movl	$32, %ecx
	movl	$1, %edx
	movl	$32, %esi
	leaq	4624(%rsp), %rax
	leaq	.LC18(%rip), %r8
	movl	%r10d, 96(%rsp)
	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	movl	$1, %eax
	movq	%r11, 72(%rsp)
	call	__snprintf_chk@PLT
	movl	96(%rsp), %r10d
	movq	72(%rsp), %r11
	jmp	.L135
.L136:
	movq	88(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movq	%rcx, %rax
	andl	$1, %ecx
	shrq	%rax
	orq	%rcx, %rax
	cvtsi2sdq	%rax, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L137
.L138:
	movq	48(%rsp), %rcx
	pxor	%xmm1, %xmm1
	movq	%rcx, %rax
	andl	$1, %ecx
	shrq	%rax
	orq	%rcx, %rax
	cvtsi2sdq	%rax, %xmm1
	addsd	%xmm1, %xmm1
	jmp	.L139
.L194:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE5529:
	.size	main, .-main
	.globl	stop
	.bss
	.align 4
	.type	stop, @object
	.size	stop, 4
stop:
	.zero	4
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
	.globl	counts
	.align 32
	.type	counts, @object
	.size	counts, 2048
counts:
	.zero	2048
	.globl	iterations
	.align 8
	.type	iterations, @object
	.size	iterations, 8
iterations:
	.zero	8
	.globl	fairness
	.align 4
	.type	fairness, @object
	.size	fairness, 4
fairness:
	.zero	4
	.globl	W
	.align 4
	.type	W, @object
	.size	W, 4
W:
	.zero	4
	.globl	N
	.align 4
	.type	N, @object
	.size	N, 4
N:
	.zero	4
	.globl	S
	.align 32
	.type	S, @object
	.size	S, 528
S:
	.zero	528
	.globl	mutex
	.align 32
	.type	mutex, @object
	.size	mutex, 40
mutex:
	.zero	40
	.globl	now_serving
	.align 4
	.type	now_serving, @object
	.size	now_serving, 4
now_serving:
	.zero	4
	.globl	next_ticket
	.align 4
	.type	next_ticket, @object
	.size	next_ticket, 4
next_ticket:
	.zero	4
	.globl	backoff_flag
	.align 4
	.type	backoff_flag, @object
	.size	backoff_flag, 4
backoff_flag:
	.zero	4
	.globl	ttas_flag
	.align 4
	.type	ttas_flag, @object
	.size	ttas_flag, 4
ttas_flag:
	.zero	4
	.globl	tas_flag
	.type	tas_flag, @object
	.size	tas_flag, 1
tas_flag:
	.zero	1
	.globl	lock_id
	.align 4
	.type	lock_id, @object
	.size	lock_id, 4
lock_id:
	.zero	4
	.globl	lock_names
	.section	.rodata.str1.1
.LC33:
	.string	"tas"
.LC34:
	.string	"ttas"
.LC35:
	.string	"backoff"
.LC36:
	.string	"ticket"
.LC37:
	.string	"mutex"
	.section	.data.rel.local,"aw"
	.align 32
	.type	lock_names, @object
	.size	lock_names, 40
lock_names:
	.quad	.LC33
	.quad	.LC34
	.quad	.LC35
	.quad	.LC36
	.quad	.LC37
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	5495882810672693584
	.quad	6076850431274341471
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC3:
	.long	0
	.long	1104006501
	.align 8
.LC4:
	.long	0
	.long	1093567616
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC16:
	.long	1602224128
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
