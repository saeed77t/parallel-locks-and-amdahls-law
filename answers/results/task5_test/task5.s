	.file	"task5.c"
	.text
	.p2align 4
	.type	timeout_handler, @function
timeout_handler:
.LFB5551:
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
.LFE5551:
	.size	timeout_handler, .-timeout_handler
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	";"
.LC2:
	.string	""
.LC3:
	.string	"%s%d->%d"
	.text
	.p2align 4
	.type	format_cpu_ids, @function
format_cpu_ids:
.LFB5554:
	.cfi_startproc
	movb	$0, (%rsi)
	testl	%edi, %edi
	jle	.L13
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	leaq	.LC2(%rip), %r9
	xorl	%r15d, %r15d
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	leaq	60+workers(%rip), %r14
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	movq	%rdx, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	movq	%rsi, %rbx
	leal	-1(%rdi), %esi
	leaq	0(,%rsi,8), %rcx
	subq	%rsi, %rcx
	subq	$8, %rsp
	.cfi_def_cfa_offset 64
	leaq	(%r14,%rcx,8), %r12
	movl	8+workers(%rip), %edx
	movl	4+workers(%rip), %eax
	jmp	.L9
	.p2align 4,,10
	.p2align 3
.L14:
	cltq
	cmpq	%rax, %r13
	jbe	.L5
	addq	%rax, %r15
	cmpq	%r12, %r14
	je	.L5
	movl	4(%r14), %edx
	movl	(%r14), %eax
	addq	$56, %r14
	leaq	.LC1(%rip), %r9
.L9:
	pushq	%rdx
	.cfi_def_cfa_offset 72
	movq	%rbp, %r13
	movq	$-1, %rcx
	movl	$1, %edx
	pushq	%rax
	.cfi_def_cfa_offset 80
	subq	%r15, %r13
	leaq	(%rbx,%r15), %rdi
	leaq	.LC3(%rip), %r8
	movq	%r13, %rsi
	xorl	%eax, %eax
	call	__snprintf_chk@PLT
	popq	%rdx
	.cfi_def_cfa_offset 72
	popq	%rcx
	.cfi_def_cfa_offset 64
	testl	%eax, %eax
	jns	.L14
.L5:
	addq	$8, %rsp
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
.L13:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	ret
	.cfi_endproc
.LFE5554:
	.size	format_cpu_ids, .-format_cpu_ids
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"pthread_barrier_wait failed: %d\n"
	.text
	.p2align 4
	.type	wait_barrier, @function
