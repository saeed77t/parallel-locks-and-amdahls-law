	.file	"task4.c"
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
.LFB5555:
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
.LFE5555:
	.size	timeout_handler, .-timeout_handler
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"clock_gettime"
	.text
	.p2align 4
	.type	now_seconds, @function
now_seconds:
.LFB5551:
	.cfi_startproc
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	$1, %edi
	movq	%fs:40, %rax
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rsi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L21
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	cvtsi2sdq	(%rsp), %xmm1
	cvtsi2sdq	8(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movq	24(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L22
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L21:
	.cfi_restore_state
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L22:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE5551:
	.size	now_seconds, .-now_seconds
	.p2align 4
	.type	shared_work.constprop.0, @function
shared_work.constprop.0:
.LFB5561:
	.cfi_startproc
	movq	%rsi, %rax
	movl	$64, %edx
	movabsq	$6364136223846793005, %r9
	movabsq	$1442695040888963407, %r8
	.p2align 4,,10
	.p2align 3
.L24:
	imulq	%r9, %rax
	addq	%r8, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, (%rdi,%rcx,8)
	subl	$1, %edx
	jne	.L24
	addq	$1, 512(%rdi)
	cmpq	%rsi, 520(%rdi)
	jnb	.L23
	movq	%rsi, 520(%rdi)
.L23:
	ret
	.cfi_endproc
.LFE5561:
	.size	shared_work.constprop.0, .-shared_work.constprop.0
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC3:
	.string	"pthread_barrier_wait failed: %d\n"
	.section	.text.unlikely,"ax",@progbits
.LCOLDB5:
	.text
.LHOTB5:
	.p2align 4
	.type	worker, @function
worker:
.LFB5554:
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
	movq	%rdi, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$360, %rsp
	.cfi_def_cfa_offset 416
	movq	%fs:40, %rax
	movq	%rax, 344(%rsp)
	xorl	%eax, %eax
	leaq	48(%rsp), %rbp
	movq	%rbp, %rdi
	rep stosq
	leaq	192(%rsp), %rdi
	movl	$18, %ecx
	movq	%rdi, 24(%rsp)
	rep stosq
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	leal	1(%rax), %edx
	cmpl	$1, %edx
	jbe	.L28
	jmp	.L74
	.p2align 4,,10
	.p2align 3
.L29:
	rep nop
.L28:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L29
	movq	%rbp, %rsi
	movl	$1, %edi
	xorl	%ebx, %ebx
	call	getrusage@PLT
	movslq	(%r12), %r15
	cmpq	iterations(%rip), %r15
	movl	%eax, 12(%rsp)
	jnb	.L30
	movq	%r12, 16(%rsp)
	leaq	.L33(%rip), %rbp
	movl	$1, %r14d
	leaq	mutex(%rip), %r13
	.p2align 4,,10
	.p2align 3
.L56:
	movl	W(%rip), %esi
	movq	%r15, %rdi
	call	private_work
	movl	lock_id(%rip), %edi
	movq	%rax, %r12
	cmpl	$4, %edi
	ja	.L31
	movslq	0(%rbp,%rdi,4), %rax
	addq	%rbp, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L33:
	.long	.L64-.L33
	.long	.L36-.L33
	.long	.L62-.L33
	.long	.L34-.L33
	.long	.L32-.L33
	.text
	.p2align 4,,10
	.p2align 3
.L39:
	rep nop
.L36:
	movl	ttas_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L39
	movl	%r14d, %eax
	xchgl	ttas_flag(%rip), %eax
	testl	%eax, %eax
	jne	.L36
	jmp	.L73
	.p2align 4,,10
	.p2align 3
.L64:
	movl	$1, %edx
	jmp	.L37
	.p2align 4,,10
	.p2align 3
.L38:
	rep nop
.L37:
	movl	%edx, %eax
	xchgb	tas_flag(%rip), %al
	testb	%al, %al
	jne	.L38
	jmp	.L73
	.p2align 4,,10
	.p2align 3
.L62:
	movl	$16, %edx
.L35:
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L41
.L75:
	movl	%r14d, %eax
	xchgl	backoff_flag(%rip), %eax
	testl	%eax, %eax
	je	.L73
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L42:
	rep nop
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L42
	leal	(%rdx,%rdx), %eax
	cmpl	$1024, %edx
	cmovl	%eax, %edx
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	jne	.L75
.L41:
	rep nop
	jmp	.L35
	.p2align 4,,10
	.p2align 3
.L32:
	movq	%r13, %rdi
	call	pthread_mutex_lock@PLT
	testl	%eax, %eax
	jne	.L46
.L73:
	movl	lock_id(%rip), %edi
.L31:
	movq	%r12, %rax
	movl	$64, %edx
	leaq	S(%rip), %rsi
	movabsq	$6364136223846793005, %r10
	movabsq	$1442695040888963407, %r9
	.p2align 4,,10
	.p2align 3
.L47:
	imulq	%r10, %rax
	addq	%r9, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, (%rsi,%rcx,8)
	subl	$1, %edx
	jne	.L47
	addq	$1, 512+S(%rip)
	cmpq	520+S(%rip), %r12
	jbe	.L48
	movq	%r12, 520+S(%rip)
.L48:
	cmpl	$4, %edi
	ja	.L49
	leaq	.L51(%rip), %rdx
	movl	%edi, %edi
	movslq	(%rdx,%rdi,4), %rax
	addq	%rdx, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L51:
	.long	.L55-.L51
	.long	.L54-.L51
	.long	.L53-.L51
	.long	.L52-.L51
	.long	.L50-.L51
	.text
	.p2align 4,,10
	.p2align 3
.L52:
	lock addq	$1, now_serving(%rip)
.L49:
	movslq	N(%rip), %rax
	addq	$1, %rbx
	addq	%rax, %r15
	cmpq	%r15, iterations(%rip)
	ja	.L56
	movq	16(%rsp), %r12
.L30:
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L76
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movl	12(%rsp), %eax
	cvtsi2sdq	32(%rsp), %xmm1
	cvtsi2sdq	40(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%r12)
	testl	%eax, %eax
	je	.L77
.L59:
	movl	%ebp, 40(%r12)
	movq	%rbx, 8(%r12)
	movq	344(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L78
	addq	$360, %rsp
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
.L53:
	.cfi_restore_state
	movl	$0, backoff_flag(%rip)
	jmp	.L49
	.p2align 4,,10
	.p2align 3
.L54:
	movl	$0, ttas_flag(%rip)
	jmp	.L49
	.p2align 4,,10
	.p2align 3
.L50:
	movq	%r13, %rdi
	call	pthread_mutex_unlock@PLT
	testl	%eax, %eax
	je	.L49
	jmp	.L46
	.p2align 4,,10
	.p2align 3
.L55:
	movb	$0, tas_flag(%rip)
	jmp	.L49
	.p2align 4,,10
	.p2align 3
.L34:
	movl	$1, %edx
	lock xaddq	%rdx, next_ticket(%rip)
	jmp	.L44
	.p2align 4,,10
	.p2align 3
.L45:
	rep nop
.L44:
	movq	now_serving(%rip), %rax
	cmpq	%rax, %rdx
	jne	.L45
	jmp	.L73
.L77:
	movq	24(%rsp), %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L59
	pxor	%xmm0, %xmm0
	movsd	.LC4(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	200(%rsp), %xmm0
	movq	320(%rsp), %rax
	subq	176(%rsp), %rax
	movl	$1, %ebp
	cvtsi2sdq	48(%rsp), %xmm3
	addq	328(%rsp), %rax
	subq	184(%rsp), %rax
	cvtsi2sdq	192(%rsp), %xmm1
	movq	%rax, 32(%r12)
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	208(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	216(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	56(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	64(%rsp), %xmm3
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	72(%rsp), %xmm3
	divsd	%xmm2, %xmm3
	addsd	%xmm3, %xmm1
	subsd	%xmm1, %xmm0
	movsd	%xmm0, 24(%r12)
	jmp	.L59
.L78:
	call	__stack_chk_fail@PLT
.L76:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L74:
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC3(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	worker.cold, @function
worker.cold:
.LFSB5554:
.L46:
	.cfi_def_cfa_offset 416
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	abort@PLT
	.cfi_endproc
.LFE5554:
	.text
	.size	worker, .-worker
	.section	.text.unlikely
	.size	worker.cold, .-worker.cold
.LCOLDE5:
	.text
.LHOTE5:
	.section	.rodata.str1.1
.LC6:
	.string	"0.1"
.LC7:
	.string	"0.5"
.LC9:
	.string	"PASS"
.LC10:
	.string	"FAIL"
	.section	.rodata.str1.8
	.align 8
.LC11:
	.string	"Usage: %s mode lock N W run iterations [ref_file [F_label]]\n"
	.section	.rodata.str1.1
.LC12:
	.string	"makeref"
.LC13:
	.string	"serial"
.LC14:
	.string	"fixed"
.LC15:
	.string	"-"
.LC16:
	.string	"w"
.LC17:
	.string	"%lu %lu\n"
.LC18:
	.string	"%lu\n"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"Reference saved to %s (W=%d iters=%lu)\n"
	.section	.rodata.str1.1
.LC20:
	.string	"r"
.LC21:
	.string	"%lu %lu"
.LC22:
	.string	"%lu"
.LC23:
	.string	"%.6f"
.LC24:
	.string	"%ld"
	.section	.rodata.str1.8
	.align 8
.LC25:
	.string	"Time: %.6f s | CPU: %s s | CtxSw: %s | Mismatch: %d | Status: %s\n"
	.align 8
.LC26:
	.string	"CSV,%s,%d,%s,%d,%.6f,%lu,%lu,%d\n"
	.section	.rodata.str1.1
.LC27:
	.string	"METRICS,%lu,%lu,%lu,%d,%s,%s\n"
	.section	.rodata.str1.8
	.align 8
.LC28:
	.string	"Mode=%s Lock=%s N=%d W=%d F=%s Run=%d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB5558:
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
	subq	$3064, %rsp
	.cfi_def_cfa_offset 3120
	movq	%fs:40, %rax
	movq	%rax, 3048(%rsp)
	xorl	%eax, %eax
	leal	-7(%rdi), %eax
	cmpl	$2, %eax
	ja	.L173
	movq	8(%rsi), %r13
	movl	%edi, %ebp
	leaq	.LC12(%rip), %rsi
	leaq	.LC13(%rip), %r14
	movq	%r13, %rdi
	call	strcmp@PLT
	movq	%r14, %rsi
	movq	%r13, %rdi
	movl	%eax, %r12d
	call	strcmp@PLT
	leaq	.LC14(%rip), %rsi
	movq	%r13, %rdi
	movl	%eax, %r15d
	call	strcmp@PLT
	testl	%r12d, %r12d
	sete	%cl
	testl	%r15d, %r15d
	sete	%dl
	orl	%edx, %ecx
	testl	%eax, %eax
	je	.L82
	testb	%cl, %cl
	jne	.L82
.L91:
	movl	$1, %r12d
.L79:
	movq	3048(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L174
	addq	$3064, %rsp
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
.L82:
	.cfi_restore_state
	movq	24(%rbx), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	movb	%cl, 8(%rsp)
	call	strtol@PLT
	movq	32(%rbx), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	movq	%rax, 24(%rsp)
	movl	%eax, N(%rip)
	call	strtol@PLT
	movq	40(%rbx), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	movl	%eax, 48(%rsp)
	movq	%rax, %r13
	movl	%eax, W(%rip)
	call	strtol@PLT
	movq	48(%rbx), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, 16(%rsp)
	call	strtoull@PLT
	cmpl	$7, %ebp
	movzbl	8(%rsp), %ecx
	movq	%rax, iterations(%rip)
	movq	%rax, %rdx
	je	.L136
	movq	%rax, 32(%rsp)
	movq	56(%rbx), %rax
	leaq	.LC15(%rip), %rsi
	movb	%cl, 40(%rsp)
	movq	%rax, %rdi
	movq	%rax, 8(%rsp)
	call	strcmp@PLT
	movq	32(%rsp), %rdx
	movzbl	40(%rsp), %ecx
	testl	%eax, %eax
	movl	$0, %eax
	cmovne	8(%rsp), %rax
	cmpl	$9, %ebp
	movq	%rax, 8(%rsp)
	jne	.L83
	movq	64(%rbx), %rax
	movq	%rax, 32(%rsp)
	jmp	.L85
.L136:
	movq	$0, 8(%rsp)
.L83:
	cmpl	$3, %r13d
	leaq	.LC7(%rip), %rsi
	leaq	.LC6(%rip), %rax
	cmovl	%rsi, %rax
	movq	%rax, 32(%rsp)
.L85:
	cmpl	$0, 16(%rsp)
	setle	%al
	testl	%r13d, %r13d
	setle	%sil
	orl	%esi, %eax
	testq	%rdx, %rdx
	sete	%sil
	orb	%sil, %al
	jne	.L91
	movl	24(%rsp), %eax
	subl	$1, %eax
	cmpl	$255, %eax
	ja	.L91
	testl	%r12d, %r12d
	je	.L175
	testb	%cl, %cl
	je	.L93
	cmpl	$1, 24(%rsp)
	jne	.L91
	movq	16(%rbx), %r12
	movq	%r14, %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L91
	movl	16(%rsp), %eax
	movq	8(%rbx), %rdx
	movl	%r13d, %r9d
	movq	%r12, %rcx
	movl	$1, %r8d
	movl	$1, %edi
	xorl	%r13d, %r13d
	pushq	%rax
	.cfi_def_cfa_offset 3128
	leaq	.LC28(%rip), %rsi
	xorl	%eax, %eax
	leaq	workers(%rip), %rbp
	pushq	40(%rsp)
	.cfi_def_cfa_offset 3136
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	leaq	272(%rsp), %r12
	call	fflush@PLT
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	call	signal@PLT
	movl	$12288, %edx
	movq	%rbp, %rdi
	xorl	%esi, %esi
	call	memset@PLT
	leaq	128(%rsp), %rdi
	movl	%r14d, %eax
	movl	$36, %ecx
	rep stosl
	movl	$36, %ecx
	movq	%r12, %rdi
	leaq	128(%rsp), %rsi
	rep stosl
	xorl	%edi, %edi
	leaq	S(%rip), %rbp
	call	getrusage@PLT
	movl	%eax, 56(%rsp)
	call	now_seconds
	movl	$60, %edi
	movsd	%xmm0, 40(%rsp)
	call	alarm@PLT
	popq	%rsi
	.cfi_def_cfa_offset 3128
	popq	%rdi
	.cfi_def_cfa_offset 3120
	jmp	.L133
.L98:
	movl	W(%rip), %esi
	movq	%r13, %rdi
	addq	$1, %r13
	call	private_work
	movq	%rbp, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L133:
	movq	iterations(%rip), %r14
	cmpq	%r13, %r14
	ja	.L98
	call	now_seconds
	subsd	24(%rsp), %xmm0
	xorl	%edi, %edi
	movsd	%xmm0, 24(%rsp)
	call	alarm@PLT
	cmpl	$0, 40(%rsp)
	movq	%r14, 8+workers(%rip)
	je	.L99
.L171:
	pxor	%xmm1, %xmm1
.L102:
	movq	8+workers(%rip), %r8
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	movl	%r15d, 48(%rsp)
	movq	%rbx, 88(%rsp)
	xorl	%edi, %edi
	movl	$1, %r13d
	xorl	%r11d, %r11d
	movslq	N(%rip), %r12
	movq	%rbp, 96(%rsp)
	movq	%rdx, %r15
	leaq	workers(%rip), %rsi
	movl	$1, %r14d
	movapd	%xmm1, %xmm0
	movq	%r8, %rbx
	movq	%rcx, %rbp
	movq	iterations(%rip), %r9
	movq	%r12, %r10
	movsd	%xmm1, 40(%rsp)
	jmp	.L112
.L115:
	movq	8(%rsi), %rcx
	movq	%r9, %rax
	addq	%rcx, %rbp
	cmpq	%rcx, %r8
	cmova	%rcx, %r8
	cmpq	%rcx, %rbx
	cmovb	%rcx, %rbx
	xorl	%edx, %edx
	divq	%r12
	cmpq	%rdi, %rdx
	seta	%dl
	movzbl	%dl, %edx
	addq	%rax, %rdx
	movl	40(%rsi), %eax
	cmpq	%rdx, %rcx
	cmovne	%r11d, %r13d
	testl	%eax, %eax
	je	.L114
	addsd	24(%rsi), %xmm0
	addq	32(%rsi), %r15
	movl	%r14d, %eax
.L114:
	addq	$1, %rdi
	addq	$48, %rsi
	movl	%eax, %r14d
.L112:
	cmpl	%edi, %r10d
	jg	.L115
	leaq	400(%rsp), %r9
	movl	$66, %ecx
	xorl	%eax, %eax
	movq	%rbp, 64(%rsp)
	movq	%r9, %rdi
	movq	%rbx, 80(%rsp)
	movq	96(%rsp), %rbp
	rep stosq
	movq	8(%rsp), %rdi
	movq	%r15, 104(%rsp)
	movq	88(%rsp), %rbx
	movl	48(%rsp), %r15d
	movq	%r8, 72(%rsp)
	movl	%r14d, 60(%rsp)
	movl	%r13d, 48(%rsp)
	movsd	%xmm0, 40(%rsp)
	testq	%rdi, %rdi
	je	.L117
	leaq	.LC20(%rip), %rsi
	movq	%r9, 8(%rsp)
	call	fopen@PLT
	movq	8(%rsp), %r9
	testq	%rax, %rax
	movq	%rax, %r13
	je	.L117
	leaq	912(%rsp), %rax
	leaq	920(%rsp), %rcx
	movq	%r13, %rdi
	movq	%rax, 88(%rsp)
	movq	%rax, %rdx
	xorl	%eax, %eax
	leaq	.LC21(%rip), %rsi
	call	__isoc99_fscanf@PLT
	leaq	.LC22(%rip), %r12
	movq	8(%rsp), %r9
	cmpl	$2, %eax
	jne	.L172
	movq	%rbx, 8(%rsp)
	movq	88(%rsp), %r14
	movq	%r9, %rbx
	movq	%r9, 96(%rsp)
	jmp	.L122
.L120:
	addq	$8, %rbx
	cmpq	%r14, %rbx
	je	.L176
.L122:
	xorl	%eax, %eax
	movq	%rbx, %rdx
	movq	%r12, %rsi
	movq	%r13, %rdi
	call	__isoc99_fscanf@PLT
	subl	$1, %eax
	je	.L120
	movq	96(%rsp), %r9
	movq	8(%rsp), %rbx
	movq	%r9, 8(%rsp)
.L172:
	movq	%r13, %rdi
	call	fclose@PLT
	movq	8(%rsp), %r9
.L117:
	xorl	%r12d, %r12d
	movq	%r9, %r13
	jmp	.L121
.L124:
	movl	W(%rip), %esi
	movq	%r12, %rdi
	addq	$1, %r12
	call	private_work
	movq	%r13, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L121:
	cmpq	%r12, iterations(%rip)
	ja	.L124
	movq	%r13, %r9
.L123:
	xorl	%eax, %eax
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L126:
	movq	0(%rbp,%rax), %rdx
	movq	(%r9,%rax), %rcx
	addq	%rdx, %r14
	addq	%rcx, %r13
	cmpq	%rdx, %rcx
	setne	%dl
	addq	$8, %rax
	movzbl	%dl, %edx
	addl	%edx, %r12d
	cmpq	$512, %rax
	jne	.L126
	movq	912(%rsp), %rax
	cmpq	%rax, 512+S(%rip)
	je	.L177
.L127:
	pxor	%xmm0, %xmm0
	cmpl	$0, 60(%rsp)
	movq	$16718, 2976(%rsp)
	movq	$0, 2984(%rsp)
	movq	$16718, 3008(%rsp)
	movq	$0, 3016(%rsp)
	movaps	%xmm0, 2992(%rsp)
	movaps	%xmm0, 3024(%rsp)
	jne	.L140
	leaq	2976(%rsp), %r11
	leaq	3008(%rsp), %rbp
.L132:
	movl	$0, 48(%rsp)
	leaq	.LC10(%rip), %r9
.L129:
	movsd	24(%rsp), %xmm0
	movl	%r12d, %r8d
	movq	%r11, %rdx
	movq	%rbp, %rcx
	movl	$1, %edi
	movl	$1, %eax
	movq	%r11, 8(%rsp)
	leaq	.LC25(%rip), %rsi
	call	__printf_chk@PLT
	movq	16(%rbx), %rdx
	movl	N(%rip), %ecx
	leaq	.LC26(%rip), %rsi
	pushq	%r8
	.cfi_def_cfa_offset 3128
	movl	56(%rsp), %eax
	movl	$1, %edi
	pushq	%rax
	.cfi_def_cfa_offset 3136
	movl	$1, %eax
	pushq	96(%rsp)
	.cfi_def_cfa_offset 3144
	pushq	96(%rsp)
	.cfi_def_cfa_offset 3152
	movsd	56(%rsp), %xmm0
	movl	48(%rsp), %r9d
	movq	64(%rsp), %r8
	call	__printf_chk@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 3120
	movl	%r12d, %r9d
	movq	%r14, %r8
	pushq	%rbp
	.cfi_def_cfa_offset 3128
	movq	16(%rsp), %r11
	movq	%r13, %rcx
	leaq	.LC27(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	pushq	%r11
	.cfi_def_cfa_offset 3136
	movq	80(%rsp), %rdx
	call	__printf_chk@PLT
	popq	%r9
	.cfi_def_cfa_offset 3128
	popq	%r10
	.cfi_def_cfa_offset 3120
	testl	%r15d, %r15d
	jne	.L178
.L130:
	leaq	mutex(%rip), %rdi
	xorl	%r12d, %r12d
	call	pthread_mutex_destroy@PLT
	jmp	.L79
.L173:
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC11(%rip), %rdx
	movl	$1, %r12d
	call	__fprintf_chk@PLT
	jmp	.L79
.L175:
	cmpq	$0, 8(%rsp)
	je	.L91
	leaq	928(%rsp), %rbx
	xorl	%eax, %eax
	xorl	%ebp, %ebp
	movq	%rdx, %r13
	movl	$66, %ecx
	movq	%rbx, %rdi
	movl	48(%rsp), %r14d
	rep stosq
.L90:
	movq	%rbp, %rdi
	movl	%r14d, %esi
	addq	$1, %rbp
	call	private_work
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
	cmpq	%rbp, %r13
	ja	.L90
	movq	8(%rsp), %rdi
	leaq	.LC16(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L91
	movq	1448(%rsp), %r8
	movq	%rax, %rdi
	xorl	%eax, %eax
	movq	1440(%rsp), %rcx
	leaq	.LC17(%rip), %rdx
	movl	$1, %esi
	leaq	1440(%rsp), %r14
	call	__fprintf_chk@PLT
	leaq	.LC18(%rip), %r13
	.p2align 4,,10
	.p2align 3
.L92:
	movq	(%rbx), %rcx
	movq	%r13, %rdx
	movl	$1, %esi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	addq	$8, %rbx
	call	__fprintf_chk@PLT
	cmpq	%rbx, %r14
	jne	.L92
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	iterations(%rip), %r8
	xorl	%eax, %eax
	movl	W(%rip), %ecx
	movq	8(%rsp), %rdx
	leaq	.LC19(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	jmp	.L79
.L93:
	movl	$-1, lock_id(%rip)
	movq	16(%rbx), %r12
	xorl	%ebp, %ebp
	leaq	lock_names(%rip), %r14
.L96:
	movq	(%r14,%rbp,8), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L95
	movl	%ebp, lock_id(%rip)
.L95:
	addq	$1, %rbp
	cmpq	$5, %rbp
	jne	.L96
	cmpl	$0, lock_id(%rip)
	js	.L91
	movl	16(%rsp), %eax
	movq	8(%rbx), %rdx
	movq	%r12, %rcx
	movl	%r13d, %r9d
	leaq	.LC28(%rip), %rsi
	movl	$1, %edi
	leaq	workers(%rip), %rbp
	pushq	%rax
	.cfi_def_cfa_offset 3128
	xorl	%eax, %eax
	pushq	40(%rsp)
	.cfi_def_cfa_offset 3136
	movl	40(%rsp), %r8d
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	call	signal@PLT
	movl	$12288, %edx
	xorl	%esi, %esi
	movq	%rbp, %rdi
	call	memset@PLT
	movl	N(%rip), %eax
	xorl	%esi, %esi
	leaq	barrier(%rip), %rdi
	leal	1(%rax), %edx
	call	pthread_barrier_init@PLT
	movl	%eax, 56(%rsp)
	popq	%rdx
	.cfi_def_cfa_offset 3128
	popq	%rcx
	.cfi_def_cfa_offset 3120
	testl	%eax, %eax
	jne	.L91
	movl	$0, go(%rip)
	movq	%rbp, %r12
	xorl	%r14d, %r14d
	leaq	worker(%rip), %r13
	jmp	.L103
.L104:
	movl	%r14d, (%r12)
	movq	%r12, %rcx
	movq	%r13, %rdx
	xorl	%esi, %esi
	leaq	928(%rsp,%r14,8), %rdi
	addq	$48, %r12
	addq	$1, %r14
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L91
.L103:
	cmpl	%r14d, N(%rip)
	jg	.L104
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	movl	%eax, %ecx
	leal	1(%rax), %eax
	cmpl	$1, %eax
	ja	.L179
	call	now_seconds
	movl	$60, %edi
	xorl	%r13d, %r13d
	movsd	%xmm0, 48(%rsp)
	call	alarm@PLT
	movl	$1, go(%rip)
	jmp	.L106
.L107:
	movq	928(%rsp,%r13,8), %rdi
	xorl	%esi, %esi
	addq	$1, %r13
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L91
.L106:
	movl	N(%rip), %r14d
	cmpl	%r13d, %r14d
	jg	.L107
	xorl	%edi, %edi
	call	alarm@PLT
	pxor	%xmm1, %xmm1
	movl	40(%rsp), %eax
	movsd	%xmm1, 24(%rsp)
	jmp	.L108
.L111:
	movsd	16(%rbp), %xmm0
	subsd	48(%rsp), %xmm0
	addl	$1, %eax
	addq	$48, %rbp
	maxsd	24(%rsp), %xmm0
	movsd	%xmm0, 24(%rsp)
.L108:
	cmpl	%eax, %r14d
	jg	.L111
	leaq	S(%rip), %rbp
	jmp	.L102
.L140:
	movl	$0, 48(%rsp)
.L131:
	movsd	40(%rsp), %xmm0
	movl	$32, %ecx
	movl	$1, %edx
	leaq	2976(%rsp), %r11
	movq	%r11, %rdi
	movl	$32, %esi
	movl	$1, %eax
	movq	%r11, 8(%rsp)
	leaq	.LC23(%rip), %r8
	leaq	3008(%rsp), %rbp
	call	__snprintf_chk@PLT
	movq	104(%rsp), %r9
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movl	$32, %ecx
	movl	$1, %edx
	movl	$32, %esi
	leaq	.LC24(%rip), %r8
	call	__snprintf_chk@PLT
	movq	8(%rsp), %r11
.L128:
	cmpl	$0, 48(%rsp)
	leaq	.LC9(%rip), %r9
	jne	.L129
	jmp	.L132
.L177:
	movq	920(%rsp), %rax
	cmpq	%rax, 520+S(%rip)
	jne	.L127
	testl	%r12d, %r12d
	jne	.L127
	pxor	%xmm0, %xmm0
	cmpl	$0, 60(%rsp)
	movq	$16718, 2976(%rsp)
	leaq	2976(%rsp), %r11
	movaps	%xmm0, 2992(%rsp)
	leaq	3008(%rsp), %rbp
	movq	$0, 2984(%rsp)
	movq	$16718, 3008(%rsp)
	movq	$0, 3016(%rsp)
	movaps	%xmm0, 3024(%rsp)
	je	.L128
	jmp	.L131
.L178:
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	jmp	.L130
.L99:
	xorl	%edi, %edi
	movq	%r12, %rsi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L171
	pxor	%xmm0, %xmm0
	movsd	.LC4(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	112(%rsp), %xmm3
	movq	384(%rsp), %rax
	subq	240(%rsp), %rax
	movl	$1, 40+workers(%rip)
	cvtsi2sdq	264(%rsp), %xmm0
	addq	392(%rsp), %rax
	subq	248(%rsp), %rax
	cvtsi2sdq	256(%rsp), %xmm1
	movq	%rax, 32+workers(%rip)
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	272(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	280(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	120(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	128(%rsp), %xmm3
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	136(%rsp), %xmm3
	divsd	%xmm2, %xmm3
	addsd	%xmm3, %xmm1
	subsd	%xmm1, %xmm0
	movsd	%xmm0, 24+workers(%rip)
	jmp	.L171
.L176:
	movq	96(%rsp), %r9
	movq	%r13, %rdi
	movq	8(%rsp), %rbx
	movq	%r9, 8(%rsp)
	call	fclose@PLT
	movq	8(%rsp), %r9
	jmp	.L123
.L174:
	call	__stack_chk_fail@PLT
.L179:
	movq	stderr(%rip), %rdi
	leaq	.LC3(%rip), %rdx
	movl	$1, %esi
	xorl	%eax, %eax
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5558:
	.size	main, .-main
	.local	go
	.comm	go,4,4
	.local	barrier
	.comm	barrier,32,32
	.local	workers
	.comm	workers,12288,32
	.local	iterations
	.comm	iterations,8,8
	.data
	.align 4
	.type	W, @object
	.size	W, 4
W:
	.long	1
	.align 4
	.type	N, @object
	.size	N, 4
N:
	.long	1
	.local	S
	.comm	S,528,64
	.local	mutex
	.comm	mutex,40,64
	.local	now_serving
	.comm	now_serving,8,64
	.local	next_ticket
	.comm	next_ticket,8,64
	.local	backoff_flag
	.comm	backoff_flag,4,64
	.local	ttas_flag
	.comm	ttas_flag,4,64
	.local	tas_flag
	.comm	tas_flag,1,64
	.align 4
	.type	lock_id, @object
	.size	lock_id, 4
lock_id:
	.long	-1
	.section	.rodata.str1.1
.LC29:
	.string	"tas"
.LC30:
	.string	"ttas"
.LC31:
	.string	"backoff"
.LC32:
	.string	"ticket"
.LC33:
	.string	"mutex"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	lock_names, @object
	.size	lock_names, 40
lock_names:
	.quad	.LC29
	.quad	.LC30
	.quad	.LC31
	.quad	.LC32
	.quad	.LC33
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
.LC4:
	.long	0
	.long	1093567616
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
