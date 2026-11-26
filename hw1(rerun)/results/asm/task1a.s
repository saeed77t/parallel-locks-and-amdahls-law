	.file	"task1a.c"
	.text
	.p2align 4
	.type	private_work, @function
private_work:
.LFB29:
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
.LFE29:
	.size	private_work, .-private_work
	.p2align 4
	.type	cmp_double, @function
cmp_double:
.LFB34:
	.cfi_startproc
	endbr64
	movsd	(%rdi), %xmm0
	movsd	(%rsi), %xmm1
	xorl	%eax, %eax
	comisd	%xmm1, %xmm0
	seta	%al
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
	subl	%edx, %eax
	ret
	.cfi_endproc
.LFE34:
	.size	cmp_double, .-cmp_double
	.p2align 4
	.type	median_of, @function
median_of:
.LFB35:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movslq	%esi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	movl	%esi, %ebx
	subq	$280, %rsp
	.cfi_def_cfa_offset 304
	movq	%fs:40, %rax
	movq	%rax, 264(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %r8
	testl	%esi, %esi
	jle	.L16
	movq	%rdi, %rsi
	leaq	0(,%rbp,8), %rdx
	movq	%r8, %rdi
	call	memcpy@PLT
	movq	%rax, %r8
.L16:
	movl	$8, %edx
	leaq	cmp_double(%rip), %rcx
	movq	%rbp, %rsi
	movq	%r8, %rdi
	call	qsort@PLT
	movl	%ebx, %edx
	shrl	$31, %edx
	leal	(%rbx,%rdx), %eax
	andl	$1, %eax
	subl	%edx, %eax
	cmpl	$1, %eax
	je	.L23
	movl	%ebx, %eax
	shrl	$31, %eax
	addl	%ebx, %eax
	sarl	%eax
	leal	-1(%rax), %edx
	cltq
	movslq	%edx, %rdx
	movsd	(%rsp,%rdx,8), %xmm0
	addsd	(%rsp,%rax,8), %xmm0
	mulsd	.LC0(%rip), %xmm0
.L15:
	movq	264(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L24
	addq	$280, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L23:
	.cfi_restore_state
	sarl	%ebx
	movslq	%ebx, %rbx
	movsd	(%rsp,%rbx,8), %xmm0
	jmp	.L15
.L24:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE35:
	.size	median_of, .-median_of
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"clock_gettime"
	.text
	.p2align 4
	.type	measure_shared, @function
measure_shared:
.LFB33:
	.cfi_startproc
	pushq	%r13
	.cfi_def_cfa_offset 16
	.cfi_offset 13, -16
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	leaq	-16384(%rsp), %r11
	.cfi_def_cfa 11, 16424
.LPSRL0:
	subq	$4096, %rsp
	orq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LPSRL0
	.cfi_def_cfa_register 7
	subq	$600, %rsp
	.cfi_def_cfa_offset 17024
	xorl	%ebx, %ebx
	movq	%fs:40, %rax
	movq	%rax, 16968(%rsp)
	xorl	%eax, %eax
	movl	%edi, %r12d
	movq	%rsi, %rbp
	leaq	576(%rsp), %r13
	.p2align 4,,10
	.p2align 3
.L26:
	movq	%rbx, %rdi
	movl	%r12d, %esi
	call	private_work
	movq	%rax, 0(%r13,%rbx,8)
	addq	$1, %rbx
	cmpq	$2048, %rbx
	jne	.L26
	leaq	48(%rsp), %rbx
	xorl	%eax, %eax
	movl	$66, %ecx
	movq	%rbx, %rdi
	leaq	16(%rsp), %rsi
	rep stosq
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L31
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%r13d, %r13d
	cvtsi2sdq	16(%rsp), %xmm1
	cvtsi2sdq	24(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 8(%rsp)
	testq	%rbp, %rbp
	je	.L36
	movabsq	$6364136223846793005, %rdi
	xorl	%r8d, %r8d
	movabsq	$1442695040888963407, %rsi
	.p2align 4,,10
	.p2align 3
.L30:
	movq	%r8, %rax
	movl	$64, %edx
	andl	$2047, %eax
	movq	576(%rsp,%rax,8), %r9
	movq	%r9, %rax
	.p2align 4,,10
	.p2align 3
.L29:
	imulq	%rdi, %rax
	addq	%rsi, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, 48(%rsp,%rcx,8)
	subl	$1, %edx
	jne	.L29
	addq	$1, %r8
	cmpq	%r9, %r13
	cmovb	%r9, %r13
	cmpq	%r8, %rbp
	jne	.L30
	movq	%rbp, %r12
.L28:
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L31
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movq	%r12, %rax
	movq	%rbx, %rdi
	cvtsi2sdq	32(%rsp), %xmm1
	xorq	%r13, %rax
	leaq	560(%rsp), %rdx
	cvtsi2sdq	40(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	subsd	8(%rsp), %xmm0
	.p2align 4,,10
	.p2align 3
.L32:
	xorq	(%rdi), %rax
	addq	$8, %rdi
	cmpq	%rdi, %rdx
	jne	.L32
	movq	sink(%rip), %rdx
	xorq	%rdx, %rax
	movq	%rax, sink(%rip)
	testq	%rbp, %rbp
	js	.L33
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rbp, %xmm1
.L34:
	divsd	%xmm1, %xmm0
	movq	16968(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L42
	addq	$16984, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
.L33:
	.cfi_restore_state
	movq	%rbp, %rax
	andl	$1, %ebp
	pxor	%xmm1, %xmm1
	shrq	%rax
	orq	%rbp, %rax
	cvtsi2sdq	%rax, %xmm1
	addsd	%xmm1, %xmm1
	jmp	.L34
.L36:
	xorl	%r12d, %r12d
	jmp	.L28
.L42:
	call	__stack_chk_fail@PLT
.L31:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE33:
	.size	measure_shared, .-measure_shared
	.section	.rodata.str1.1
.LC3:
	.string	"PASS"
.LC4:
	.string	"FAIL"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"Usage: %s [total_iters [cal_iters [reps]]]\n"
	.align 8
.LC6:
	.string	"Task 1a Calibration: C=%d, CAL_ITERS=%lu, TOTAL_ITERS=%lu, REPS=%d\n"
	.section	.rodata.str1.1
.LC7:
	.string	"CAL,%d,%d,%d,%.3f,%.3f,%.6f\n"
.LC8:
	.string	"CALSUM,%d,%d,%.3f,%.3f,%.6f\n"
.LC12:
	.string	"\n=== Target F = %.2f ===\n"
	.section	.rodata.str1.8
	.align 8
.LC13:
	.string	"Initial a = %.3f ns, T_C = %.3f ns, Estimated W = %d, Selected W = %d\n"
	.align 8
.LC14:
	.string	"Measured F = %.4f (|err| = %.4f)\n"
	.align 8
.LC16:
	.string	"CALIBRATION WARNING: |F_measured - target| > 0.05!\n"
	.align 8
.LC17:
	.string	"CALIBRATED,W50=%d,W10=%d,F50=%.6f,F10=%.6f,ITERS=%lu\n"
	.align 8
.LC18:
	.string	"Serial W=%d run=%d | Time=%.6f s | Total=%lu | HistSum=%lu | Status=%s\n"
	.align 8
.LC19:
	.string	"CSV,%.1f,%d,%d,%d,%.6f,%.6f,%d\n"
	.section	.rodata.str1.1
.LC20:
	.string	"\nSink = %lu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB36:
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
	subq	$1576, %rsp
	.cfi_def_cfa_offset 1632
	movq	%fs:40, %rax
	movq	%rax, 1560(%rsp)
	xorl	%eax, %eax
	cmpl	$1, %edi
	jg	.L90
	movl	$3, 12(%rsp)
	movl	$2000000, %ebp
	movq	$16000000, 48(%rsp)
.L44:
	movl	12(%rsp), %r9d
	movq	48(%rsp), %r8
	movq	%rbp, %rcx
	xorl	%eax, %eax
	movl	$64, %edx
	leaq	.LC6(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	leaq	80(%rsp), %rax
	movq	$0, 40(%rsp)
	movq	%rax, 24(%rsp)
	.p2align 4,,10
	.p2align 3
.L50:
	leaq	96(%rsp), %rax
	movl	40(%rsp), %r12d
	movl	$1, %r13d
	movq	%rax, 16(%rsp)
	movq	%rbp, %rax
	andl	$1, %eax
	movq	%rax, 32(%rsp)
	.p2align 4,,10
	.p2align 3
.L56:
	movq	24(%rsp), %rsi
	movl	$1, %edi
	movl	%r13d, %r14d
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L53
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	cvtsi2sdq	80(%rsp), %xmm1
	cvtsi2sdq	88(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, (%rsp)
	.p2align 4,,10
	.p2align 3
.L52:
	movq	%r15, %rdi
	movl	%r12d, %esi
	addq	$1, %r15
	call	private_work
	xorq	%rax, %rbx
	cmpq	%rbp, %r15
	jb	.L52
	movq	16(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L53
	pxor	%xmm0, %xmm0
	movq	sink(%rip), %rax
	pxor	%xmm2, %xmm2
	cvtsi2sdq	96(%rsp), %xmm0
	xorq	%rax, %rbx
	cvtsi2sdq	104(%rsp), %xmm2
	divsd	.LC2(%rip), %xmm2
	movq	%rbx, sink(%rip)
	addsd	%xmm0, %xmm2
	subsd	(%rsp), %xmm2
	testq	%rbp, %rbp
	js	.L54
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rbp, %xmm0
.L55:
	divsd	%xmm0, %xmm2
	movq	%rbp, %rsi
	movl	%r12d, %edi
	leaq	512(%rsp), %rbx
	movsd	%xmm2, (%rsp)
	call	measure_shared
	movsd	(%rsp), %xmm2
	movl	%r14d, %ecx
	movl	%r12d, %edx
	movapd	%xmm0, %xmm3
	movapd	%xmm0, %xmm1
	movsd	%xmm0, 760(%rsp,%r13,8)
	movsd	.LC2(%rip), %xmm0
	addsd	%xmm2, %xmm3
	leaq	768(%rsp), %rax
	movl	$1, %edi
	movsd	%xmm2, 504(%rsp,%r13,8)
	mulsd	%xmm2, %xmm0
	movapd	%xmm1, %xmm2
	movq	%rax, %r15
	movl	$64, %r8d
	leaq	.LC7(%rip), %rsi
	mulsd	.LC2(%rip), %xmm1
	movl	$3, %eax
	addq	$1, %r13
	divsd	%xmm3, %xmm2
	call	__printf_chk@PLT
	cmpl	%r13d, 12(%rsp)
	jge	.L56
	movl	12(%rsp), %r14d
	movq	%rbx, %rdi
	movl	%r14d, %esi
	call	median_of
	movq	40(%rsp), %rbx
	movq	%r15, %rdi
	movl	%r14d, %esi
	movsd	%xmm0, (%rsp)
	leaq	400(%rsp), %r15
	movsd	%xmm0, 176(%rsp,%rbx,8)
	call	median_of
	movsd	(%rsp), %xmm3
	movl	%r12d, %edx
	movl	$64, %ecx
	movapd	%xmm0, %xmm1
	movl	$1, %edi
	movl	$3, %eax
	movsd	%xmm0, 288(%rsp,%rbx,8)
	movapd	%xmm3, %xmm0
	movapd	%xmm1, %xmm2
	leaq	.LC8(%rip), %rsi
	addsd	%xmm1, %xmm0
	mulsd	.LC2(%rip), %xmm1
	divsd	%xmm0, %xmm2
	movsd	.LC2(%rip), %xmm0
	mulsd	%xmm3, %xmm0
	movsd	%xmm2, (%r15,%rbx,8)
	addq	$1, %rbx
	call	__printf_chk@PLT
	movq	%rbx, 40(%rsp)
	cmpq	$13, %rbx
	jne	.L50
	movq	.LC0(%rip), %rax
	movq	.LC11(%rip), %xmm3
	xorl	%ebx, %ebx
	leaq	.LC12(%rip), %r13
	movsd	184(%rsp), %xmm6
	leaq	.LC13(%rip), %r12
	movsd	296(%rsp), %xmm7
	leaq	.LC14(%rip), %rbp
	movq	%rax, 160(%rsp)
	movq	.LC9(%rip), %rax
	movsd	%xmm6, (%rsp)
	movq	%rax, 168(%rsp)
	movabsq	$38654705665, %rax
	movq	%rax, 152(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 72(%rsp)
	leaq	152(%rsp), %rax
	movq	%rax, 64(%rsp)
	movsd	%xmm7, 16(%rsp)
.L64:
	movq	72(%rsp), %rax
	movsd	.LC10(%rip), %xmm0
	movl	$1, %r14d
	movsd	(%rsp), %xmm2
	movsd	(%rax,%rbx,8), %xmm1
	movl	$1, %eax
	mulsd	%xmm1, %xmm2
	subsd	%xmm1, %xmm0
	mulsd	16(%rsp), %xmm0
	divsd	%xmm2, %xmm0
	movsd	408(%rsp), %xmm2
	subsd	%xmm1, %xmm2
	andpd	%xmm3, %xmm2
	addsd	.LC0(%rip), %xmm0
	cvttsd2sil	%xmm0, %edx
	testl	%edx, %edx
	cmovle	%eax, %edx
	movl	$2, %eax
	jmp	.L58
	.p2align 4,,10
	.p2align 3
.L61:
	movsd	(%r15,%rax,8), %xmm0
	subsd	%xmm1, %xmm0
	andpd	%xmm3, %xmm0
	comisd	%xmm0, %xmm2
	minsd	%xmm2, %xmm0
	cmova	%eax, %r14d
	movapd	%xmm0, %xmm2
	addq	$1, %rax
.L58:
	cmpq	$13, %rax
	jne	.L61
	movq	64(%rsp), %rax
	movapd	%xmm1, %xmm0
	movq	%r13, %rsi
	movl	%edx, 24(%rsp)
	movl	$1, %edi
	movsd	%xmm2, 32(%rsp)
	movl	%r14d, (%rax,%rbx,4)
	movl	$1, %eax
	call	__printf_chk@PLT
	movl	24(%rsp), %edx
	movl	%r14d, %ecx
	movq	%r12, %rsi
	movsd	.LC2(%rip), %xmm1
	movsd	.LC2(%rip), %xmm0
	movl	$1, %edi
	movslq	%r14d, %r14
	mulsd	16(%rsp), %xmm1
	movl	$2, %eax
	mulsd	(%rsp), %xmm0
	call	__printf_chk@PLT
	movsd	32(%rsp), %xmm2
	movq	%rbp, %rsi
	movsd	400(%rsp,%r14,8), %xmm0
	movl	$1, %edi
	movl	$2, %eax
	movapd	%xmm2, %xmm1
	movsd	%xmm2, 24(%rsp)
	call	__printf_chk@PLT
	movsd	24(%rsp), %xmm2
	comisd	.LC15(%rip), %xmm2
	movq	.LC11(%rip), %xmm3
	ja	.L91
.L62:
	cmpq	$1, %rbx
	jne	.L74
	movslq	156(%rsp), %rax
	movq	48(%rsp), %r12
	movl	$1, %edi
	movabsq	$6364136223846793005, %r14
	movslq	152(%rsp), %rsi
	movabsq	$1442695040888963407, %rbx
	movsd	400(%rsp,%rax,8), %xmm1
	movq	%rax, %rcx
	movq	%r12, %r8
	movl	$2, %eax
	movsd	400(%rsp,%rsi,8), %xmm0
	movq	%rsi, %rdx
	leaq	.LC17(%rip), %rsi
	call	__printf_chk@PLT
	movq	%r12, %rax
	movq	$0, 56(%rsp)
	salq	$6, %rax
	movq	%rax, 48(%rsp)
	leaq	1024(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 40(%rsp)
.L70:
	movq	72(%rsp), %rdi
	movq	56(%rsp), %rax
	movl	$1, %r15d
	movsd	(%rdi,%rax,8), %xmm7
	movq	64(%rsp), %rdi
	movl	(%rdi,%rax,4), %ebp
	movsd	%xmm7, 32(%rsp)
	.p2align 4,,10
	.p2align 3
.L69:
	movq	(%rsp), %rdi
	xorl	%eax, %eax
	movl	$66, %ecx
	movq	40(%rsp), %rsi
	rep stosq
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L53
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%r13d, %r13d
	cvtsi2sdq	112(%rsp), %xmm1
	cvtsi2sdq	120(%rsp), %xmm0
	divsd	.LC2(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%rsp)
	.p2align 4,,10
	.p2align 3
.L66:
	movl	%ebp, %esi
	movq	%r13, %rdi
	call	private_work
	movl	$64, %edx
	.p2align 4,,10
	.p2align 3
.L65:
	imulq	%r14, %rax
	addq	%rbx, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, 1024(%rsp,%rcx,8)
	subl	$1, %edx
	jne	.L65
	addq	$1, %r13
	cmpq	%r12, %r13
	jb	.L66
	testq	%r12, %r12
	movl	$1, %r8d
	movl	$1, %edi
	cmovne	%r12, %r8
	leaq	128(%rsp), %rsi
	movq	%r8, 24(%rsp)
	call	clock_gettime@PLT
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L53
	pxor	%xmm0, %xmm0
	pxor	%xmm2, %xmm2
	movq	(%rsp), %rax
	xorl	%edx, %edx
	cvtsi2sdq	128(%rsp), %xmm0
	movq	24(%rsp), %r8
	leaq	1536(%rsp), %rcx
	cvtsi2sdq	136(%rsp), %xmm2
	divsd	.LC2(%rip), %xmm2
	addsd	%xmm0, %xmm2
	subsd	16(%rsp), %xmm2
	.p2align 4,,10
	.p2align 3
.L67:
	addq	(%rax), %rdx
	addq	$8, %rax
	movq	%rdx, %r9
	cmpq	%rax, %rcx
	jne	.L67
	xorl	%r11d, %r11d
	leaq	.LC4(%rip), %rax
	cmpq	%r8, %r12
	jne	.L68
	xorl	%r11d, %r11d
	leaq	.LC3(%rip), %rdi
	cmpq	%rdx, 48(%rsp)
	cmove	%rdi, %rax
	sete	%r11b
.L68:
	movl	%r11d, 24(%rsp)
	subq	$8, %rsp
	.cfi_def_cfa_offset 1640
	movapd	%xmm2, %xmm0
	movl	%r15d, %ecx
	pushq	%rax
	.cfi_def_cfa_offset 1648
	movl	%ebp, %edx
	leaq	.LC18(%rip), %rsi
	movl	$1, %edi
	movl	$1, %eax
	movsd	%xmm2, 32(%rsp)
	call	__printf_chk@PLT
	movslq	%ebp, %rax
	movl	40(%rsp), %r9d
	movl	%r15d, %r8d
	movl	%ebp, %edx
	movl	$64, %ecx
	movl	$1, %edi
	addl	$1, %r15d
	movsd	416(%rsp,%rax,8), %xmm1
	movsd	32(%rsp), %xmm2
	leaq	.LC19(%rip), %rsi
	movl	$3, %eax
	movsd	48(%rsp), %xmm0
	call	__printf_chk@PLT
	popq	%rax
	.cfi_def_cfa_offset 1640
	popq	%rdx
	.cfi_def_cfa_offset 1632
	cmpl	12(%rsp), %r15d
	jle	.L69
	cmpq	$1, 56(%rsp)
	jne	.L77
	movq	sink(%rip), %rdx
	leaq	.LC20(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
.L43:
	movq	1560(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L92
	addq	$1576, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	movl	%r13d, %eax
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
.L54:
	.cfi_restore_state
	movq	%rbp, %rax
	pxor	%xmm0, %xmm0
	shrq	%rax
	orq	32(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	addsd	%xmm0, %xmm0
	jmp	.L55
.L90:
	movl	%edi, %r13d
	movq	8(%rsi), %rdi
	movq	%rsi, %rbx
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtoull@PLT
	movq	%rax, 48(%rsp)
	movq	%rax, %r14
	cmpl	$2, %r13d
	je	.L73
	movq	16(%rbx), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	call	strtoull@PLT
	testq	%r14, %r14
	movq	%rax, %rbp
	sete	%r12b
	cmpl	$3, %r13d
	je	.L45
	movq	24(%rbx), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	call	strtol@PLT
	testq	%rbp, %rbp
	je	.L49
	testb	%r12b, %r12b
	jne	.L49
	leal	-1(%rax), %edx
	cmpl	$31, %edx
	jbe	.L93
.L49:
	movq	(%rbx), %rcx
	movl	$1, %esi
	xorl	%eax, %eax
	movl	$1, %r13d
	movq	stderr(%rip), %rdi
	leaq	.LC5(%rip), %rdx
	call	__fprintf_chk@PLT
	jmp	.L43
.L74:
	movl	$1, %ebx
	jmp	.L64
.L77:
	movq	$1, 56(%rsp)
	jmp	.L70
.L73:
	movl	$2000000, %ebp
.L45:
	cmpq	$0, 48(%rsp)
	je	.L49
	testq	%rbp, %rbp
	je	.L49
	movl	$3, 12(%rsp)
	jmp	.L44
.L91:
	leaq	.LC16(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	.LC11(%rip), %xmm3
	jmp	.L62
.L53:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	exit@PLT
.L92:
	call	__stack_chk_fail@PLT
.L93:
	movl	%eax, 12(%rsp)
	jmp	.L44
	.cfi_endproc
.LFE36:
	.size	main, .-main
	.local	sink
	.comm	sink,8,8
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	0
	.long	1071644672
	.align 8
.LC2:
	.long	0
	.long	1104006501
	.align 8
.LC9:
	.long	-1717986918
	.long	1069128089
	.align 8
.LC10:
	.long	0
	.long	1072693248
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC11:
	.long	-1
	.long	2147483647
	.long	0
	.long	0
	.section	.rodata.cst8
	.align 8
.LC15:
	.long	-1717986918
	.long	1068079513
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