wait_barrier:
.LFB5550:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	leal	1(%rax), %edx
	cmpl	$1, %edx
	ja	.L18
	addq	$8, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L18:
	.cfi_restore_state
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC4(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5550:
	.size	wait_barrier, .-wait_barrier
	.section	.rodata.str1.1
.LC6:
	.string	"padded"
.LC7:
	.string	"packed"
.LC8:
	.string	"posix_memalign"
.LC9:
	.string	"clock_gettime"
.LC11:
	.string	"%.6f"
.LC12:
	.string	"%ld"
	.section	.rodata.str1.8
	.align 8
.LC13:
	.string	"Task5b | Variant=%s | N=%d | Line=%ld B | Iters=%lu | Run=%d | Time=%.6f s | ns/inc=%.3f | CPUs=%s | Status=%s\n"
	.section	.rodata.str1.1
.LC14:
	.string	"FAIL"
	.section	.rodata.str1.8
	.align 8
.LC15:
	.string	"CSV5B,%s,%d,%ld,%lu,%d,%.6f,%.3f,%s,%s,%s,%d\n"
	.section	.rodata.str1.1
.LC16:
	.string	"PASS"
	.text
	.p2align 4
	.type	run_false_sharing.part.0, @function
run_false_sharing.part.0:
.LFB5559:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	movl	$64, %r13d
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$2744, %rsp
	.cfi_def_cfa_offset 2800
	movl	%edi, 16(%rsp)
	movl	$190, %edi
	movl	%esi, 56(%rsp)
	movq	%rdx, (%rsp)
	movl	%ecx, 24(%rsp)
	movq	%fs:40, %rax
	movq	%rax, 2728(%rsp)
	xorl	%eax, %eax
	call	sysconf@PLT
	cmpq	$7, %rax
	jle	.L20
	movq	%rax, %r13
	testb	$7, %al
	movl	$64, %eax
	cmovne	%rax, %r13
.L20:
	movl	16(%rsp), %r9d
	movq	%r13, %rax
	movl	$1, %edx
	movq	%r13, %rsi
	sarq	$3, %rax
	movq	(%rsp), %rcx
	leaq	72(%rsp), %rdi
	movq	$0, 72(%rsp)
	testl	%r9d, %r9d
	cmove	%rdx, %rax
	movslq	56(%rsp), %rdx
	movq	%rcx, fs_iters(%rip)
	imulq	%rax, %rdx
	movq	%rax, fs_stride(%rip)
	salq	$3, %rdx
	cmpq	%r13, %rdx
	cmovb	%r13, %rdx
	movq	%rdx, %r12
	call	posix_memalign@PLT
	testl	%eax, %eax
	jne	.L74
	movq	72(%rsp), %rdi
	movq	%r12, %rdx
	xorl	%esi, %esi
	leaq	workers(%rip), %r14
	call	memset@PLT
	movq	72(%rsp), %rax
	xorl	%esi, %esi
	movq	%r14, %rdi
	movl	$14336, %edx
	movq	%rax, fs_counters(%rip)
	movl	$0, go(%rip)
	call	memset@PLT
	movl	56(%rsp), %ebx
	xorl	%esi, %esi
	leaq	barrier(%rip), %rdi
	leal	1(%rbx), %edx
	call	pthread_barrier_init@PLT
	movl	%eax, 8(%rsp)
	testl	%eax, %eax
	jne	.L73
	testl	%ebx, %ebx
	jle	.L75
	leaq	96(%rsp), %rbp
	xorl	%ebx, %ebx
	leaq	worker_false_sharing(%rip), %r12
	movq	%rbp, 32(%rsp)
	movq	%rbp, %r15
	movl	%ebx, %ebp
	movl	56(%rsp), %ebx
	jmp	.L28
	.p2align 4,,10
	.p2align 3
.L27:
	leal	1(%rbp), %eax
	addq	$56, %r14
	addq	$8, %r15
	cmpl	%eax, %ebx
	je	.L76
	movl	%eax, %ebp
.L28:
	movl	%ebp, (%r14)
	xorl	%esi, %esi
	movq	%r14, %rcx
	movq	%r12, %rdx
	movq	%r15, %rdi
	call	pthread_create@PLT
	testl	%eax, %eax
	je	.L27
.L73:
	movq	72(%rsp), %rdi
	call	free@PLT
	movl	$1, 8(%rsp)
.L19:
	movq	2728(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L77
	movl	8(%rsp), %eax
	addq	$2744, %rsp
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
.L74:
	.cfi_restore_state
	leaq	.LC8(%rip), %rdi
	call	perror@PLT
	movl	$1, 8(%rsp)
	jmp	.L19
.L76:
	movl	%ebp, %ebx
	movq	32(%rsp), %rbp
	call	wait_barrier
	leaq	80(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L50
	movl	$60, %edi
	movq	80(%rsp), %r15
	movq	88(%rsp), %r14
	leaq	8(%rbp,%rbx,8), %r12
	call	alarm@PLT
	movl	$1, go(%rip)
	jmp	.L36
	.p2align 4,,10
	.p2align 3
.L35:
	addq	$8, %rbp
	cmpq	%r12, %rbp
	je	.L78
.L36:
	movq	0(%rbp), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	testl	%eax, %eax
	je	.L35
	jmp	.L73
.L78:
	pxor	%xmm0, %xmm0
	imulq	$56, %rbx, %rbx
	pxor	%xmm1, %xmm1
	xorl	%edi, %edi
	cvtsi2sdq	%r15, %xmm0
	xorl	%r15d, %r15d
	cvtsi2sdq	%r14, %xmm1
	divsd	.LC10(%rip), %xmm1
	addsd	%xmm0, %xmm1
	movsd	%xmm1, 32(%rsp)
	call	alarm@PLT
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	pxor	%xmm3, %xmm3
	movq	(%rsp), %r9
	xorl	%edi, %edi
	movsd	32(%rsp), %xmm1
	movl	$1, %r10d
	movapd	%xmm3, %xmm2
	movq	fs_stride(%rip), %rcx
	leaq	24+workers(%rip), %rax
	movq	fs_counters(%rip), %rdx
	leaq	0(,%rcx,8), %rsi
	leaq	56(%rax), %rcx
	addq	%rbx, %rcx
	movl	$1, %ebx
	jmp	.L42
.L80:
	addsd	8(%rax), %xmm3
	addq	16(%rax), %r15
.L40:
	movq	(%rdx), %r8
	cmpq	%r8, %r9
	cmovne	%edi, %r10d
	addq	$56, %rax
	addq	%rsi, %rdx
	cmpq	%rcx, %rax
	je	.L79
.L42:
	movsd	(%rax), %xmm0
	movl	24(%rax), %r8d
	subsd	%xmm1, %xmm0
	maxsd	%xmm2, %xmm0
	movapd	%xmm0, %xmm2
	testl	%r8d, %r8d
	jne	.L80
	xorl	%ebx, %ebx
	jmp	.L40
.L79:
	movsd	.LC10(%rip), %xmm1
	movq	(%rsp), %rax
	mulsd	%xmm2, %xmm1
	testq	%rax, %rax
	js	.L43
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L44:
	divsd	%xmm0, %xmm1
	movl	56(%rsp), %edi
	leaq	2208(%rsp), %r14
	cmpl	$0, 16(%rsp)
	leaq	.LC6(%rip), %rax
	movl	$512, %edx
	movq	%r14, %rsi
	movl	%r10d, 60(%rsp)
	leaq	.LC7(%rip), %r12
	movsd	%xmm3, 48(%rsp)
	cmovne	%rax, %r12
	movsd	%xmm2, 40(%rsp)
	movsd	%xmm1, 32(%rsp)
	call	format_cpu_ids
	pxor	%xmm0, %xmm0
	testl	%ebx, %ebx
	movl	60(%rsp), %r10d
	movq	$16718, 2144(%rsp)
	movsd	32(%rsp), %xmm1
	movsd	40(%rsp), %xmm2
	movsd	48(%rsp), %xmm3
	movq	$0, 2152(%rsp)
	movq	$16718, 2176(%rsp)
	movq	$0, 2184(%rsp)
	movaps	%xmm0, 2160(%rsp)
	movaps	%xmm0, 2192(%rsp)
	jne	.L49
	leaq	2144(%rsp), %rbp
	leaq	2176(%rsp), %rbx
.L46:
	testl	%r10d, %r10d
	jne	.L47
	leaq	.LC14(%rip), %rax
	pushq	%rdx
	.cfi_def_cfa_offset 2808
	movapd	%xmm2, %xmm0
	movq	%r13, %r8
	pushq	%rax
	.cfi_def_cfa_offset 2816
	movq	%r12, %rdx
	leaq	.LC13(%rip), %rsi
	movl	$1, %edi
	pushq	%r14
	.cfi_def_cfa_offset 2824
	movl	48(%rsp), %r15d
	movl	$2, %eax
	pushq	%r15
	.cfi_def_cfa_offset 2832
	movq	32(%rsp), %r9
	movl	88(%rsp), %ecx
	movsd	%xmm1, 48(%rsp)
	movsd	%xmm2, 40(%rsp)
	call	__printf_chk@PLT
	addq	$24, %rsp
	.cfi_def_cfa_offset 2808
	movq	%r13, %r8
	movq	%r12, %rdx
	pushq	$0
	.cfi_def_cfa_offset 2816
	movl	$1, %edi
	movl	$2, %eax
	leaq	.LC15(%rip), %rsi
	pushq	%r14
	.cfi_def_cfa_offset 2824
	pushq	%rbx
	.cfi_def_cfa_offset 2832
	pushq	%rbp
	.cfi_def_cfa_offset 2840
	pushq	%r15
	.cfi_def_cfa_offset 2848
	movsd	56(%rsp), %xmm2
	movsd	64(%rsp), %xmm1
	movq	48(%rsp), %r9
	movl	104(%rsp), %ecx
	movapd	%xmm2, %xmm0
	call	__printf_chk@PLT
	movq	120(%rsp), %rdi
	addq	$48, %rsp
	.cfi_def_cfa_offset 2800
	call	free@PLT
	movl	$2, 8(%rsp)
	movq	$0, fs_counters(%rip)
	jmp	.L19
.L47:
	pushq	%rax
	.cfi_def_cfa_offset 2808
	leaq	.LC16(%rip), %rax
	movapd	%xmm2, %xmm0
	movq	%r13, %r8
	pushq	%rax
	.cfi_def_cfa_offset 2816
	movq	%r12, %rdx
	leaq	.LC13(%rip), %rsi
	movl	$1, %edi
	pushq	%r14
	.cfi_def_cfa_offset 2824
	movl	48(%rsp), %r15d
	movl	$2, %eax
	pushq	%r15
	.cfi_def_cfa_offset 2832
	movq	32(%rsp), %r9
	movl	88(%rsp), %ecx
	movsd	%xmm1, 56(%rsp)
	movsd	%xmm2, 48(%rsp)
	call	__printf_chk@PLT
	addq	$24, %rsp
	.cfi_def_cfa_offset 2808
	movq	%r13, %r8
	movq	%r12, %rdx
	pushq	$1
	.cfi_def_cfa_offset 2816
	movl	$1, %edi
	movl	$2, %eax
	leaq	.LC15(%rip), %rsi
	pushq	%r14
	.cfi_def_cfa_offset 2824
	pushq	%rbx
	.cfi_def_cfa_offset 2832
	pushq	%rbp
	.cfi_def_cfa_offset 2840
	pushq	%r15
	.cfi_def_cfa_offset 2848
	movsd	64(%rsp), %xmm2
	movsd	72(%rsp), %xmm1
	movq	48(%rsp), %r9
	movl	104(%rsp), %ecx
	movapd	%xmm2, %xmm0
	call	__printf_chk@PLT
	movq	120(%rsp), %rdi
	addq	$48, %rsp
	.cfi_def_cfa_offset 2800
	call	free@PLT
	movq	$0, fs_counters(%rip)
	jmp	.L19
.L43:
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movq	%rcx, %rax
	andl	$1, %ecx
	shrq	%rax
	orq	%rcx, %rax
	cvtsi2sdq	%rax, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L44
.L75:
	call	wait_barrier
	leaq	80(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L50
	movl	$60, %edi
	call	alarm@PLT
	xorl	%edi, %edi
	movl	$1, go(%rip)
	call	alarm@PLT
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	movq	(%rsp), %rax
	testq	%rax, %rax
	js	.L31
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L32:
	pxor	%xmm1, %xmm1
	cmpl	$0, 16(%rsp)
	divsd	%xmm0, %xmm1
	je	.L68
	movl	56(%rsp), %edi
	movl	$512, %edx
	movsd	%xmm1, 32(%rsp)
	leaq	2208(%rsp), %r14
	movq	%r14, %rsi
	xorl	%r15d, %r15d
	leaq	.LC6(%rip), %r12
	call	format_cpu_ids
	pxor	%xmm0, %xmm0
	pxor	%xmm2, %xmm2
	movq	$16718, 2144(%rsp)
	movl	16(%rsp), %r10d
	movsd	32(%rsp), %xmm1
	movapd	%xmm2, %xmm3
	movq	$0, 2152(%rsp)
	movq	$16718, 2176(%rsp)
	movq	$0, 2184(%rsp)
	movaps	%xmm0, 2160(%rsp)
	movaps	%xmm0, 2192(%rsp)
.L49:
	movapd	%xmm3, %xmm0
	movl	$32, %ecx
	movl	$1, %edx
	movl	$32, %esi
	leaq	2144(%rsp), %rbp
	leaq	.LC11(%rip), %r8
	movl	$1, %eax
	movl	%r10d, 40(%rsp)
	movq	%rbp, %rdi
	leaq	2176(%rsp), %rbx
	movsd	%xmm2, 32(%rsp)
	movsd	%xmm1, 16(%rsp)
	call	__snprintf_chk@PLT
	movq	%r15, %r9
	movl	$32, %ecx
	movq	%rbx, %rdi
	leaq	.LC12(%rip), %r8
	movl	$1, %edx
	movl	$32, %esi
	xorl	%eax, %eax
	call	__snprintf_chk@PLT
	movl	40(%rsp), %r10d
	movsd	32(%rsp), %xmm2
	movsd	16(%rsp), %xmm1
	jmp	.L46
.L68:
	movl	56(%rsp), %edi
	movl	$512, %edx
	movsd	%xmm1, 16(%rsp)
	leaq	2208(%rsp), %r14
	movq	%r14, %rsi
	xorl	%r15d, %r15d
	leaq	.LC7(%rip), %r12
	call	format_cpu_ids
	pxor	%xmm0, %xmm0
	pxor	%xmm2, %xmm2
	movq	$16718, 2144(%rsp)
	movsd	16(%rsp), %xmm1
	movapd	%xmm2, %xmm3
	movq	$0, 2152(%rsp)
	movl	$1, %r10d
	movq	$16718, 2176(%rsp)
	movq	$0, 2184(%rsp)
	movaps	%xmm0, 2160(%rsp)
	movaps	%xmm0, 2192(%rsp)
	jmp	.L49
.L31:
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movq	%rcx, %rax
	andl	$1, %ecx
	shrq	%rax
	orq	%rcx, %rax
	cvtsi2sdq	%rax, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L32
.L77:
	call	__stack_chk_fail@PLT
.L50:
	leaq	.LC9(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5559:
	.size	run_false_sharing.part.0, .-run_false_sharing.part.0
	.section	.rodata.str1.8
	.align 8
.LC17:
	.string	"Invalid parameters for Task 5b.\n"
	.text
	.p2align 4
	.type	run_false_sharing, @function
run_false_sharing:
.LFB5556:
	.cfi_startproc
	leal	-1(%rsi), %eax
	cmpl	$255, %eax
	ja	.L85
	testq	%rdx, %rdx
	je	.L85
	jmp	run_false_sharing.part.0
.L85:
	pushq	%rax
	.cfi_def_cfa_offset 16
	movq	stderr(%rip), %rdi
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC17(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %eax
	popq	%rdx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE5556:
	.size	run_false_sharing, .-run_false_sharing
	.p2align 4
	.type	worker_false_sharing, @function
worker_false_sharing:
.LFB5553:
	.cfi_startproc
	endbr64
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	movl	$18, %ecx
	pushq	%r13
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	pushq	%r12
	.cfi_def_cfa_offset 32
	.cfi_offset 12, -32
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	%rdi, %rbx
	subq	$320, %rsp
	.cfi_def_cfa_offset 368
	movq	fs_counters(%rip), %rdx
	movq	%fs:40, %rax
	movq	%rax, 312(%rsp)
	xorl	%eax, %eax
	leaq	16(%rsp), %r12
	leaq	160(%rsp), %rbp
	movq	%r12, %rdi
	rep stosq
	movl	$18, %ecx
	movq	%rbp, %rdi
	rep stosq
	movslq	(%rbx), %rax
	imulq	fs_stride(%rip), %rax
	leaq	barrier(%rip), %rdi
	leaq	(%rdx,%rax,8), %r13
	call	pthread_barrier_wait@PLT
	leal	1(%rax), %edx
	cmpl	$1, %edx
	jbe	.L90
	jmp	.L104
	.p2align 4,,10
	.p2align 3
.L91:
	rep nop
.L90:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L91
	call	sched_getcpu@PLT
	movq	%r12, %rsi
	movl	$1, %edi
	movl	%eax, 4(%rbx)
	call	getrusage@PLT
	movq	fs_iters(%rip), %r14
	movl	%eax, %r12d
	testq	%r14, %r14
	je	.L92
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L93:
	movq	0(%r13), %rax
	addq	$1, %rdx
	addq	$1, %rax
	movq	%rax, 0(%r13)
	cmpq	%r14, %rdx
	jne	.L93
.L92:
	movq	%rsp, %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L105
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	cvtsi2sdq	(%rsp), %xmm1
	cvtsi2sdq	8(%rsp), %xmm0
	divsd	.LC10(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 24(%rbx)
	call	sched_getcpu@PLT
	movl	%eax, 8(%rbx)
	testl	%r12d, %r12d
	je	.L106
.L96:
	movl	%r13d, 48(%rbx)
	movq	%r14, 16(%rbx)
	movq	312(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L107
	addq	$320, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 48
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%rbp
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r13
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L106:
	.cfi_restore_state
	movq	%rbp, %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L96
	pxor	%xmm0, %xmm0
	movsd	.LC18(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	168(%rsp), %xmm0
	movq	288(%rsp), %rax
	subq	144(%rsp), %rax
	movl	$1, %r13d
	cvtsi2sdq	16(%rsp), %xmm3
	addq	296(%rsp), %rax
	subq	152(%rsp), %rax
	cvtsi2sdq	160(%rsp), %xmm1
	movq	%rax, 40(%rbx)
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	176(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	184(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	24(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	32(%rsp), %xmm3
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	40(%rsp), %xmm3
	divsd	%xmm2, %xmm3
	addsd	%xmm3, %xmm1
	subsd	%xmm1, %xmm0
	movsd	%xmm0, 32(%rbx)
	jmp	.L96
.L107:
	call	__stack_chk_fail@PLT
.L105:
	leaq	.LC9(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L104:
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC4(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5553:
	.size	worker_false_sharing, .-worker_false_sharing
	.section	.text.unlikely,"ax",@progbits
.LCOLDB19:
	.text
.LHOTB19:
	.p2align 4
	.type	worker_handoff, @function
worker_handoff:
.LFB5552:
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
	movq	%rdi, %rbx
	subq	$344, %rsp
	.cfi_def_cfa_offset 400
	movq	%fs:40, %rax
	movq	%rax, 328(%rsp)
	xorl	%eax, %eax
	leaq	32(%rsp), %rbp
	leaq	176(%rsp), %r12
	movq	%rbp, %rdi
	rep stosq
	movl	$18, %ecx
	movq	%r12, %rdi
	rep stosq
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_wait@PLT
	leal	1(%rax), %edx
	cmpl	$1, %edx
	jbe	.L109
	jmp	.L150
	.p2align 4,,10
	.p2align 3
.L110:
	rep nop
.L109:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L110
	call	sched_getcpu@PLT
	movq	%rbp, %rsi
	xorl	%r14d, %r14d
	movl	$1, %edi
	movl	%eax, 4(%rbx)
	leaq	.L114(%rip), %rbp
	movl	$1, %r13d
	leaq	.L131(%rip), %r15
	call	getrusage@PLT
	movl	%eax, 12(%rsp)
	movl	stop(%rip), %eax
	testl	%eax, %eax
	jne	.L151
	.p2align 4,,10
	.p2align 3
.L136:
	cmpl	$4, lock_id(%rip)
	ja	.L112
	movl	lock_id(%rip), %eax
	movslq	0(%rbp,%rax,4), %rax
	addq	%rbp, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L114:
	.long	.L143-.L114
	.long	.L117-.L114
	.long	.L141-.L114
	.long	.L115-.L114
	.long	.L113-.L114
	.text
	.p2align 4,,10
	.p2align 3
.L121:
	rep nop
.L117:
	movl	ttas_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L121
	movl	%r13d, %eax
	xchgl	ttas_flag(%rip), %eax
	testl	%eax, %eax
	jne	.L117
	jmp	.L149
	.p2align 4,,10
	.p2align 3
.L143:
	movl	$1, %edx
	jmp	.L118
	.p2align 4,,10
	.p2align 3
.L119:
	rep nop
.L118:
	movl	%edx, %eax
	xchgb	tas_flag(%rip), %al
	testb	%al, %al
	jne	.L119
	jmp	.L149
	.p2align 4,,10
	.p2align 3
.L141:
	movl	$16, %edx
.L116:
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L123
.L152:
	movl	%r13d, %eax
	xchgl	backoff_flag(%rip), %eax
	testl	%eax, %eax
	je	.L149
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L124:
	rep nop
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L124
	leal	(%rdx,%rdx), %eax
	cmpl	$1024, %edx
	cmovl	%eax, %edx
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	jne	.L152
.L123:
	rep nop
	jmp	.L116
	.p2align 4,,10
	.p2align 3
.L115:
	movl	$1, %edx
	lock xaddq	%rdx, ticket_lock(%rip)
	jmp	.L126
	.p2align 4,,10
	.p2align 3
.L127:
	rep nop
.L126:
	movq	8+ticket_lock(%rip), %rax
	cmpq	%rax, %rdx
	jne	.L127
	jmp	.L149
	.p2align 4,,10
	.p2align 3
.L113:
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_lock@PLT
	testl	%eax, %eax
	jne	.L128
.L149:
	movl	lock_id(%rip), %eax
	addq	$1, handoff_counter(%rip)
	cmpl	$4, %eax
	ja	.L129
	movslq	(%r15,%rax,4), %rax
	addq	%r15, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L131:
	.long	.L135-.L131
	.long	.L134-.L131
	.long	.L133-.L131
	.long	.L132-.L131
	.long	.L130-.L131
	.text
	.p2align 4,,10
	.p2align 3
.L132:
	lock addq	$1, 8+ticket_lock(%rip)
.L129:
	movl	stop(%rip), %eax
	addq	$1, %r14
	testl	%eax, %eax
	je	.L136
.L151:
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L153
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	cvtsi2sdq	16(%rsp), %xmm1
	cvtsi2sdq	24(%rsp), %xmm0
	divsd	.LC10(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 24(%rbx)
	call	sched_getcpu@PLT
	movl	%eax, 8(%rbx)
	movl	12(%rsp), %eax
	testl	%eax, %eax
	je	.L154
.L139:
	movl	%r13d, 48(%rbx)
	movq	%r14, 16(%rbx)
	movq	328(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L155
	addq	$344, %rsp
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
.L133:
	.cfi_restore_state
	movl	$0, backoff_flag(%rip)
	jmp	.L129
	.p2align 4,,10
	.p2align 3
.L134:
	movl	$0, ttas_flag(%rip)
	jmp	.L129
	.p2align 4,,10
	.p2align 3
.L135:
	movb	$0, tas_flag(%rip)
	jmp	.L129
	.p2align 4,,10
	.p2align 3
.L130:
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_unlock@PLT
	testl	%eax, %eax
	je	.L129
	jmp	.L128
	.p2align 4,,10
	.p2align 3
.L154:
	movq	%r12, %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L139
	pxor	%xmm0, %xmm0
	movsd	.LC18(%rip), %xmm2
	pxor	%xmm1, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	184(%rsp), %xmm0
	movq	304(%rsp), %rax
	subq	160(%rsp), %rax
	movl	$1, %r13d
	cvtsi2sdq	32(%rsp), %xmm3
	addq	312(%rsp), %rax
	subq	168(%rsp), %rax
	cvtsi2sdq	176(%rsp), %xmm1
	movq	%rax, 40(%rbx)
	divsd	%xmm2, %xmm0
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	192(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	200(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdq	40(%rsp), %xmm1
	divsd	%xmm2, %xmm1
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	48(%rsp), %xmm3
	addsd	%xmm3, %xmm1
	pxor	%xmm3, %xmm3
	cvtsi2sdq	56(%rsp), %xmm3
	divsd	%xmm2, %xmm3
	addsd	%xmm3, %xmm1
	subsd	%xmm1, %xmm0
	movsd	%xmm0, 32(%rbx)
	jmp	.L139
.L155:
	call	__stack_chk_fail@PLT
.L153:
	leaq	.LC9(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L112:
	addq	$1, handoff_counter(%rip)
	jmp	.L129
.L150:
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC4(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	worker_handoff.cold, @function
worker_handoff.cold:
.LFSB5552:
.L128:
	.cfi_def_cfa_offset 400
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	abort@PLT
	.cfi_endproc
.LFE5552:
	.text
	.size	worker_handoff, .-worker_handoff
	.section	.text.unlikely
	.size	worker_handoff.cold, .-worker_handoff.cold
.LCOLDE19:
	.text
.LHOTE19:
	.section	.rodata.str1.8
	.align 8
.LC20:
	.string	"Usage:\n  %s handoff <lock> <duration_s> <run>\n  %s packed  <N> <iters_per_thread> <run>\n  %s padded  <N> <iters_per_thread> <run>\n"
	.section	.rodata.str1.1
.LC21:
	.string	"handoff"
.LC23:
	.string	"Invalid duration: %f\n"
.LC24:
	.string	"Unknown mode: %s\n"
	.section	.rodata.str1.8
	.align 8
.LC25:
	.string	"Task5a | Lock=%s | Run=%d | Time=%.6f s | Ops=%lu (T0=%lu, T1=%lu) | ns/handoff=%.3f | CPUs=%s | Status=%s\n"
	.align 8
.LC26:
	.string	"CSV5A,%s,%d,%d,%.6f,%lu,%lu,%lu,%.3f,%s,%s,%s,%d\n"
	.section	.rodata.str1.1
.LC27:
	.string	"Unknown lock: %s\n"
	.section	.text.startup,"ax",@progbits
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
	subq	$312, %rsp
	.cfi_def_cfa_offset 368
	movq	%fs:40, %rax
	movq	%rax, 296(%rsp)
	xorl	%eax, %eax
	cmpl	$4, %edi
	jle	.L206
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	call	signal@PLT
	movq	8(%rbp), %r12
	leaq	.LC21(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L207
	leaq	.LC7(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L208
	leaq	.LC6(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L209
	movq	%r12, %rcx
	leaq	.LC24(%rip), %rdx
.L205:
	movq	stderr(%rip), %rdi
	movl	$1, %esi
	xorl	%eax, %eax
	call	__fprintf_chk@PLT
.L204:
	movl	$1, %r12d
.L183:
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_destroy@PLT
	jmp	.L156
.L207:
	movq	32(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	leaq	lock_names(%rip), %r12
	call	strtol@PLT
	movq	24(%rbp), %rdi
	xorl	%esi, %esi
	movq	%rax, %rbx
	call	strtod@PLT
	movq	16(%rbp), %r13
	xorl	%ebp, %ebp
	movl	$-1, lock_id(%rip)
	movsd	%xmm0, (%rsp)
.L163:
	movq	(%r12,%rbp,8), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L210
	addq	$1, %rbp
	cmpq	$5, %rbp
	jne	.L163
	movq	%r13, %rcx
	leaq	.LC27(%rip), %rdx
	jmp	.L205
.L206:
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC20(%rip), %rdx
	movl	$1, %esi
	movl	$1, %r12d
	movq	%rcx, %r9
	movq	%rcx, %r8
	call	__fprintf_chk@PLT
.L156:
	movq	296(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L211
	addq	$312, %rsp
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
.L209:
	.cfi_restore_state
	movq	32(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	24(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, %rbx
	call	strtoull@PLT
	movq	16(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, %r12
	call	strtol@PLT
	movq	%r12, %rdx
	movl	%ebx, %ecx
	movl	$1, %edi
	movl	%eax, %esi
	call	run_false_sharing
	movl	%eax, %r12d
	jmp	.L183
.L210:
	pxor	%xmm4, %xmm4
	comisd	(%rsp), %xmm4
	movl	%ebp, lock_id(%rip)
	jnb	.L161
	movsd	(%rsp), %xmm6
	comisd	.LC22(%rip), %xmm6
	ja	.L161
	leaq	workers(%rip), %r12
	xorl	%esi, %esi
	movq	$0, handoff_counter(%rip)
	movl	$14336, %edx
	movl	$0, go(%rip)
	movq	%r12, %rdi
	leaq	barrier(%rip), %rbp
	movl	$0, stop(%rip)
	call	memset@PLT
	xorl	%esi, %esi
	movl	$3, %edx
	movq	%rbp, %rdi
	call	pthread_barrier_init@PLT
	testl	%eax, %eax
	jne	.L204
	movq	%r12, %rcx
	xorl	%esi, %esi
	leaq	worker_handoff(%rip), %r12
	movl	$0, workers(%rip)
	leaq	80(%rsp), %rdi
	movq	%r12, %rdx
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L204
	xorl	%esi, %esi
	leaq	88(%rsp), %rdi
	leaq	56+workers(%rip), %rcx
	movq	%r12, %rdx
	movl	$1, 56+workers(%rip)
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L204
	call	wait_barrier
	leaq	48(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L204
	movl	$60, %edi
	movq	48(%rsp), %r14
	movq	56(%rsp), %r15
	call	alarm@PLT
	movl	$1000000000, %ecx
	movl	$1, go(%rip)
	movsd	.LC10(%rip), %xmm0
	mulsd	(%rsp), %xmm0
	movq	48(%rsp), %rsi
	movdqa	48(%rsp), %xmm7
	movaps	%xmm7, 64(%rsp)
	cvttsd2siq	%xmm0, %rax
	cqto
	idivq	%rcx
	addq	72(%rsp), %rdx
	movq	%rdx, 72(%rsp)
	addq	%rsi, %rax
	movq	%rax, 64(%rsp)
	cmpq	$999999999, %rdx
	jle	.L169
	addq	$1, %rax
	subq	$1000000000, %rdx
	movq	%rax, 64(%rsp)
	movq	%rdx, 72(%rsp)
.L169:
	leaq	64(%rsp), %r12
.L170:
	xorl	%ecx, %ecx
	movq	%r12, %rdx
	movl	$1, %esi
	movl	$1, %edi
	call	clock_nanosleep@PLT
	cmpl	$4, %eax
	je	.L170
	testl	%eax, %eax
	jne	.L204
	xorl	%esi, %esi
	movl	$1, stop(%rip)
	movq	80(%rsp), %rdi
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L204
	movq	88(%rsp), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L204
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%edi, %edi
	cvtsi2sdq	%r14, %xmm1
	cvtsi2sdq	%r15, %xmm0
	divsd	.LC10(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, (%rsp)
	call	alarm@PLT
	movq	%rbp, %rdi
	call	pthread_barrier_destroy@PLT
	movsd	(%rsp), %xmm0
	movl	48+workers(%rip), %edx
	pxor	%xmm7, %xmm7
	movsd	24+workers(%rip), %xmm2
	subsd	%xmm0, %xmm2
	maxsd	%xmm7, %xmm2
	testl	%edx, %edx
	je	.L189
	movsd	32+workers(%rip), %xmm3
	movq	40+workers(%rip), %r9
	movl	$1, %edx
	addsd	%xmm7, %xmm3
.L173:
	movsd	80+workers(%rip), %xmm1
	movl	104+workers(%rip), %eax
	subsd	%xmm0, %xmm1
	maxsd	%xmm2, %xmm1
	movapd	%xmm1, %xmm2
	testl	%eax, %eax
	je	.L176
	addsd	88+workers(%rip), %xmm3
	addq	96+workers(%rip), %r9
	movl	%edx, %eax
.L176:
	movq	72+workers(%rip), %rbp
	movl	%ebx, %r15d
	addq	16+workers(%rip), %rbp
	je	.L177
	xorl	%ecx, %ecx
	movsd	.LC10(%rip), %xmm1
	cmpq	%rbp, handoff_counter(%rip)
	sete	%cl
	mulsd	%xmm2, %xmm1
	movl	%ecx, (%rsp)
	testq	%rbp, %rbp
	js	.L178
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rbp, %xmm0
.L179:
	divsd	%xmm0, %xmm1
	movl	$128, %edx
	movl	$2, %edi
	movl	%eax, 44(%rsp)
	leaq	160(%rsp), %r14
	movq	%r9, 32(%rsp)
	movq	%r14, %rsi
	movsd	%xmm3, 24(%rsp)
	movsd	%xmm2, 16(%rsp)
	movsd	%xmm1, 8(%rsp)
	call	format_cpu_ids
	movl	44(%rsp), %eax
	pxor	%xmm0, %xmm0
	movq	$16718, 96(%rsp)
	movsd	8(%rsp), %xmm1
	movq	32(%rsp), %r9
	movaps	%xmm0, 112(%rsp)
	testl	%eax, %eax
	movq	$0, 104(%rsp)
	movsd	16(%rsp), %xmm2
	movsd	24(%rsp), %xmm3
	movaps	%xmm0, 144(%rsp)
	movq	$16718, 128(%rsp)
	movq	$0, 136(%rsp)
	jne	.L186
	leaq	96(%rsp), %r11
	leaq	128(%rsp), %r10
.L180:
	cmpl	$0, (%rsp)
	movq	72+workers(%rip), %rax
	movq	16+workers(%rip), %r9
	je	.L182
	leaq	.LC16(%rip), %rcx
	movq	%r10, 24(%rsp)
	movapd	%xmm2, %xmm0
	movq	%rbp, %r8
	movq	%r11, 16(%rsp)
	leaq	.LC25(%rip), %rsi
	movl	$1, %edi
	pushq	%rdx
	.cfi_def_cfa_offset 376
	movq	%r13, %rdx
	pushq	%rcx
	.cfi_def_cfa_offset 384
	movl	%r15d, %ecx
	pushq	%r14
	.cfi_def_cfa_offset 392
	pushq	%rax
	.cfi_def_cfa_offset 400
	movl	$2, %eax
	movsd	%xmm1, 40(%rsp)
	movsd	%xmm2, 32(%rsp)
	call	__printf_chk@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 368
	movq	%rbp, %r9
	movl	%ebx, %r8d
	pushq	$1
	.cfi_def_cfa_offset 376
	movl	$2, %ecx
	movq	%r13, %rdx
	movl	$1, %edi
	pushq	%r14
	.cfi_def_cfa_offset 384
	movq	40(%rsp), %r10
	leaq	.LC26(%rip), %rsi
	movl	$2, %eax
	pushq	%r10
	.cfi_def_cfa_offset 392
	movq	40(%rsp), %r11
	pushq	%r11
	.cfi_def_cfa_offset 400
	pushq	72+workers(%rip)
	.cfi_def_cfa_offset 408
	pushq	16+workers(%rip)
	.cfi_def_cfa_offset 416
	movsd	48(%rsp), %xmm2
	movsd	56(%rsp), %xmm1
	movapd	%xmm2, %xmm0
	call	__printf_chk@PLT
	addq	$48, %rsp
	.cfi_def_cfa_offset 368
	jmp	.L183
.L208:
	movq	32(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	24(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, %rbx
	call	strtoull@PLT
	movq	16(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	movq	%rax, %r12
	call	strtol@PLT
	movq	%r12, %rdx
	movl	%ebx, %ecx
	xorl	%edi, %edi
	movl	%eax, %esi
	call	run_false_sharing
	movl	%eax, %r12d
	jmp	.L183
.L161:
	movsd	(%rsp), %xmm0
	movl	$1, %esi
	movl	$1, %eax
	movq	stderr(%rip), %rdi
	leaq	.LC23(%rip), %rdx
	movl	$1, %r12d
	call	__fprintf_chk@PLT
	jmp	.L183
.L189:
	xorl	%r9d, %r9d
	pxor	%xmm3, %xmm3
	jmp	.L173
.L177:
	movl	$128, %edx
	leaq	160(%rsp), %r14
	movl	$2, %edi
	movl	%eax, 24(%rsp)
	movq	%r14, %rsi
	movq	%r9, 16(%rsp)
	movsd	%xmm3, 8(%rsp)
	movsd	%xmm2, (%rsp)
	call	format_cpu_ids
	movl	24(%rsp), %eax
	pxor	%xmm0, %xmm0
	movq	$16718, 96(%rsp)
	movsd	(%rsp), %xmm2
	movsd	8(%rsp), %xmm3
	movq	$0, 104(%rsp)
	testl	%eax, %eax
	movq	16(%rsp), %r9
	movq	$16718, 128(%rsp)
	movq	$0, 136(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 144(%rsp)
	jne	.L190
	movq	16+workers(%rip), %r9
	pxor	%xmm1, %xmm1
	leaq	96(%rsp), %r11
	leaq	128(%rsp), %r10
.L182:
	movq	%r10, 24(%rsp)
	movapd	%xmm2, %xmm0
	movq	%rbp, %r8
	movl	%r15d, %ecx
	movq	%r11, 16(%rsp)
	movq	%r13, %rdx
	movl	$1, %edi
	leaq	.LC25(%rip), %rsi
	pushq	%rax
	.cfi_def_cfa_offset 376
	leaq	.LC14(%rip), %rax
	movl	$2, %r12d
	pushq	%rax
	.cfi_def_cfa_offset 384
	movl	$2, %eax
	pushq	%r14
	.cfi_def_cfa_offset 392
	pushq	72+workers(%rip)
	.cfi_def_cfa_offset 400
	movsd	%xmm1, 40(%rsp)
	movsd	%xmm2, 32(%rsp)
	call	__printf_chk@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 368
	movq	%rbp, %r9
	movl	%ebx, %r8d
	pushq	$0
	.cfi_def_cfa_offset 376
	movl	$2, %ecx
	movq	%r13, %rdx
	movl	$1, %edi
	pushq	%r14
	.cfi_def_cfa_offset 384
	movq	40(%rsp), %r10
	leaq	.LC26(%rip), %rsi
	movl	$2, %eax
	pushq	%r10
	.cfi_def_cfa_offset 392
	movq	40(%rsp), %r11
	pushq	%r11
	.cfi_def_cfa_offset 400
	pushq	72+workers(%rip)
	.cfi_def_cfa_offset 408
	pushq	16+workers(%rip)
	.cfi_def_cfa_offset 416
	movsd	48(%rsp), %xmm2
	movsd	56(%rsp), %xmm1
	movapd	%xmm2, %xmm0
	call	__printf_chk@PLT
	addq	$48, %rsp
	.cfi_def_cfa_offset 368
	jmp	.L183
.L190:
	movl	$0, (%rsp)
	pxor	%xmm1, %xmm1
.L186:
	leaq	96(%rsp), %r11
	movapd	%xmm3, %xmm0
	movl	$32, %ecx
	movl	$1, %edx
	movq	%r11, %rdi
	movl	$32, %esi
	movl	$1, %eax
	movq	%r11, 16(%rsp)
	leaq	.LC11(%rip), %r8
	movsd	%xmm2, 32(%rsp)
	movsd	%xmm1, 24(%rsp)
	movq	%r9, 8(%rsp)
	call	__snprintf_chk@PLT
	leaq	128(%rsp), %r10
	movq	8(%rsp), %r9
	leaq	.LC12(%rip), %r8
	movq	%r10, %rdi
	movl	$32, %ecx
	movl	$1, %edx
	xorl	%eax, %eax
	movl	$32, %esi
	movq	%r10, 8(%rsp)
	call	__snprintf_chk@PLT
	movsd	32(%rsp), %xmm2
	movsd	24(%rsp), %xmm1
	movq	16(%rsp), %r11
	movq	8(%rsp), %r10
	jmp	.L180
.L178:
	movq	%rbp, %rdx
	movq	%rbp, %rcx
	pxor	%xmm0, %xmm0
	shrq	%rdx
	andl	$1, %ecx
	orq	%rcx, %rdx
	cvtsi2sdq	%rdx, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L179
.L211:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE5557:
	.size	main, .-main
	.local	barrier
	.comm	barrier,32,32
	.local	workers
	.comm	workers,14336,32
	.local	fs_iters
	.comm	fs_iters,8,8
	.data
	.align 8
	.type	fs_stride, @object
	.size	fs_stride, 8
fs_stride:
	.quad	1
	.local	fs_counters
	.comm	fs_counters,8,8
	.local	stop
	.comm	stop,4,64
	.local	go
	.comm	go,4,64
	.local	handoff_counter
	.comm	handoff_counter,8,64
	.local	mutex
	.comm	mutex,40,64
	.local	ticket_lock
	.comm	ticket_lock,16,64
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
	.long	3
	.section	.rodata.str1.1
.LC28:
	.string	"tas"
.LC29:
	.string	"ttas"
.LC30:
	.string	"backoff"
.LC31:
	.string	"ticket"
.LC32:
	.string	"mutex"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	lock_names, @object
	.size	lock_names, 40
lock_names:
	.quad	.LC28
	.quad	.LC29
	.quad	.LC30
	.quad	.LC31
	.quad	.LC32
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	5495882810672693584
	.quad	6076850431274341471
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC10:
	.long	0
	.long	1104006501
	.align 8
.LC18:
	.long	0
	.long	1093567616
	.align 8
.LC22:
	.long	0
	.long	1077805056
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
