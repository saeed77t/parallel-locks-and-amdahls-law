	.file	"task1a_simple.c"
	.text
	.p2align 4
	.type	private_work, @function
private_work:
.LFB19:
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
.LFE19:
	.size	private_work, .-private_work
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"PASS"
.LC2:
	.string	"FAIL"
.LC5:
	.string	"Initial a = %.3f ns\n"
.LC6:
	.string	"Initial T_C = %.3f ns\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC8:
	.string	"\n============================\n"
	.section	.rodata.str1.1
.LC9:
	.string	"Target F = %.2f\n"
.LC11:
	.string	"Estimated W = %d\n"
.LC12:
	.string	"Selected W = %d\n"
.LC13:
	.string	"Private time = %.3f ns\n"
.LC14:
	.string	"Shared time = %.3f ns\n"
.LC15:
	.string	"Measured F = %.4f\n"
	.section	.rodata.str1.8
	.align 8
.LC17:
	.string	"CALIBRATION WARNING: Adjust W!\n"
	.section	.rodata.str1.1
.LC18:
	.string	"Correctness = %s\n"
	.section	.rodata.str1.8
	.align 8
.LC20:
	.string	"TIME WARNING: Increase TOTAL_ITERS!\n"
	.section	.rodata.str1.1
.LC21:
	.string	"CSV,%.2f,%d,%d,%.6f,%.6f,%d\n"
.LC22:
	.string	"\nSink = %lu\n"
.LC23:
	.string	"\nSerial time = %.6f seconds\n"
.LC24:
	.string	"Total = %lu\n"
.LC25:
	.string	"Histogram sum = %lu\n"
.LC26:
	.string	"Max score = %lu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB21:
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
	leaq	-16384(%rsp), %r11
	.cfi_def_cfa 11, 16440
.LPSRL0:
	subq	$4096, %rsp
	orq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LPSRL0
	.cfi_def_cfa_register 7
	subq	$1784, %rsp
	.cfi_def_cfa_offset 18224
	movl	$1, %edi
	xorl	%ebx, %ebx
	movabsq	$1469598103934665603, %r12
	movq	%fs:40, %rax
	movq	%rax, 18152(%rsp)
	xorl	%eax, %eax
	leaq	112(%rsp), %r14
	movq	$0, 104(%rsp)
	movq	%r14, %rsi
	call	clock_gettime@PLT
	leaq	1760(%rsp), %rax
	xorl	%r11d, %r11d
	leaq	1824(%rsp), %rsi
	movabsq	$-7046029254386353131, %r10
	movq	%rax, 8(%rsp)
	movabsq	$-4658895280553007687, %r9
	movabsq	$-7723592293110705685, %r8
	movabsq	$1099511628211, %rdi
.L15:
	movq	8(%rsp), %rbp
	movq	%r11, %rcx
	movq	%rbp, %rdx
	.p2align 4,,10
	.p2align 3
.L16:
	addq	%r10, %rcx
	addq	$8, %rbp
	movq	%rcx, %r13
	shrq	$30, %r13
	xorq	%rcx, %r13
	imulq	%r9, %r13
	movq	%r13, %rax
	shrq	$27, %rax
	xorq	%r13, %rax
	imulq	%r8, %rax
	movq	%rax, %r13
	shrq	$31, %r13
	xorq	%r13, %rax
	movq	%rax, -8(%rbp)
	cmpq	%rbp, %rsi
	jne	.L16
	movq	%r12, %rax
	.p2align 4,,10
	.p2align 3
