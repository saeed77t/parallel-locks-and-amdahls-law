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
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC1:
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
	ja	.L8
	addq	$8, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L8:
	.cfi_restore_state
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC1(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5550:
	.size	wait_barrier, .-wait_barrier
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC2:
	.string	";"
.LC3:
	.string	""
.LC4:
	.string	"%s%d->%d"
	.text
	.p2align 4
	.type	format_cpu_ids, @function
format_cpu_ids:
.LFB5554:
	.cfi_startproc
	movb	$0, (%rsi)
	testl	%edi, %edi
	jle	.L17
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	leaq	.LC3(%rip), %r9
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
	jmp	.L13
	.p2align 4,,10
	.p2align 3
.L18:
	cltq
	cmpq	%rax, %r13
	jbe	.L9
	addq	%rax, %r15
	cmpq	%r12, %r14
	je	.L9
	movl	4(%r14), %edx
	movl	(%r14), %eax
	addq	$56, %r14
	leaq	.LC2(%rip), %r9
.L13:
	pushq	%rdx
	.cfi_def_cfa_offset 72
	movq	%rbp, %r13
	movq	$-1, %rcx
	movl	$1, %edx
	pushq	%rax
	.cfi_def_cfa_offset 80
	subq	%r15, %r13
	leaq	(%rbx,%r15), %rdi
	leaq	.LC4(%rip), %r8
	movq	%r13, %rsi
	xorl	%eax, %eax
	call	__snprintf_chk@PLT
	popq	%rdx
	.cfi_def_cfa_offset 72
	popq	%rcx
	.cfi_def_cfa_offset 64
	testl	%eax, %eax
	jns	.L18
.L9:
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
.L17:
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
	.string	"Task5b | Variant=%s | N=%d | Line=%ld B | Iters=%lu | Run=%d | Time=%.6f s | ns/inc(per-thread)=%.3f | ns/inc(aggregate)=%.3f | CPUs=%s | Status=%s\n"
	.section	.rodata.str1.1
.LC14:
	.string	"FAIL"
	.section	.rodata.str1.8
	.align 8
.LC15:
	.string	"CSV5B,%s,%d,%ld,%lu,%d,%.6f,%.3f,%.3f,%s,%s,%s,%d\n"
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
	subq	$2760, %rsp
	.cfi_def_cfa_offset 2816
	movl	%edi, 32(%rsp)
	movl	$190, %edi
	movl	%esi, 12(%rsp)
	movq	%rdx, 16(%rsp)
	movl	%ecx, 40(%rsp)
	movq	%fs:40, %rax
	movq	%rax, 2744(%rsp)
	xorl	%eax, %eax
	call	sysconf@PLT
	cmpq	$7, %rax
	jle	.L20
	movq	%rax, %r13
	testb	$7, %al
	movl	$64, %eax
	cmovne	%rax, %r13
.L20:
	movl	32(%rsp), %edi
	movq	%r13, %rax
	movl	$1, %edx
	movq	%r13, %rsi
	sarq	$3, %rax
	movq	16(%rsp), %rcx
	movq	$0, 88(%rsp)
	testl	%edi, %edi
	leaq	88(%rsp), %rdi
	cmove	%rdx, %rax
	movslq	12(%rsp), %rdx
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
	movq	88(%rsp), %rdi
	movq	%r12, %rdx
	xorl	%esi, %esi
	leaq	workers(%rip), %r14
	call	memset@PLT
	movq	88(%rsp), %rax
	xorl	%esi, %esi
	movq	%r14, %rdi
	movl	$14336, %edx
	movq	%rax, fs_counters(%rip)
	movl	$0, go(%rip)
	call	memset@PLT
	movl	12(%rsp), %ebx
	xorl	%esi, %esi
	leaq	barrier(%rip), %rdi
	leal	1(%rbx), %edx
	call	pthread_barrier_init@PLT
	movl	%eax, 24(%rsp)
	testl	%eax, %eax
	jne	.L73
	testl	%ebx, %ebx
	jle	.L75
	leaq	112(%rsp), %rbp
	xorl	%ebx, %ebx
	leaq	worker_false_sharing(%rip), %r12
	movq	%rbp, 48(%rsp)
	movq	%rbp, %r15
	movl	%ebx, %ebp
	movl	12(%rsp), %ebx
	jmp	.L28
	.p2align 4,,10
	.p2align 3
.L27:
	leal	1(%rbp), %edx
	addq	$56, %r14
	addq	$8, %r15
	cmpl	%edx, %ebx
	je	.L76
	movl	%edx, %ebp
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
	movq	88(%rsp), %rdi
	call	free@PLT
	movl	$1, 24(%rsp)
.L19:
	movq	2744(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L77
	movl	24(%rsp), %eax
	addq	$2760, %rsp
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
	movl	$1, 24(%rsp)
	jmp	.L19
.L76:
	movl	%ebp, %ebx
	movq	48(%rsp), %rbp
	movl	%edx, 48(%rsp)
	call	wait_barrier
	leaq	96(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	48(%rsp), %edx
	testl	%eax, %eax
	jne	.L50
	movl	$60, %edi
	movl	%edx, 48(%rsp)
	movq	96(%rsp), %r15
	leaq	8(%rbp,%rbx,8), %r12
	movq	104(%rsp), %r14
	call	alarm@PLT
	movl	$1, go(%rip)
	movq	%rbx, 56(%rsp)
	movq	%rbp, %rbx
	movl	48(%rsp), %ebp
	jmp	.L36
	.p2align 4,,10
	.p2align 3
.L35:
	addq	$8, %rbx
	cmpq	%r12, %rbx
	je	.L78
.L36:
	movq	(%rbx), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	testl	%eax, %eax
	je	.L35
	jmp	.L73
.L78:
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movq	56(%rsp), %rbx
	xorl	%edi, %edi
	cvtsi2sdq	%r15, %xmm0
	movl	%ebp, 56(%rsp)
	xorl	%ebp, %ebp
	cvtsi2sdq	%r14, %xmm1
	divsd	.LC10(%rip), %xmm1
	movl	$1, %r14d
	imulq	$56, %rbx, %rbx
	addsd	%xmm0, %xmm1
	movsd	%xmm1, 48(%rsp)
	call	alarm@PLT
	leaq	barrier(%rip), %rdi
	call	pthread_barrier_destroy@PLT
	pxor	%xmm4, %xmm4
	movl	56(%rsp), %edx
	xorl	%r9d, %r9d
	movq	fs_stride(%rip), %rcx
	movq	16(%rsp), %r10
	movapd	%xmm4, %xmm3
	leaq	24+workers(%rip), %rax
	leaq	56(%rax), %rdi
	movsd	48(%rsp), %xmm1
	leaq	0(,%rcx,8), %r8
	addq	%rbx, %rdi
	movq	fs_counters(%rip), %rcx
	movl	$1, %ebx
	jmp	.L42
.L80:
	addsd	8(%rax), %xmm4
	addq	16(%rax), %rbp
.L40:
	movq	(%rcx), %rsi
	cmpq	%rsi, %r10
	cmovne	%r9d, %ebx
	addq	$56, %rax
	addq	%r8, %rcx
	cmpq	%rdi, %rax
	je	.L79
.L42:
	movsd	(%rax), %xmm0
	movl	24(%rax), %esi
	subsd	%xmm1, %xmm0
	maxsd	%xmm3, %xmm0
	movapd	%xmm0, %xmm3
	testl	%esi, %esi
	jne	.L80
	xorl	%r14d, %r14d
	jmp	.L40
.L79:
	movsd	.LC10(%rip), %xmm2
	movq	16(%rsp), %rax
	mulsd	%xmm3, %xmm2
	testq	%rax, %rax
	js	.L43
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L44:
	pxor	%xmm5, %xmm5
	movapd	%xmm2, %xmm1
	cmpl	$0, 32(%rsp)
	movl	12(%rsp), %edi
	cvtsi2sdl	%edx, %xmm5
	divsd	%xmm0, %xmm1
	leaq	.LC7(%rip), %rdx
	movsd	%xmm4, 72(%rsp)
	leaq	.LC6(%rip), %rax
	leaq	2224(%rsp), %r12
	movsd	%xmm3, 64(%rsp)
	cmove	%rdx, %rax
	movq	%r12, %rsi
	movl	$512, %edx
	movq	$16718, 2160(%rsp)
	movq	$0, 2168(%rsp)
	mulsd	%xmm5, %xmm0
	movq	%rax, %r15
	movq	$16718, 2192(%rsp)
	movq	$0, 2200(%rsp)
	divsd	%xmm0, %xmm2
	pxor	%xmm0, %xmm0
	movaps	%xmm0, 2176(%rsp)
	movaps	%xmm0, 2208(%rsp)
	movsd	%xmm1, 56(%rsp)
	movsd	%xmm2, 48(%rsp)
	call	format_cpu_ids
	testl	%r14d, %r14d
	movsd	48(%rsp), %xmm2
	movsd	56(%rsp), %xmm1
	movsd	64(%rsp), %xmm3
	movsd	72(%rsp), %xmm4
	jne	.L49
	leaq	2160(%rsp), %rax
	leaq	2192(%rsp), %r14
	movq	%rax, 32(%rsp)
.L46:
	testl	%ebx, %ebx
	jne	.L47
	leaq	.LC14(%rip), %rax
	pushq	%rdx
	.cfi_def_cfa_offset 2824
	movapd	%xmm3, %xmm0
	movq	%r13, %r8
	pushq	%rax
	.cfi_def_cfa_offset 2832
	movq	%r15, %rdx
	leaq	.LC13(%rip), %rsi
	movl	$1, %edi
	pushq	%r12
	.cfi_def_cfa_offset 2840
	movl	64(%rsp), %ebx
	movl	$3, %eax
	pushq	%rbx
	.cfi_def_cfa_offset 2848
	movl	44(%rsp), %ebp
	movq	48(%rsp), %r9
	movl	%ebp, %ecx
	movsd	%xmm2, 80(%rsp)
	movsd	%xmm1, 72(%rsp)
	movsd	%xmm3, 56(%rsp)
	call	__printf_chk@PLT
	addq	$24, %rsp
	.cfi_def_cfa_offset 2824
	movq	%r13, %r8
	movl	%ebp, %ecx
	pushq	$0
	.cfi_def_cfa_offset 2832
	movq	%r15, %rdx
	movl	$1, %edi
	movl	$3, %eax
	pushq	%r12
	.cfi_def_cfa_offset 2840
	leaq	.LC15(%rip), %rsi
	pushq	%r14
	.cfi_def_cfa_offset 2848
	pushq	64(%rsp)
	.cfi_def_cfa_offset 2856
	pushq	%rbx
	.cfi_def_cfa_offset 2864
	movsd	72(%rsp), %xmm3
	movsd	96(%rsp), %xmm2
	movsd	88(%rsp), %xmm1
	movq	64(%rsp), %r9
	movapd	%xmm3, %xmm0
	call	__printf_chk@PLT
	movq	136(%rsp), %rdi
	addq	$48, %rsp
	.cfi_def_cfa_offset 2816
	call	free@PLT
	movl	$2, 24(%rsp)
	movq	$0, fs_counters(%rip)
	jmp	.L19
.L47:
	pushq	%rax
	.cfi_def_cfa_offset 2824
	leaq	.LC16(%rip), %rax
	movapd	%xmm3, %xmm0
	movq	%r13, %r8
	pushq	%rax
	.cfi_def_cfa_offset 2832
	movq	%r15, %rdx
	leaq	.LC13(%rip), %rsi
	movl	$1, %edi
	pushq	%r12
	.cfi_def_cfa_offset 2840
	movl	64(%rsp), %ebx
	movl	$3, %eax
	pushq	%rbx
	.cfi_def_cfa_offset 2848
	movl	44(%rsp), %ebp
	movq	48(%rsp), %r9
	movl	%ebp, %ecx
	movsd	%xmm2, 88(%rsp)
	movsd	%xmm1, 80(%rsp)
	movsd	%xmm3, 72(%rsp)
	call	__printf_chk@PLT
	addq	$24, %rsp
	.cfi_def_cfa_offset 2824
	movq	%r13, %r8
	movl	%ebp, %ecx
	pushq	$1
	.cfi_def_cfa_offset 2832
	movq	%r15, %rdx
	movl	$1, %edi
	movl	$3, %eax
	pushq	%r12
	.cfi_def_cfa_offset 2840
	leaq	.LC15(%rip), %rsi
	pushq	%r14
	.cfi_def_cfa_offset 2848
	pushq	64(%rsp)
	.cfi_def_cfa_offset 2856
	pushq	%rbx
	.cfi_def_cfa_offset 2864
	movsd	88(%rsp), %xmm3
	movsd	104(%rsp), %xmm2
	movsd	96(%rsp), %xmm1
	movq	64(%rsp), %r9
	movapd	%xmm3, %xmm0
	call	__printf_chk@PLT
	movq	136(%rsp), %rdi
	addq	$48, %rsp
	.cfi_def_cfa_offset 2816
	call	free@PLT
	movq	$0, fs_counters(%rip)
	jmp	.L19
.L43:
	movq	16(%rsp), %rcx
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
	leaq	96(%rsp), %rsi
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
	movq	16(%rsp), %rax
	testq	%rax, %rax
	js	.L31
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L32:
	pxor	%xmm2, %xmm2
	pxor	%xmm3, %xmm3
	cmpl	$0, 32(%rsp)
	cvtsi2sdl	12(%rsp), %xmm2
	movapd	%xmm3, %xmm1
	divsd	%xmm0, %xmm1
	mulsd	%xmm2, %xmm0
	movapd	%xmm3, %xmm2
	divsd	%xmm0, %xmm2
	je	.L68
	movl	12(%rsp), %edi
	pxor	%xmm0, %xmm0
	movl	$512, %edx
	xorl	%ebp, %ebp
	leaq	2224(%rsp), %r12
	movsd	%xmm2, 56(%rsp)
	leaq	.LC6(%rip), %r15
	movq	%r12, %rsi
	movsd	%xmm1, 48(%rsp)
	movq	$16718, 2160(%rsp)
	movq	$0, 2168(%rsp)
	movq	$16718, 2192(%rsp)
	movq	$0, 2200(%rsp)
	movaps	%xmm0, 2176(%rsp)
	movaps	%xmm0, 2208(%rsp)
	call	format_cpu_ids
	pxor	%xmm3, %xmm3
	movl	32(%rsp), %ebx
	movsd	48(%rsp), %xmm1
	movsd	56(%rsp), %xmm2
	movapd	%xmm3, %xmm4
.L49:
	movapd	%xmm4, %xmm0
	movl	$32, %ecx
	movl	$1, %edx
	movl	$32, %esi
	leaq	2160(%rsp), %rax
	leaq	.LC11(%rip), %r8
	movsd	%xmm3, 64(%rsp)
	movq	%rax, %rdi
	movq	%rax, 32(%rsp)
	leaq	2192(%rsp), %r14
	movl	$1, %eax
	movsd	%xmm2, 56(%rsp)
	movsd	%xmm1, 48(%rsp)
	call	__snprintf_chk@PLT
	movq	%rbp, %r9
	movl	$32, %ecx
	movq	%r14, %rdi
	leaq	.LC12(%rip), %r8
	movl	$1, %edx
	movl	$32, %esi
	xorl	%eax, %eax
	call	__snprintf_chk@PLT
	movsd	64(%rsp), %xmm3
	movsd	56(%rsp), %xmm2
	movsd	48(%rsp), %xmm1
	jmp	.L46
.L68:
	movl	12(%rsp), %edi
	pxor	%xmm0, %xmm0
	movl	$512, %edx
	xorl	%ebp, %ebp
	leaq	2224(%rsp), %r12
	movsd	%xmm2, 48(%rsp)
	movl	$1, %ebx
	leaq	.LC7(%rip), %r15
	movq	%r12, %rsi
	movsd	%xmm1, 32(%rsp)
	movq	$16718, 2160(%rsp)
	movq	$0, 2168(%rsp)
	movq	$16718, 2192(%rsp)
	movq	$0, 2200(%rsp)
	movaps	%xmm0, 2176(%rsp)
	movaps	%xmm0, 2208(%rsp)
	call	format_cpu_ids
	pxor	%xmm3, %xmm3
	movsd	32(%rsp), %xmm1
	movsd	48(%rsp), %xmm2
	movapd	%xmm3, %xmm4
	jmp	.L49
.L31:
	movq	16(%rsp), %rsi
	pxor	%xmm0, %xmm0
	movq	%rsi, %rax
	andl	$1, %esi
	shrq	%rax
	orq	%rsi, %rax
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
	jbe	.L82
	jmp	.L96
	.p2align 4,,10
	.p2align 3
.L83:
	rep nop
.L82:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L83
	call	sched_getcpu@PLT
	movq	%r12, %rsi
	movl	$1, %edi
	movl	%eax, 4(%rbx)
	call	getrusage@PLT
	movq	fs_iters(%rip), %r14
	movl	%eax, %r12d
	testq	%r14, %r14
	je	.L84
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L85:
	movq	0(%r13), %rax
	addq	$1, %rdx
	addq	$1, %rax
	movq	%rax, 0(%r13)
	cmpq	%r14, %rdx
	jne	.L85
.L84:
	movq	%rsp, %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L97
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
	je	.L98
.L88:
	movl	%r13d, 48(%rbx)
	movq	%r14, 16(%rbx)
	movq	312(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L99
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
.L98:
	.cfi_restore_state
	movq	%rbp, %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L88
	pxor	%xmm0, %xmm0
	movsd	.LC17(%rip), %xmm2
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
	jmp	.L88
.L99:
	call	__stack_chk_fail@PLT
.L97:
	leaq	.LC9(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L96:
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC1(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
.LFE5553:
	.size	worker_false_sharing, .-worker_false_sharing
	.section	.text.unlikely,"ax",@progbits
.LCOLDB18:
	.text
.LHOTB18:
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
	jbe	.L101
	jmp	.L142
	.p2align 4,,10
	.p2align 3
.L102:
	rep nop
.L101:
	movl	go(%rip), %eax
	testl	%eax, %eax
	je	.L102
	call	sched_getcpu@PLT
	movq	%rbp, %rsi
	xorl	%r14d, %r14d
	movl	$1, %edi
	movl	%eax, 4(%rbx)
	leaq	.L106(%rip), %rbp
	movl	$1, %r13d
	leaq	.L123(%rip), %r15
	call	getrusage@PLT
	movl	%eax, 12(%rsp)
	movl	stop(%rip), %eax
	testl	%eax, %eax
	jne	.L143
	.p2align 4,,10
	.p2align 3
.L128:
	cmpl	$4, lock_id(%rip)
	ja	.L104
	movl	lock_id(%rip), %eax
	movslq	0(%rbp,%rax,4), %rax
	addq	%rbp, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L106:
	.long	.L135-.L106
	.long	.L109-.L106
	.long	.L133-.L106
	.long	.L107-.L106
	.long	.L105-.L106
	.text
	.p2align 4,,10
	.p2align 3
.L113:
	rep nop
.L109:
	movl	ttas_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L113
	movl	%r13d, %eax
	xchgl	ttas_flag(%rip), %eax
	testl	%eax, %eax
	jne	.L109
	jmp	.L141
	.p2align 4,,10
	.p2align 3
.L135:
	movl	$1, %edx
	jmp	.L110
	.p2align 4,,10
	.p2align 3
.L111:
	rep nop
.L110:
	movl	%edx, %eax
	xchgb	tas_flag(%rip), %al
	testb	%al, %al
	jne	.L111
	jmp	.L141
	.p2align 4,,10
	.p2align 3
.L133:
	movl	$16, %edx
.L108:
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	je	.L115
.L144:
	movl	%r13d, %eax
	xchgl	backoff_flag(%rip), %eax
	testl	%eax, %eax
	je	.L141
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L116:
	rep nop
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L116
	leal	(%rdx,%rdx), %eax
	cmpl	$1024, %edx
	cmovl	%eax, %edx
	movl	backoff_flag(%rip), %eax
	cmpl	$1, %eax
	jne	.L144
.L115:
	rep nop
	jmp	.L108
	.p2align 4,,10
	.p2align 3
.L107:
	movl	$1, %edx
	lock xaddq	%rdx, next_ticket(%rip)
	jmp	.L118
	.p2align 4,,10
	.p2align 3
.L119:
	rep nop
.L118:
	movq	now_serving(%rip), %rax
	cmpq	%rax, %rdx
	jne	.L119
	jmp	.L141
	.p2align 4,,10
	.p2align 3
.L105:
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_lock@PLT
	testl	%eax, %eax
	jne	.L120
.L141:
	movl	lock_id(%rip), %eax
	addq	$1, handoff_counter(%rip)
	cmpl	$4, %eax
	ja	.L121
	movslq	(%r15,%rax,4), %rax
	addq	%r15, %rax
	notrack jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L123:
	.long	.L127-.L123
	.long	.L126-.L123
	.long	.L125-.L123
	.long	.L124-.L123
	.long	.L122-.L123
	.text
	.p2align 4,,10
	.p2align 3
.L124:
	lock addq	$1, now_serving(%rip)
.L121:
	movl	stop(%rip), %eax
	addq	$1, %r14
	testl	%eax, %eax
	je	.L128
.L143:
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L145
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
	je	.L146
.L131:
	movl	%r13d, 48(%rbx)
	movq	%r14, 16(%rbx)
	movq	328(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L147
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
.L125:
	.cfi_restore_state
	movl	$0, backoff_flag(%rip)
	jmp	.L121
	.p2align 4,,10
	.p2align 3
.L126:
	movl	$0, ttas_flag(%rip)
	jmp	.L121
	.p2align 4,,10
	.p2align 3
.L127:
	movb	$0, tas_flag(%rip)
	jmp	.L121
	.p2align 4,,10
	.p2align 3
.L122:
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_unlock@PLT
	testl	%eax, %eax
	je	.L121
	jmp	.L120
	.p2align 4,,10
	.p2align 3
.L146:
	movq	%r12, %rsi
	movl	$1, %edi
	call	getrusage@PLT
	testl	%eax, %eax
	jne	.L131
	pxor	%xmm0, %xmm0
	movsd	.LC17(%rip), %xmm2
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
	jmp	.L131
.L147:
	call	__stack_chk_fail@PLT
.L145:
	leaq	.LC9(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	_exit@PLT
.L104:
	addq	$1, handoff_counter(%rip)
	jmp	.L121
.L142:
	movq	stderr(%rip), %rdi
	movl	%eax, %ecx
	movl	$1, %esi
	xorl	%eax, %eax
	leaq	.LC1(%rip), %rdx
	call	__fprintf_chk@PLT
	movl	$1, %edi
	call	_exit@PLT
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	worker_handoff.cold, @function
worker_handoff.cold:
.LFSB5552:
.L120:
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
.LCOLDE18:
	.text
.LHOTE18:
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"Usage:\n  %s handoff <lock> <duration_s> <run>\n  %s packed  <N> <iters_per_thread> <run>\n  %s padded  <N> <iters_per_thread> <run>\n"
	.section	.rodata.str1.1
.LC20:
	.string	"handoff"
	.section	.rodata.str1.8
	.align 8
.LC22:
	.string	"Task5a | Lock=%s | Run=%d | Time=%.6f s | Ops=%lu (T0=%lu, T1=%lu) | ns/handoff=%.3f | CPUs=%s | Status=%s\n"
	.align 8
.LC23:
	.string	"CSV5A,%s,%d,%d,%.6f,%lu,%lu,%lu,%.3f,%s,%s,%s,%d\n"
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
	jle	.L192
	leaq	timeout_handler(%rip), %rsi
	movl	$14, %edi
	call	signal@PLT
	movq	8(%rbp), %r12
	leaq	.LC20(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L193
	leaq	.LC7(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L194
	leaq	.LC6(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L195
.L174:
	movl	$1, %r12d
.L170:
	leaq	mutex(%rip), %rdi
	call	pthread_mutex_destroy@PLT
.L148:
	movq	296(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L196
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
.L193:
	.cfi_restore_state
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
.L155:
	movq	(%r12,%rbp,8), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L197
	addq	$1, %rbp
	cmpq	$5, %rbp
	jne	.L155
	jmp	.L174
.L192:
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC19(%rip), %rdx
	movl	$1, %esi
	movl	$1, %r12d
	movq	%rcx, %r9
	movq	%rcx, %r8
	call	__fprintf_chk@PLT
	jmp	.L148
.L195:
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
	leal	-1(%rax), %edx
	cmpl	$255, %edx
	ja	.L174
	testq	%r12, %r12
	je	.L174
	movq	%r12, %rdx
	movl	%ebx, %ecx
	movl	%eax, %esi
	movl	$1, %edi
	call	run_false_sharing.part.0
	movl	%eax, %r12d
	jmp	.L170
.L197:
	pxor	%xmm4, %xmm4
	comisd	(%rsp), %xmm4
	movl	%ebp, lock_id(%rip)
	jnb	.L174
	movsd	(%rsp), %xmm6
	comisd	.LC21(%rip), %xmm6
	ja	.L174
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
	jne	.L174
	movq	%r12, %rcx
	xorl	%esi, %esi
	leaq	worker_handoff(%rip), %r12
	movl	$0, workers(%rip)
	leaq	80(%rsp), %rdi
	movq	%r12, %rdx
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L174
	xorl	%esi, %esi
	leaq	88(%rsp), %rdi
	leaq	56+workers(%rip), %rcx
	movq	%r12, %rdx
	movl	$1, 56+workers(%rip)
	call	pthread_create@PLT
	testl	%eax, %eax
	jne	.L174
	call	wait_barrier
	leaq	48(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L174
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
	jle	.L156
	addq	$1, %rax
	subq	$1000000000, %rdx
	movq	%rax, 64(%rsp)
	movq	%rdx, 72(%rsp)
.L156:
	leaq	64(%rsp), %r12
.L157:
	xorl	%ecx, %ecx
	movq	%r12, %rdx
	movl	$1, %esi
	movl	$1, %edi
	call	clock_nanosleep@PLT
	cmpl	$4, %eax
	je	.L157
	testl	%eax, %eax
	jne	.L174
	xorl	%esi, %esi
	movl	$1, stop(%rip)
	movq	80(%rsp), %rdi
	call	pthread_join@PLT
	testl	%eax, %eax
	jne	.L174
	movq	88(%rsp), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L174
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
	pxor	%xmm3, %xmm3
	movsd	24+workers(%rip), %xmm2
	subsd	%xmm0, %xmm2
	maxsd	%xmm3, %xmm2
	testl	%edx, %edx
	je	.L179
	addsd	32+workers(%rip), %xmm3
	movq	40+workers(%rip), %r9
	movl	$1, %edx
.L160:
	movsd	80+workers(%rip), %xmm1
	movl	104+workers(%rip), %eax
	subsd	%xmm0, %xmm1
	maxsd	%xmm2, %xmm1
	movapd	%xmm1, %xmm2
	testl	%eax, %eax
	je	.L163
	addsd	88+workers(%rip), %xmm3
	addq	96+workers(%rip), %r9
	movl	%edx, %eax
.L163:
	movq	72+workers(%rip), %rbp
	movl	%ebx, %r15d
	addq	16+workers(%rip), %rbp
	je	.L164
	xorl	%ecx, %ecx
	movsd	.LC10(%rip), %xmm1
	cmpq	%rbp, handoff_counter(%rip)
	sete	%cl
	mulsd	%xmm2, %xmm1
	movl	%ecx, (%rsp)
	testq	%rbp, %rbp
	js	.L165
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rbp, %xmm0
.L166:
	divsd	%xmm0, %xmm1
	movl	$128, %edx
	pxor	%xmm0, %xmm0
	movl	$2, %edi
	leaq	160(%rsp), %r14
	movl	%eax, 44(%rsp)
	movq	%r14, %rsi
	movq	%r9, 32(%rsp)
	movsd	%xmm3, 24(%rsp)
	movsd	%xmm2, 16(%rsp)
	movq	$16718, 96(%rsp)
	movq	$0, 104(%rsp)
	movq	$16718, 128(%rsp)
	movq	$0, 136(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 144(%rsp)
	movsd	%xmm1, 8(%rsp)
	call	format_cpu_ids
	movl	44(%rsp), %eax
	movq	32(%rsp), %r9
	movsd	8(%rsp), %xmm1
	movsd	16(%rsp), %xmm2
	testl	%eax, %eax
	movsd	24(%rsp), %xmm3
	jne	.L176
	leaq	96(%rsp), %r11
	leaq	128(%rsp), %r10
.L167:
	cmpl	$0, (%rsp)
	movq	16+workers(%rip), %r9
	movq	72+workers(%rip), %rax
	je	.L169
	leaq	.LC16(%rip), %rcx
	movq	%r10, 24(%rsp)
	movapd	%xmm2, %xmm0
	movq	%rbp, %r8
	movq	%r11, 16(%rsp)
	leaq	.LC22(%rip), %rsi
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
	leaq	.LC23(%rip), %rsi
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
	jmp	.L170
.L194:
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
	leal	-1(%rax), %edx
	cmpl	$255, %edx
	ja	.L174
	testq	%r12, %r12
	je	.L174
	movq	%r12, %rdx
	movl	%ebx, %ecx
	movl	%eax, %esi
	xorl	%edi, %edi
	call	run_false_sharing.part.0
	movl	%eax, %r12d
	jmp	.L170
.L179:
	xorl	%r9d, %r9d
	pxor	%xmm3, %xmm3
	jmp	.L160
.L164:
	leaq	160(%rsp), %r14
	pxor	%xmm0, %xmm0
	movl	$128, %edx
	movl	$2, %edi
	movq	%r14, %rsi
	movl	%eax, 24(%rsp)
	movq	%r9, 16(%rsp)
	movsd	%xmm3, 8(%rsp)
	movsd	%xmm2, (%rsp)
	movq	$16718, 96(%rsp)
	movq	$0, 104(%rsp)
	movq	$16718, 128(%rsp)
	movq	$0, 136(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 144(%rsp)
	call	format_cpu_ids
	movl	24(%rsp), %eax
	movsd	(%rsp), %xmm2
	movsd	8(%rsp), %xmm3
	movq	16(%rsp), %r9
	testl	%eax, %eax
	jne	.L180
	movq	16+workers(%rip), %r9
	pxor	%xmm1, %xmm1
	leaq	96(%rsp), %r11
	leaq	128(%rsp), %r10
.L169:
	movq	%r10, 24(%rsp)
	movapd	%xmm2, %xmm0
	movq	%rbp, %r8
	movl	%r15d, %ecx
	movq	%r11, 16(%rsp)
	movq	%r13, %rdx
	movl	$1, %edi
	leaq	.LC22(%rip), %rsi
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
	leaq	.LC23(%rip), %rsi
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
	jmp	.L170
.L180:
	movl	$0, (%rsp)
	pxor	%xmm1, %xmm1
.L176:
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
	jmp	.L167
.L165:
	movq	%rbp, %rdx
	movq	%rbp, %rcx
	pxor	%xmm0, %xmm0
	shrq	%rdx
	andl	$1, %ecx
	orq	%rcx, %rdx
	cvtsi2sdq	%rdx, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L166
.L196:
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
	.long	3
	.section	.rodata.str1.1
.LC24:
	.string	"tas"
.LC25:
	.string	"ttas"
.LC26:
	.string	"backoff"
.LC27:
	.string	"ticket"
.LC28:
	.string	"mutex"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	lock_names, @object
	.size	lock_names, 40
lock_names:
	.quad	.LC24
	.quad	.LC25
	.quad	.LC26
	.quad	.LC27
	.quad	.LC28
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
.LC17:
	.long	0
	.long	1093567616
	.align 8
.LC21:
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
