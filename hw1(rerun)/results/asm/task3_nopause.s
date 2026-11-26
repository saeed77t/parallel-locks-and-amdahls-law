	.file	"task3.c"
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
	.section	.text.unlikely,"ax",@progbits
.LCOLDB0:
	.text
.LHOTB0:
	.p2align 4
	.type	take_lock, @function
take_lock:
.LFB76:
	.cfi_startproc
	cmpl	$4, lock_id(%rip)
	ja	.L49
	movl	lock_id(%rip), %eax
	leaq	.L17(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L17:
	.long	.L37-.L17
	.long	.L38-.L17
	.long	.L28-.L17
	.long	.L18-.L17
	.long	.L16-.L17
	.text
	.p2align 4,,10
	.p2align 3
.L49:
	ret
	.p2align 4,,10
	.p2align 3
.L28:
	movl	$16, %edx
	movl	$1, %ecx
	.p2align 4,,10
	.p2align 3
.L24:
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L24
	movl	%ecx, %eax
	xchgl	backoff_flag(%rip), %eax
	testl	%eax, %eax
	je	.L49
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L25:
	addl	$1, %eax
	cmpl	%eax, %edx
	jne	.L25
	leal	(%rdx,%rdx), %eax
	cmpl	$1024, %edx
	cmovl	%eax, %edx
	jmp	.L24
	.p2align 4,,10
	.p2align 3
.L38:
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L22:
	movl	ttas_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L22
	movl	%edx, %eax
	xchgl	ttas_flag(%rip), %eax
	testl	%eax, %eax
	jne	.L22
	ret
	.p2align 4,,10
	.p2align 3
.L37:
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L21:
	movl	%edx, %eax
	xchgb	tas_flag(%rip), %al
	testb	%al, %al
	jne	.L21
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_lock@PLT
	testl	%eax, %eax
	jne	.L47
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L18:
	movl	$1, %edx
	lock xaddq	%rdx, next_ticket(%rip)
	.p2align 4,,10
	.p2align 3
.L27:
	movq	now_serving(%rip), %rax
	cmpq	%rdx, %rax
	jne	.L27
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	take_lock.cold, @function
take_lock.cold:
.LFSB76:
.L47:
	.cfi_def_cfa_offset 16
	call	abort@PLT
	.cfi_endproc
.LFE76:
	.text
	.size	take_lock, .-take_lock
	.section	.text.unlikely
	.size	take_lock.cold, .-take_lock.cold
.LCOLDE0:
	.text
.LHOTE0:
	.section	.text.unlikely
.LCOLDB1:
	.text
.LHOTB1:
	.p2align 4
	.type	release_lock, @function
release_lock:
.LFB77:
	.cfi_startproc
	cmpl	$4, lock_id(%rip)
	ja	.L64
	movl	lock_id(%rip), %eax
	leaq	.L54(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L54:
	.long	.L58-.L54
	.long	.L57-.L54
	.long	.L56-.L54
	.long	.L55-.L54
	.long	.L53-.L54
	.text
.L64:
	ret
	.p2align 4,,10
	.p2align 3
.L55:
	lock addq	$1, now_serving(%rip)
	ret
	.p2align 4,,10
	.p2align 3
.L53:
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_unlock@PLT
	testl	%eax, %eax
	jne	.L62
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L58:
	movb	$0, tas_flag(%rip)
	ret
	.p2align 4,,10
	.p2align 3
.L57:
	movl	$0, ttas_flag(%rip)
	ret
	.p2align 4,,10
	.p2align 3
.L56:
	movl	$0, backoff_flag(%rip)
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	release_lock.cold, @function
release_lock.cold:
.LFSB77:
.L62:
	.cfi_def_cfa_offset 16
	call	abort@PLT
	.cfi_endproc
.LFE77:
	.text
	.size	release_lock, .-release_lock
	.section	.text.unlikely
	.size	release_lock.cold, .-release_lock.cold
.LCOLDE1:
	.text
.LHOTE1:
	.p2align 4
	.type	timeout_handler, @function
timeout_handler:
.LFB82:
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
	movdqa	.LC2(%rip), %xmm0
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
.LFE82:
	.size	timeout_handler, .-timeout_handler
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC3:
	.string	"clock_gettime"
	.text
	.p2align 4
	.type	now_seconds, @function
now_seconds:
.LFB78:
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
	jne	.L73
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	cvtsi2sdq	(%rsp), %xmm1
	cvtsi2sdq	8(%rsp), %xmm0
	divsd	.LC4(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movq	24(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L74
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L73:
	.cfi_restore_state
	leaq	.LC3(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L74:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE78:
	.size	now_seconds, .-now_seconds
	.p2align 4
	.type	shared_work.constprop.0, @function
shared_work.constprop.0:
.LFB88:
	.cfi_startproc
	movq	%rsi, %rax
	movl	$64, %edx
	movabsq	$6364136223846793005, %r9
	movabsq	$1442695040888963407, %r8
	.p2align 4,,10
	.p2align 3
.L76:
	imulq	%r9, %rax
	addq	%r8, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, (%rdi,%rcx,8)
	subl	$1, %edx
	jne	.L76
	addq	$1, 512(%rdi)
	cmpq	%rsi, 520(%rdi)
	jnb	.L75
	movq	%rsi, 520(%rdi)
.L75:
	ret
	.cfi_endproc
.LFE88:
	.size	shared_work.constprop.0, .-shared_work.constprop.0
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"pthread_barrier_wait failed: %d\n"
	.text
	.p2align 4
	.type	worker, @function
worker:
.LFB81:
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
	subq	$360, %rsp
	.cfi_def_cfa_offset 416
	movq	%rdi, 8(%rsp)
	leaq	48(%rsp), %r12
	movq	%r12, %rdi
	movq	%fs:40, %rax
	movq	%rax, 344(%rsp)
	xorl	%eax, %eax
	rep stosq
	leaq	192(%rsp), %rdi
	movl	$18, %ecx
	movq	%rdi, 24(%rsp)
	rep stosq
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	leal	1(%rax), %edx
	cmpl	$1, %edx
	ja	.L104
	.p2align 4,,10
	.p2align 3
.L80:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L80
	movq	%r12, %rsi
	movl	$1, %edi
	call	getrusage@PLT
	movl	fairness(%rip), %edx
	movl	%eax, 20(%rsp)
	testl	%edx, %edx
	je	.L105
	movl	stop(%rip), %eax
	xorl	%ebx, %ebx
	leaq	S(%rip), %r15
	movabsq	$1469598103934665603, %r14
	movabsq	$6364136223846793005, %r13
	movabsq	$1442695040888963407, %r12
	testl	%eax, %eax
	jne	.L86
	.p2align 4,,10
	.p2align 3
.L85:
	call	take_lock
	movl	$64, %edx
	movq	%r14, %rax
	.p2align 4,,10
	.p2align 3
.L83:
	imulq	%r13, %rax
	addq	%r12, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, (%r15,%rcx,8)
	subl	$1, %edx
	jne	.L83
	addq	$1, 512+S(%rip)
	movabsq	$1469598103934665602, %rax
	cmpq	%rax, 520+S(%rip)
	ja	.L84
	movq	%r14, 520+S(%rip)
.L84:
	call	release_lock
	movl	stop(%rip), %eax
	addq	$1, %rbx
	testl	%eax, %eax
	je	.L85
.L86:
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L106
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movq	8(%rsp), %rax
	cvtsi2sdq	32(%rsp), %xmm1
	cvtsi2sdq	40(%rsp), %xmm0
	divsd	.LC4(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%rax)
	movl	20(%rsp), %eax
	testl	%eax, %eax
	je	.L107
.L92:
	movq	8(%rsp), %rax
	movl	%r14d, 40(%rax)
	movq	%rbx, 8(%rax)
	movq	344(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L108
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
.L105:
	.cfi_restore_state
	movq	8(%rsp), %rax
	xorl	%ebx, %ebx
	movslq	(%rax), %r13
	cmpq	iterations(%rip), %r13
	jnb	.L86
	leaq	S(%rip), %r14
	movabsq	$6364136223846793005, %r12
	movabsq	$1442695040888963407, %r15
	.p2align 4,,10
	.p2align 3
.L89:
	movl	W(%rip), %esi
	movq	%r13, %rdi
	call	private_work
	movq	%rax, %rbp
	call	take_lock
	movq	%rbp, %rdx
	movl	$64, %ecx
	.p2align 4,,10
	.p2align 3
.L87:
	imulq	%r12, %rdx
	addq	%r15, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, (%r14,%rsi,8)
	subl	$1, %ecx
	jne	.L87
	addq	$1, 512+S(%rip)
	cmpq	520+S(%rip), %rbp
	jbe	.L88
	movq	%rbp, 520+S(%rip)
.L88:
	call	release_lock
	movslq	N(%rip), %rax
	addq	$1, %rbx
	addq	%rax, %r13
	cmpq	%r13, iterations(%rip)
	ja	.L89
	jmp	.L86
.L107:
	movq	24(%rsp), %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L92
	pxor	%xmm0, %xmm0
	movsd	.LC6(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	200(%rsp), %xmm0
	movq	8(%rsp), %rdi
	movq	320(%rsp), %rax
	movl	$1, %r14d
	cvtsi2sdq	48(%rsp), %xmm3
	subq	176(%rsp), %rax
	addq	328(%rsp), %rax
	cvtsi2sdq	192(%rsp), %xmm1
	subq	184(%rsp), %rax
	movq	%rax, 32(%rdi)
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
	movsd	%xmm0, 24(%rdi)
	jmp	.L92
.L108:
	call	__stack_chk_fail@PLT
.L104:
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC5(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
.L106:
	leaq	.LC3(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE81:
	.size	worker, .-worker
	.section	.rodata.str1.1
.LC9:
	.string	"PASS"
.LC10:
	.string	"FAIL"
.LC11:
	.string	"0.5"
.LC12:
	.string	"0.1"
.LC13:
	.string	"NA"
	.section	.rodata.str1.8
	.align 8
.LC14:
	.string	"Usage: %s mode lock N W run iterations [ref_file [F_label [fair_ms]]]\n"
	.section	.rodata.str1.1
.LC15:
	.string	"makeref"
.LC16:
	.string	"serial"
.LC17:
	.string	"fair"
.LC18:
	.string	"fixed"
.LC19:
	.string	"-"
.LC20:
	.string	"w"
.LC21:
	.string	"%lu %lu\n"
.LC22:
	.string	"%lu\n"
	.section	.rodata.str1.8
	.align 8
.LC23:
	.string	"Reference saved to %s (W=%d iters=%lu)\n"
	.align 8
.LC24:
	.string	"Mode=%s Lock=%s N=%d W=%d F=%s Run=%d\n"
	.section	.rodata.str1.1
.LC26:
	.string	"THREAD,%d,%lu\n"
.LC27:
	.string	"r"
.LC28:
	.string	"%lu %lu"
.LC29:
	.string	"%lu"
.LC30:
	.string	"%.6f"
.LC31:
	.string	"%ld"
.LC32:
	.string	"%.9Lf"
	.section	.rodata.str1.8
	.align 8
.LC33:
	.string	"Time: %.6f s | CPU: %s s | CtxSw: %s | Mismatch: %d | Max/min: %s | Jain: %s | Status: %s\n"
	.align 8
.LC34:
	.string	"CSV,%s,%d,%s,%d,%.6f,%lu,%lu,%d\n"
	.align 8
.LC35:
	.string	"METRICS,%lu,%lu,%lu,%lu,%lu,%d,%lu,%lu,%s,%s,%s,%s\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB85:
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
	movq	%rsi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$3656, %rsp
	.cfi_def_cfa_offset 3712
	movq	%fs:40, %rax
	movq	%rax, 3640(%rsp)
	xorl	%eax, %eax
	leal	-7(%rdi), %eax
	cmpl	$3, %eax
	ja	.L244
	movq	8(%rsi), %r15
	movl	%edi, %ebx
	leaq	.LC15(%rip), %rsi
	leaq	.LC16(%rip), %r14
	movq	%r15, %rdi
	call	strcmp@PLT
	movq	%r14, %rsi
	movq	%r15, %rdi
	movl	%eax, %r12d
	call	strcmp@PLT
	leaq	.LC17(%rip), %rsi
	movq	%r15, %rdi
	movl	%eax, 12(%rsp)
	call	strcmp@PLT
	leaq	.LC18(%rip), %rsi
	movq	%r15, %rdi
	testl	%eax, %eax
	movl	%eax, 32(%rsp)
	sete	%al
	sete	%r13b
	movzbl	%al, %eax
	movl	%eax, fairness(%rip)
	call	strcmp@PLT
	movl	12(%rsp), %r8d
	testl	%r12d, %r12d
	sete	%cl
	testl	%r8d, %r8d
	sete	%dl
	orb	%dl, %cl
	movb	%cl, 88(%rsp)
	jne	.L112
	testl	%eax, %eax
	je	.L112
	testb	%r13b, %r13b
	jne	.L112
.L148:
	movl	$1, %r12d
.L109:
	movq	3640(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L245
	addq	$3656, %rsp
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
.L112:
	.cfi_restore_state
	movq	24(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	32(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, 16(%rsp)
	movl	%eax, N(%rip)
	call	strtol@PLT
	movq	40(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movl	%eax, W(%rip)
	movq	%rax, %r13
	movl	%eax, %r15d
	call	strtol@PLT
	movq	48(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, 40(%rsp)
	call	strtoull@PLT
	movq	%rax, 48(%rsp)
	movq	%rax, iterations(%rip)
	cmpl	$7, %ebx
	je	.L188
	movq	56(%rbp), %rax
	leaq	.LC19(%rip), %rsi
	movq	%rax, %rdi
	movq	%rax, (%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	movl	$0, %eax
	cmovne	(%rsp), %rax
	movq	%rax, (%rsp)
	cmpl	$8, %ebx
	je	.L113
	movq	64(%rbp), %rax
	movq	%rax, 56(%rsp)
	cmpl	$10, %ebx
	je	.L115
.L240:
	movl	$1000, %ebx
.L116:
	movl	16(%rsp), %eax
	subl	$1, %eax
	cmpl	$255, %eax
	ja	.L148
	cmpl	$0, 40(%rsp)
	jle	.L148
	testl	%r12d, %r12d
	jne	.L119
	testl	%r13d, %r13d
	setle	%al
	cmpq	$0, 48(%rsp)
	sete	%dl
	orb	%dl, %al
	jne	.L148
	cmpq	$0, (%rsp)
	je	.L148
	movl	$66, %ecx
	xorl	%eax, %eax
	movq	48(%rsp), %r13
	xorl	%ebp, %ebp
	leaq	1456(%rsp), %rbx
	movq	%rbx, %rdi
	rep stosq
.L123:
	movq	%rbp, %rdi
	movl	%r15d, %esi
	addq	$1, %rbp
	call	private_work
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
	cmpq	%rbp, %r13
	ja	.L123
	movq	(%rsp), %rdi
	leaq	.LC20(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L148
	movq	1976(%rsp), %r8
	movq	%rax, %rdi
	xorl	%eax, %eax
	movq	1968(%rsp), %rcx
	leaq	.LC21(%rip), %rdx
	movl	$1, %esi
	leaq	1968(%rsp), %r14
	call	__fprintf_chk@PLT
	leaq	.LC22(%rip), %r13
	.p2align 4,,10
	.p2align 3
.L125:
	movq	(%rbx), %rcx
	movq	%r13, %rdx
	movl	$1, %esi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	addq	$8, %rbx
	call	__fprintf_chk@PLT
	cmpq	%rbx, %r14
	jne	.L125
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	(%rsp), %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	movq	iterations(%rip), %r8
	movl	W(%rip), %ecx
	leaq	.LC23(%rip), %rsi
	call	__printf_chk@PLT
	jmp	.L109
.L188:
	movq	$0, (%rsp)
.L113:
	leaq	.LC13(%rip), %rax
	cmpl	$0, 32(%rsp)
	movq	%rax, 56(%rsp)
	je	.L240
	cmpl	$3, %r13d
	leaq	.LC11(%rip), %rdx
	leaq	.LC12(%rip), %rax
	cmovl	%rdx, %rax
	movq	%rax, 56(%rsp)
	jmp	.L240
.L244:
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC14(%rip), %rdx
	movl	$1, %r12d
	call	__fprintf_chk@PLT
	jmp	.L109
.L119:
	cmpb	$0, 88(%rsp)
	je	.L126
	cmpl	$1, 16(%rsp)
	jne	.L148
	movq	16(%rbp), %r15
	movq	%r14, %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L131
	jmp	.L148
.L115:
	movq	72(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	jg	.L116
	jmp	.L240
.L126:
	movq	16(%rbp), %r15
	xorl	%r12d, %r12d
	movl	$-1, lock_id(%rip)
	leaq	lock_names(%rip), %r14
.L130:
	movq	(%r14,%r12,8), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L129
	movl	%r12d, lock_id(%rip)
.L129:
	addq	$1, %r12
	cmpq	$5, %r12
	jne	.L130
	cmpl	$0, lock_id(%rip)
	js	.L148
.L131:
	cmpl	$0, 32(%rsp)
	je	.L127
	cmpq	$0, 48(%rsp)
	je	.L148
	testl	%r13d, %r13d
	jle	.L148
.L132:
	movl	40(%rsp), %eax
	movq	8(%rbp), %rdx
	movl	%r13d, %r9d
	movq	%r15, %rcx
	leaq	.LC24(%rip), %rsi
	movl	$1, %edi
	leaq	workers(%rip), %r12
	pushq	%rax
	.cfi_def_cfa_offset 3720
	xorl	%eax, %eax
	pushq	64(%rsp)
	.cfi_def_cfa_offset 3728
	movl	32(%rsp), %r8d
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	call	signal@PLT
	xorl	%esi, %esi
	movq	%r12, %rdi
	movl	$12288, %edx
	call	memset@PLT
	popq	%rsi
	.cfi_def_cfa_offset 3720
	popq	%rdi
	.cfi_def_cfa_offset 3712
	cmpb	$0, 88(%rsp)
	je	.L133
	xorl	%eax, %eax
	leaq	112(%rsp), %rdi
	movl	$36, %ecx
	xorl	%r13d, %r13d
	rep stosl
	leaq	256(%rsp), %r14
	movl	$36, %ecx
	leaq	112(%rsp), %rsi
	movq	%r14, %rdi
	leaq	S(%rip), %r15
	rep stosl
	xorl	%edi, %edi
	call	getrusage@PLT
	movl	%eax, %ebx
	call	now_seconds
	movl	$60, %edi
	movsd	%xmm0, 16(%rsp)
	call	alarm@PLT
	jmp	.L134
.L135:
	movl	W(%rip), %esi
	movq	%r13, %rdi
	addq	$1, %r13
	call	private_work
	movq	%r15, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L134:
	movq	iterations(%rip), %r12
	cmpq	%r13, %r12
	ja	.L135
	call	now_seconds
	subsd	16(%rsp), %xmm0
	xorl	%edi, %edi
	movsd	%xmm0, 72(%rsp)
	call	alarm@PLT
	movq	%r12, 8+workers(%rip)
	testl	%ebx, %ebx
	je	.L136
.L241:
	pxor	%xmm0, %xmm0
.L139:
	movq	8+workers(%rip), %rcx
	xorl	%r14d, %r14d
	fldz
	xorl	%r12d, %r12d
	movq	%rbp, 96(%rsp)
	leaq	workers(%rip), %rbx
	movq	%r14, %r13
	movl	$1, %edi
	movq	%r15, 104(%rsp)
	movq	%rcx, %rbp
	movq	%rcx, %r15
	movl	$1, 88(%rsp)
	movq	$0, 64(%rsp)
	fstpt	16(%rsp)
	movsd	%xmm0, 48(%rsp)
	jmp	.L155
.L159:
	movq	8(%rbx), %rcx
	addq	%rcx, %r12
	cmpq	%rcx, %rbp
	movq	%rcx, 32(%rsp)
	fildq	32(%rsp)
	cmova	%rcx, %rbp
	cmpq	%rcx, %r15
	cmovb	%rcx, %r15
	testq	%rcx, %rcx
	jns	.L156
	fadds	.LC25(%rip)
.L156:
	fmul	%st(0), %st
	fldt	16(%rsp)
	faddp	%st, %st(1)
	fstpt	16(%rsp)
	testl	%edx, %edx
	jne	.L157
	movslq	%eax, %r9
	movq	iterations(%rip), %rax
	xorl	%edx, %edx
	divq	%r9
	cmpq	%r13, %rdx
	seta	%dl
	movzbl	%dl, %edx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpq	%rdx, %rcx
	cmove	88(%rsp), %eax
	movl	%eax, 88(%rsp)
.L157:
	movl	40(%rbx), %r14d
	testl	%r14d, %r14d
	je	.L158
	movsd	48(%rsp), %xmm4
	movq	32(%rbx), %rdx
	movl	%edi, %r14d
	addsd	24(%rbx), %xmm4
	addq	%rdx, 64(%rsp)
	movsd	%xmm4, 48(%rsp)
.L158:
	movl	$1, %edi
	movl	%r8d, %edx
	xorl	%eax, %eax
	addq	$1, %r13
	leaq	.LC26(%rip), %rsi
	addq	$48, %rbx
	call	__printf_chk@PLT
	movl	%r14d, %edi
.L155:
	movl	N(%rip), %eax
	movl	fairness(%rip), %edx
	movl	%r13d, %r8d
	cmpl	%r13d, %eax
	jg	.L159
	leaq	400(%rsp), %r14
	movl	%edi, 92(%rsp)
	xorl	%eax, %eax
	movl	$66, %ecx
	movq	%r14, %rdi
	movq	%rbp, 32(%rsp)
	movq	96(%rsp), %rbp
	rep stosq
	movq	%r15, 80(%rsp)
	movq	104(%rsp), %r15
	testl	%edx, %edx
	jne	.L246
	movq	(%rsp), %rdi
	testq	%rdi, %rdi
	je	.L165
	leaq	.LC27(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.L165
	leaq	912(%rsp), %rax
	leaq	920(%rsp), %rcx
	movq	%rbx, %rdi
	movq	%rax, (%rsp)
	movq	%rax, %rdx
	leaq	.LC28(%rip), %rsi
	xorl	%eax, %eax
	call	__isoc99_fscanf@PLT
	cmpl	$2, %eax
	jne	.L242
	movq	%r12, 96(%rsp)
	movq	%rbp, %r13
	movq	%r14, %r12
	movq	(%rsp), %rbp
	jmp	.L170
.L168:
	addq	$8, %r12
	cmpq	%rbp, %r12
	je	.L247
.L170:
	xorl	%eax, %eax
	movq	%r12, %rdx
	leaq	.LC29(%rip), %rsi
	movq	%rbx, %rdi
	call	__isoc99_fscanf@PLT
	subl	$1, %eax
	je	.L168
	movq	96(%rsp), %r12
	movq	%r13, %rbp
.L242:
	movq	%rbx, %rdi
	call	fclose@PLT
.L165:
	xorl	%ebx, %ebx
	jmp	.L169
.L171:
	movl	W(%rip), %esi
	movq	%rbx, %rdi
	addq	$1, %rbx
	call	private_work
	movq	%r14, %rdi
	movq	%rax, %rsi
	call	shared_work.constprop.0
.L169:
	cmpq	%rbx, iterations(%rip)
	ja	.L171
.L163:
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	xorl	%r13d, %r13d
	xorl	%r11d, %r11d
	.p2align 4,,10
	.p2align 3
.L173:
	movq	(%r15,%rax), %rdx
	movq	(%r14,%rax), %rcx
	addq	%rdx, %r13
	addq	%rcx, %r11
	cmpq	%rdx, %rcx
	setne	%dl
	addq	$8, %rax
	movzbl	%dl, %edx
	addl	%edx, %ebx
	cmpq	$512, %rax
	jne	.L173
	movq	912(%rsp), %rax
	cmpq	%rax, 512+S(%rip)
	je	.L248
.L193:
	movl	$0, 88(%rsp)
.L174:
	pxor	%xmm0, %xmm0
	cmpl	$0, 92(%rsp)
	movq	$16718, 3504(%rsp)
	movq	$0, 3512(%rsp)
	movq	$16718, 3536(%rsp)
	movq	$0, 3544(%rsp)
	movq	$16718, 3568(%rsp)
	movq	$0, 3576(%rsp)
	movq	$16718, 3600(%rsp)
	movq	$0, 3608(%rsp)
	movaps	%xmm0, 3520(%rsp)
	movaps	%xmm0, 3552(%rsp)
	movaps	%xmm0, 3584(%rsp)
	movaps	%xmm0, 3616(%rsp)
	jne	.L235
	leaq	3504(%rsp), %r15
	leaq	3536(%rsp), %r14
.L176:
	cmpl	$0, fairness(%rip)
	je	.L243
	testq	%r12, %r12
	jne	.L237
.L243:
	leaq	3600(%rsp), %rax
	leaq	3568(%rsp), %r10
	movq	%rax, (%rsp)
.L177:
	cmpl	$0, 88(%rsp)
	movq	%r11, 48(%rsp)
	movq	%r10, %r9
	movl	%ebx, %r8d
	leaq	.LC10(%rip), %rdx
	movq	%r14, %rcx
	leaq	.LC9(%rip), %rax
	movl	$1, %edi
	cmove	%rdx, %rax
	leaq	.LC33(%rip), %rsi
	movq	%r15, %rdx
	pushq	%rax
	.cfi_def_cfa_offset 3720
	movl	$1, %eax
	pushq	8(%rsp)
	.cfi_def_cfa_offset 3728
	movsd	88(%rsp), %xmm0
	movq	%r10, 32(%rsp)
	call	__printf_chk@PLT
	movl	104(%rsp), %eax
	movq	16(%rbp), %rdx
	leaq	.LC34(%rip), %rsi
	movl	N(%rip), %ecx
	movl	$1, %edi
	movl	%eax, (%rsp)
	movl	$1, %eax
	pushq	96(%rsp)
	.cfi_def_cfa_offset 3736
	pushq	56(%rsp)
	.cfi_def_cfa_offset 3744
	movsd	104(%rsp), %xmm0
	movq	88(%rsp), %r8
	movl	72(%rsp), %r9d
	call	__printf_chk@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 3712
	xorl	%eax, %eax
	movq	%r12, %rdx
	pushq	(%rsp)
	.cfi_def_cfa_offset 3720
	movq	24(%rsp), %r10
	movl	$1, %edi
	leaq	.LC35(%rip), %rsi
	movq	512+S(%rip), %r8
	pushq	%r10
	.cfi_def_cfa_offset 3728
	pushq	%r14
	.cfi_def_cfa_offset 3736
	pushq	%r15
	.cfi_def_cfa_offset 3744
	pushq	520+S(%rip)
	.cfi_def_cfa_offset 3752
	pushq	960(%rsp)
	.cfi_def_cfa_offset 3760
	pushq	%rbx
	.cfi_def_cfa_offset 3768
	pushq	%r13
	.cfi_def_cfa_offset 3776
	movq	112(%rsp), %r9
	movq	976(%rsp), %rcx
	call	__printf_chk@PLT
	addq	$64, %rsp
	.cfi_def_cfa_offset 3712
	cmpl	$0, 12(%rsp)
	jne	.L249
.L186:
	leaq	mutex(%rip), %rdi
	xorl	%r12d, %r12d
	call	pthread_mutex_destroy@PLT
	jmp	.L109
.L127:
	testl	%r13d, %r13d
	je	.L132
	jmp	.L148
.L133:
	movl	N(%rip), %eax
	leaq	barrier(%rip), %r13
	xorl	%esi, %esi
	movq	%r13, %rdi
	leal	1(%rax), %edx
	call	pthread_barrier_init@PLT
	testl	%eax, %eax
	jne	.L148
	movl	$0, go(%rip)
	movq	%r12, %r15
	xorl	%r14d, %r14d
	movl	$0, stop(%rip)
	movq	%r12, 16(%rsp)
	leaq	worker(%rip), %r12
	jmp	.L141
.L142:
	movl	%r14d, (%r15)
	leaq	1456(%rsp,%r14,8), %rdi
	movq	%r15, %rcx
	xorl	%esi, %esi
	movq	%r12, %rdx
	addq	$1, %r14
	addq	$48, %r15
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L148
.L141:
	cmpl	%r14d, N(%rip)
	jg	.L142
	movq	%r13, %rdi
	call	pthread_barrier_wait@PLT
	movl	%eax, %ecx
	leal	1(%rax), %eax
	cmpl	$1, %eax
	ja	.L250
	leaq	112(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L148
	movl	$60, %edi
	movq	112(%rsp), %r15
	movq	120(%rsp), %r13
	call	alarm@PLT
	movl	$1, go(%rip)
	cmpl	$0, fairness(%rip)
	je	.L144
	movl	$1000000000, %ecx
	imulq	$1000000, %rbx, %rax
	movq	112(%rsp), %rsi
	movdqa	112(%rsp), %xmm7
	movaps	%xmm7, 256(%rsp)
	cqto
	idivq	%rcx
	addq	264(%rsp), %rdx
	movq	%rdx, 264(%rsp)
	addq	%rsi, %rax
	movq	%rax, 256(%rsp)
	cmpq	$999999999, %rdx
	jle	.L145
	addq	$1, %rax
	subq	$1000000000, %rdx
	movq	%rax, 256(%rsp)
	movq	%rdx, 264(%rsp)
.L145:
	leaq	256(%rsp), %r14
.L146:
	xorl	%ecx, %ecx
	movq	%r14, %rdx
	movl	$1, %esi
	movl	$1, %edi
	call	clock_nanosleep@PLT
	cmpl	$4, %eax
	je	.L146
	testl	%eax, %eax
	jne	.L148
	movl	$1, stop(%rip)
.L144:
	xorl	%ebx, %ebx
	jmp	.L149
.L150:
	movq	1456(%rsp,%rbx,8), %rdi
	xorl	%esi, %esi
	addq	$1, %rbx
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L148
.L149:
	movl	N(%rip), %r14d
	cmpl	%ebx, %r14d
	jg	.L150
	pxor	%xmm0, %xmm0
	pxor	%xmm2, %xmm2
	xorl	%edi, %edi
	cvtsi2sdq	%r15, %xmm0
	cvtsi2sdq	%r13, %xmm2
	divsd	.LC4(%rip), %xmm2
	addsd	%xmm0, %xmm2
	movsd	%xmm2, 32(%rsp)
	call	alarm@PLT
	pxor	%xmm0, %xmm0
	movq	16(%rsp), %rax
	movsd	32(%rsp), %xmm2
	movsd	%xmm0, 72(%rsp)
	jmp	.L151
.L154:
	movsd	16(%rax), %xmm1
	addl	$1, %r12d
	addq	$48, %rax
	subsd	%xmm2, %xmm1
	maxsd	72(%rsp), %xmm1
	movsd	%xmm1, 72(%rsp)
.L151:
	cmpl	%r12d, %r14d
	jg	.L154
	leaq	S(%rip), %r15
	jmp	.L139
.L248:
	movq	920(%rsp), %rax
	cmpq	%rax, 520+S(%rip)
	jne	.L193
	testl	%ebx, %ebx
	jne	.L193
	jmp	.L174
.L235:
	movsd	48(%rsp), %xmm0
	leaq	.LC30(%rip), %r8
	movl	$32, %ecx
	leaq	3504(%rsp), %r15
	movl	$1, %edx
	movl	$32, %esi
	movq	%r15, %rdi
	movq	%r11, (%rsp)
	movl	$1, %eax
	leaq	3536(%rsp), %r14
	call	__snprintf_chk@PLT
	movq	64(%rsp), %r9
	movq	%r14, %rdi
	xorl	%eax, %eax
	movl	$32, %ecx
	movl	$1, %edx
	movl	$32, %esi
	leaq	.LC31(%rip), %r8
	call	__snprintf_chk@PLT
	movq	(%rsp), %r11
	jmp	.L176
.L246:
	leaq	928(%rsp), %rdi
	movl	$66, %ecx
	movabsq	$1469598103934665603, %rsi
	rep stosq
	leaq	928(%rsp), %rdi
	call	shared_work.constprop.0
	xorl	%eax, %eax
.L161:
	movq	(%rdi,%rax), %rdx
	imulq	%r12, %rdx
	movq	%rdx, (%r14,%rax)
	addq	$8, %rax
	cmpq	$512, %rax
	jne	.L161
	movq	%r12, 912(%rsp)
	testq	%r12, %r12
	je	.L192
	movabsq	$1469598103934665603, %rax
	movq	%rax, 920(%rsp)
	jmp	.L163
.L136:
	xorl	%edi, %edi
	movq	%r14, %rsi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L241
	pxor	%xmm0, %xmm0
	movsd	.LC6(%rip), %xmm2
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
	jmp	.L241
.L249:
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	jmp	.L186
.L237:
	cmpq	$0, 32(%rsp)
	jne	.L178
	movl	$6712937, 3568(%rsp)
	leaq	3568(%rsp), %r10
.L179:
	movq	%r12, (%rsp)
	fildq	(%rsp)
	testq	%r12, %r12
	jns	.L184
	fadds	.LC25(%rip)
.L184:
	fmul	%st(0), %st
	movq	%r10, 64(%rsp)
	movl	$32, %ecx
	movl	$1, %edx
	fildl	N(%rip)
	leaq	3600(%rsp), %rdi
	movq	%r11, 48(%rsp)
	leaq	.LC32(%rip), %r8
	movq	%rdi, (%rsp)
	movl	$32, %esi
	fldt	16(%rsp)
	pushq	%rax
	.cfi_def_cfa_offset 3720
	pushq	%rax
	.cfi_def_cfa_offset 3728
	xorl	%eax, %eax
	fmulp	%st, %st(1)
	fdivrp	%st, %st(1)
	fstpt	(%rsp)
	call	__snprintf_chk@PLT
	popq	%rdx
	.cfi_def_cfa_offset 3720
	popq	%rcx
	.cfi_def_cfa_offset 3712
	movq	64(%rsp), %r10
	movq	48(%rsp), %r11
	jmp	.L177
.L192:
	movl	$0, 88(%rsp)
	jmp	.L163
.L178:
	movq	80(%rsp), %rax
	testq	%rax, %rax
	js	.L180
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L181:
	movq	32(%rsp), %rax
	testq	%rax, %rax
	js	.L182
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rax, %xmm1
.L183:
	divsd	%xmm1, %xmm0
	movl	$32, %ecx
	movl	$1, %edx
	movl	$32, %esi
	leaq	3568(%rsp), %r10
	movl	$1, %eax
	movq	%r11, 48(%rsp)
	leaq	.LC30(%rip), %r8
	movq	%r10, %rdi
	movq	%r10, (%rsp)
	call	__snprintf_chk@PLT
	movq	48(%rsp), %r11
	movq	(%rsp), %r10
	jmp	.L179
.L247:
	movq	%rbx, %rdi
	movq	96(%rsp), %r12
	movq	%r13, %rbp
	call	fclose@PLT
	jmp	.L163
.L182:
	movq	32(%rsp), %rcx
	pxor	%xmm1, %xmm1
	movq	%rcx, %rax
	andl	$1, %ecx
	shrq	%rax
	orq	%rcx, %rax
	cvtsi2sdq	%rax, %xmm1
	addsd	%xmm1, %xmm1
	jmp	.L183
.L180:
	movq	80(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movq	%rcx, %rax
	andl	$1, %ecx
	shrq	%rax
	orq	%rcx, %rax
	cvtsi2sdq	%rax, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L181
.L245:
	call	__stack_chk_fail@PLT
.L250:
	movq	stderr(%rip), %rdi
	leaq	.LC5(%rip), %rdx
	movl	$1, %esi
	xorl	%eax, %eax
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE85:
	.size	main, .-main
	.local	stop
	.comm	stop,4,4
	.local	go
	.comm	go,4,4
	.local	barrier
	.comm	barrier,32,32
	.local	workers
	.comm	workers,12288,32
	.local	iterations
	.comm	iterations,8,8
	.local	fairness
	.comm	fairness,4,4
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
.LC37:
	.string	"tas"
.LC38:
	.string	"ttas"
.LC39:
	.string	"backoff"
.LC40:
	.string	"ticket"
.LC41:
	.string	"mutex"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	lock_names, @object
	.size	lock_names, 40
lock_names:
	.quad	.LC37
	.quad	.LC38
	.quad	.LC39
	.quad	.LC40
	.quad	.LC41
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC2:
	.quad	5495882810672693584
	.quad	6076850431274341471
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC4:
	.long	0
	.long	1104006501
	.align 8
.LC6:
	.long	0
	.long	1093567616
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC25:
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