.L17:
	movzbl	(%rdx), %ecx
	addq	$1, %rdx
	xorq	%rcx, %rax
	imulq	%rdi, %rax
	cmpq	%rdx, %rsi
	jne	.L17
	addq	$1, %r11
	xorq	%rax, %rbx
	cmpq	$3000000, %r11
	jne	.L15
	leaq	128(%rsp), %r15
	movl	$1, %edi
	movabsq	$1469598103934665603, %r12
	movq	%r15, %rsi
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	movq	136(%rsp), %rax
	subq	120(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	pxor	%xmm1, %xmm1
	movq	128(%rsp), %rax
	subq	112(%rsp), %rax
	cvtsi2sdq	%rax, %xmm1
	movq	104(%rsp), %rax
	divsd	.LC3(%rip), %xmm0
	leaq	1296(%rsp), %rdx
	movabsq	$-7046029254386353131, %r11
	movabsq	$-4658895280553007687, %r10
	movabsq	$-7723592293110705685, %r9
	movabsq	$1099511628211, %rcx
	xorq	%rbx, %rax
	xorl	%ebx, %ebx
	movq	%rax, 104(%rsp)
	leaq	1232(%rsp), %rax
	movq	%rax, 40(%rsp)
	addsd	%xmm1, %xmm0
	divsd	.LC4(%rip), %xmm0
	movsd	%xmm0, 48(%rsp)
.L21:
	movq	40(%rsp), %r8
	movq	%rbx, %rsi
	movq	%r8, %rdi
	.p2align 4,,10
	.p2align 3
.L19:
	addq	%r11, %rsi
	addq	$8, %r8
	movq	%rsi, %rbp
	shrq	$30, %rbp
	xorq	%rsi, %rbp
	imulq	%r10, %rbp
	movq	%rbp, %rax
	shrq	$27, %rax
	xorq	%rbp, %rax
	imulq	%r9, %rax
	movq	%rax, %rbp
	shrq	$31, %rbp
	xorq	%rbp, %rax
	movq	%rax, -8(%r8)
	cmpq	%r8, %rdx
	jne	.L19
	movq	%r12, %rax
	.p2align 4,,10
	.p2align 3
.L20:
	movzbl	(%rdi), %esi
	addq	$1, %rdi
	xorq	%rsi, %rax
	imulq	%rcx, %rax
	cmpq	%rdi, %rdx
	jne	.L20
	movq	8(%rsp), %rdi
	movq	%rax, (%rdi,%rbx,8)
	addq	$1, %rbx
	cmpq	$2048, %rbx
	jne	.L21
	leaq	176(%rsp), %rbx
	xorl	%eax, %eax
	movq	%r14, %rsi
	xorl	%r12d, %r12d
	movl	$66, %ecx
	movq	%rbx, %rdi
	rep stosq
	movl	$1, %edi
	call	clock_gettime@PLT
	xorl	%r8d, %r8d
	movabsq	$6364136223846793005, %rdi
	movabsq	$1442695040888963407, %rsi
.L23:
	movq	%r8, %rax
	movl	$64, %edx
	andl	$2047, %eax
	movq	1760(%rsp,%rax,8), %r9
	movq	%r9, %rax
	.p2align 4,,10
	.p2align 3
.L22:
	imulq	%rdi, %rax
	addq	%rsi, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, 176(%rsp,%rcx,8)
	subl	$1, %edx
	jne	.L22
	addq	$1, %r8
	cmpq	%r9, %r12
	cmovb	%r9, %r12
	cmpq	$3000000, %r8
	jne	.L23
	movq	%r15, %rsi
	movl	$1, %edi
	xorq	$3000000, %r12
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movq	136(%rsp), %rax
	subq	120(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	movq	128(%rsp), %rax
	subq	112(%rsp), %rax
	divsd	.LC3(%rip), %xmm0
	cvtsi2sdq	%rax, %xmm1
	leaq	688(%rsp), %rax
	addsd	%xmm1, %xmm0
	divsd	.LC4(%rip), %xmm0
	movsd	%xmm0, 56(%rsp)
.L24:
	xorq	(%rbx), %r12
	addq	$8, %rbx
	cmpq	%rbx, %rax
	jne	.L24
	movsd	.LC3(%rip), %xmm0
	mulsd	48(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC5(%rip), %rsi
	movabsq	$6364136223846793005, %rbp
	movq	104(%rsp), %rax
	movabsq	$1442695040888963407, %r13
	xorq	%r12, %rax
	movl	$1, %r12d
	movq	%rax, 104(%rsp)
	movl	$1, %eax
	call	__printf_chk@PLT
	movl	$1, %edi
	movl	$1, %eax
	movsd	.LC3(%rip), %xmm0
	mulsd	56(%rsp), %xmm0
	leaq	.LC6(%rip), %rsi
	call	__printf_chk@PLT
	movq	.LC7(%rip), %rax
	movl	$10, 156(%rsp)
	movq	$0, 32(%rsp)
	movq	%rax, 168(%rsp)
	movq	.LC0(%rip), %rax
	movq	%rax, (%rsp)
	leaq	704(%rsp), %rax
	movq	%rax, 72(%rsp)
	leaq	1216(%rsp), %rax
	movq	%rax, 64(%rsp)
	leaq	1744(%rsp), %rax
	movq	%rax, 80(%rsp)
.L41:
	leaq	.LC8(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movsd	(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC9(%rip), %rsi
	movl	$1, %eax
	call	__printf_chk@PLT
	movsd	(%rsp), %xmm4
	movl	$1, %eax
	movsd	.LC10(%rip), %xmm2
	movsd	56(%rsp), %xmm0
	movsd	48(%rsp), %xmm1
	movl	$1, %edi
	leaq	.LC11(%rip), %rsi
	subsd	%xmm4, %xmm2
	mulsd	%xmm4, %xmm1
	mulsd	%xmm2, %xmm0
	divsd	%xmm1, %xmm0
	addsd	.LC0(%rip), %xmm0
	cvttsd2sil	%xmm0, %edx
	testl	%edx, %edx
	cmovle	%eax, %edx
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	call	__printf_chk@PLT
	movl	%r12d, %edx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC12(%rip), %rsi
	call	__printf_chk@PLT
	movq	%r14, %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movq	%r14, 16(%rsp)
	movl	%r12d, %r14d
	movq	%rbx, %r12
.L25:
	movq	%rbx, %rdi
	movl	%r14d, %esi
	addq	$1, %rbx
	call	private_work
	xorq	%rax, %r12
	cmpq	$3000000, %rbx
	jne	.L25
	movq	%r15, %rsi
	movl	$1, %edi
	movq	%r12, %rbx
	movl	%r14d, %r12d
	movq	16(%rsp), %r14
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movq	136(%rsp), %rax
	subq	120(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	movq	128(%rsp), %rax
	subq	112(%rsp), %rax
	divsd	.LC3(%rip), %xmm0
	cvtsi2sdq	%rax, %xmm1
	movq	104(%rsp), %rax
	xorq	%rbx, %rax
	xorl	%ebx, %ebx
	movq	%rax, 104(%rsp)
	addsd	%xmm1, %xmm0
	divsd	.LC4(%rip), %xmm0
	movsd	%xmm0, 16(%rsp)
.L26:
	movq	%rbx, %rdi
	movl	%r12d, %esi
	call	private_work
	movq	8(%rsp), %rdi
	movq	%rax, (%rdi,%rbx,8)
	addq	$1, %rbx
	cmpq	$2048, %rbx
	jne	.L26
	movq	72(%rsp), %rdi
	xorl	%eax, %eax
	movl	$66, %ecx
	movq	%r14, %rsi
	xorl	%ebx, %ebx
	rep stosq
	movl	$1, %edi
	call	clock_gettime@PLT
	xorl	%esi, %esi
.L28:
	movq	%rsi, %rax
	movl	$64, %edx
	andl	$2047, %eax
	movq	1760(%rsp,%rax,8), %rdi
	movq	%rdi, %rax
	.p2align 4,,10
	.p2align 3
.L27:
	imulq	%rbp, %rax
	addq	%r13, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, 704(%rsp,%rcx,8)
	subl	$1, %edx
	jne	.L27
	addq	$1, %rsi
	cmpq	%rdi, %rbx
	cmovb	%rdi, %rbx
	cmpq	$3000000, %rsi
	jne	.L28
	movq	%r15, %rsi
	movl	$1, %edi
	xorq	$3000000, %rbx
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movq	136(%rsp), %rax
	subq	120(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	movq	128(%rsp), %rax
	subq	112(%rsp), %rax
	divsd	.LC3(%rip), %xmm0
	cvtsi2sdq	%rax, %xmm1
	movq	72(%rsp), %rax
	addsd	%xmm0, %xmm1
	divsd	.LC4(%rip), %xmm1
.L29:
	xorq	(%rax), %rbx
	addq	$8, %rax
	cmpq	%rax, 64(%rsp)
	jne	.L29
	movsd	16(%rsp), %xmm5
	movapd	%xmm1, %xmm3
	movq	104(%rsp), %rax
	leaq	.LC13(%rip), %rsi
	movl	$1, %edi
	movsd	%xmm1, 16(%rsp)
	movapd	%xmm5, %xmm0
	xorq	%rbx, %rax
	addsd	%xmm1, %xmm0
	movq	%rax, 104(%rsp)
	movl	$1, %eax
	divsd	%xmm0, %xmm3
	movsd	.LC3(%rip), %xmm0
	mulsd	%xmm5, %xmm0
	movsd	%xmm3, 24(%rsp)
	call	__printf_chk@PLT
	movsd	16(%rsp), %xmm1
	movl	$1, %edi
	movsd	.LC3(%rip), %xmm0
	leaq	.LC14(%rip), %rsi
	movl	$1, %eax
	mulsd	%xmm1, %xmm0
	call	__printf_chk@PLT
	movsd	24(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC15(%rip), %rsi
	movl	$1, %eax
	call	__printf_chk@PLT
	movsd	(%rsp), %xmm6
	movsd	24(%rsp), %xmm3
	movapd	%xmm6, %xmm7
	subsd	.LC16(%rip), %xmm7
	comisd	%xmm3, %xmm7
	ja	.L30
	movsd	.LC16(%rip), %xmm0
	addsd	%xmm6, %xmm0
	comisd	%xmm0, %xmm3
	jbe	.L31
.L30:
	leaq	.LC17(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
.L31:
	movq	40(%rsp), %rdi
	xorl	%eax, %eax
	movl	$66, %ecx
	movq	%r14, %rsi
	xorl	%ebx, %ebx
	rep stosq
	movl	$1, %edi
	call	clock_gettime@PLT
	movq	%r14, 16(%rsp)
	movl	%r12d, %r14d
	movq	%rbx, %r12
.L34:
	movl	%r14d, %esi
	movq	%rbx, %rdi
	call	private_work
	movl	$64, %ecx
	movq	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L33:
	imulq	%rbp, %rdx
	addq	%r13, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, 1232(%rsp,%rsi,8)
	subl	$1, %ecx
	jne	.L33
	addq	$1, %rbx
	cmpq	%rax, %r12
	cmovb	%rax, %r12
	cmpq	$20000000, %rbx
	jne	.L34
	movq	%r15, %rsi
	movl	$1, %edi
	movq	%r12, %rbx
	movl	%r14d, %r12d
	movq	16(%rsp), %r14
	call	clock_gettime@PLT
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	xorl	%r8d, %r8d
	movq	136(%rsp), %rax
	subq	120(%rsp), %rax
	cvtsi2sdq	%rax, %xmm0
	movq	128(%rsp), %rax
	subq	112(%rsp), %rax
	divsd	.LC3(%rip), %xmm0
	cvtsi2sdq	%rax, %xmm1
	movq	40(%rsp), %rax
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 16(%rsp)
.L35:
	addq	(%rax), %r8
	addq	$8, %rax
	cmpq	%rax, 80(%rsp)
	jne	.L35
	cmpq	$1280000000, %r8
	je	.L64
	movsd	16(%rsp), %xmm0
	movl	$1, %edi
	movl	$1, %eax
	leaq	.LC23(%rip), %rsi
	movq	%r8, 88(%rsp)
	call	__printf_chk@PLT
	movl	$20000000, %edx
	leaq	.LC24(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	88(%rsp), %rdx
	leaq	.LC25(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	%rbx, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC26(%rip), %rsi
	xorl	%ebx, %ebx
	call	__printf_chk@PLT
	leaq	.LC2(%rip), %rdx
.L42:
	xorl	%eax, %eax
	leaq	.LC18(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	movsd	.LC19(%rip), %xmm6
	comisd	16(%rsp), %xmm6
	ja	.L65
.L38:
	movsd	(%rsp), %xmm0
	movl	%ebx, %r8d
	movl	$64, %ecx
	movl	%r12d, %edx
	movsd	16(%rsp), %xmm2
	movsd	24(%rsp), %xmm1
	movl	$1, %edi
	leaq	.LC21(%rip), %rsi
	movl	$3, %eax
	call	__printf_chk@PLT
	addq	$4, 32(%rsp)
	movq	32(%rsp), %rax
	cmpq	$8, %rax
	je	.L40
	movsd	160(%rsp,%rax,2), %xmm2
	movl	152(%rsp,%rax), %r12d
	movsd	%xmm2, (%rsp)
	jmp	.L41
.L65:
	leaq	.LC20(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	jmp	.L38
.L40:
	movq	104(%rsp), %rdx
	xorl	%eax, %eax
	movl	$1, %edi
	leaq	.LC22(%rip), %rsi
	call	__printf_chk@PLT
	movq	18152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L66
	addq	$18168, %rsp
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
.L64:
	.cfi_restore_state
	movsd	16(%rsp), %xmm0
	movl	$1, %edi
	movl	$1, %eax
	leaq	.LC23(%rip), %rsi
	call	__printf_chk@PLT
	movl	$20000000, %edx
	leaq	.LC24(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movl	$1280000000, %edx
	leaq	.LC25(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	%rbx, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC26(%rip), %rsi
	movl	$1, %ebx
	call	__printf_chk@PLT
	leaq	.LC1(%rip), %rdx
	jmp	.L42
.L66:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE21:
	.size	main, .-main
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	0
	.long	1071644672
	.align 8
.LC3:
	.long	0
	.long	1104006501
	.align 8
.LC4:
	.long	0
	.long	1095164768
	.align 8
.LC7:
	.long	-1717986918
	.long	1069128089
	.align 8
.LC10:
	.long	0
	.long	1072693248
	.align 8
.LC16:
	.long	-1717986918
	.long	1068079513
	.align 8
.LC19:
	.long	0
	.long	1073741824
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
