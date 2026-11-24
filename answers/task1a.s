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
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"clock_gettime"
	.text
	.p2align 4
	.type	now_seconds, @function
now_seconds:
.LFB31:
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
	jne	.L18
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	cvtsi2sdq	(%rsp), %xmm1
	cvtsi2sdq	8(%rsp), %xmm0
	divsd	.LC1(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movq	24(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L19
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L18:
	.cfi_restore_state
	leaq	.LC0(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	exit@PLT
.L19:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE31:
	.size	now_seconds, .-now_seconds
	.section	.rodata.str1.1
.LC2:
	.string	"FAIL"
.LC3:
	.string	"PASS"
.LC4:
	.string	"Correctness = %s\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC6:
	.string	"WARNING: Serial runtime is below 2 seconds.\n"
	.section	.rodata.str1.1
.LC7:
	.string	"\nSerial benchmark: W = %d\n"
.LC8:
	.string	"Time = %.6f seconds\n"
.LC9:
	.string	"Total = %lu\n"
.LC10:
	.string	"Histogram sum = %lu\n"
.LC11:
	.string	"Max score = %lu\n"
	.text
	.p2align 4
	.type	run_serial, @function
run_serial:
.LFB35:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	$66, %ecx
	xorl	%r15d, %r15d
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	movl	%edi, %r14d
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	xorl	%r13d, %r13d
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	movabsq	$6364136223846793005, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	movabsq	$1442695040888963407, %rbx
	subq	$568, %rsp
	.cfi_def_cfa_offset 624
	movq	%fs:40, %rax
	movq	%rax, 552(%rsp)
	xorl	%eax, %eax
	leaq	16(%rsp), %rbp
	movq	%rbp, %rdi
	rep stosq
	call	now_seconds
	movsd	%xmm0, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L22:
	movl	%r14d, %esi
	movq	%r15, %rdi
	call	private_work
	movl	$64, %ecx
	movq	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L21:
	imulq	%r12, %rdx
	addq	%rbx, %rdx
	movq	%rdx, %rsi
	shrq	$58, %rsi
	addq	$1, 16(%rsp,%rsi,8)
	subl	$1, %ecx
	jne	.L21
	addq	$1, %r15
	cmpq	%rax, %r13
	cmovb	%rax, %r13
	cmpq	$20000000, %r15
	jne	.L22
	call	now_seconds
	subsd	8(%rsp), %xmm0
	xorl	%r12d, %r12d
	leaq	528(%rsp), %rax
	movsd	%xmm0, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L23:
	addq	0(%rbp), %r12
	addq	$8, %rbp
	cmpq	%rbp, %rax
	jne	.L23
	cmpq	$1280000000, %r12
	je	.L39
	movl	%r14d, %edx
	leaq	.LC7(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movsd	8(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC8(%rip), %rsi
	movl	$1, %eax
	call	__printf_chk@PLT
	movl	$20000000, %edx
	leaq	.LC9(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	%r12, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC10(%rip), %rsi
	call	__printf_chk@PLT
	movq	%r13, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC11(%rip), %rsi
	call	__printf_chk@PLT
	leaq	.LC2(%rip), %rdx
.L29:
	xorl	%eax, %eax
	leaq	.LC4(%rip), %rsi
	movl	$1, %edi
	call	__printf_chk@PLT
	movsd	.LC5(%rip), %xmm0
	comisd	8(%rsp), %xmm0
	ja	.L40
	movq	552(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L38
	addq	$568, %rsp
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
.L40:
	.cfi_restore_state
	movq	552(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L38
	addq	$568, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	leaq	.LC6(%rip), %rsi
	movl	$1, %edi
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
	jmp	__printf_chk@PLT
.L39:
	.cfi_restore_state
	movl	%r14d, %edx
	leaq	.LC7(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movsd	8(%rsp), %xmm0
	movl	$1, %edi
	leaq	.LC8(%rip), %rsi
	movl	$1, %eax
	call	__printf_chk@PLT
	movl	$20000000, %edx
	leaq	.LC9(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movl	$1280000000, %edx
	leaq	.LC10(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	%r13, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	leaq	.LC11(%rip), %rsi
	call	__printf_chk@PLT
	leaq	.LC3(%rip), %rdx
	jmp	.L29
.L38:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE35:
	.size	run_serial, .-run_serial
	.p2align 4
	.type	measure_shared, @function
measure_shared:
.LFB33:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	leaq	-16384(%rsp), %r11
	.cfi_def_cfa 11, 16416
.LPSRL0:
	subq	$4096, %rsp
	orq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LPSRL0
	.cfi_def_cfa_register 7
	subq	$592, %rsp
	.cfi_def_cfa_offset 17008
	xorl	%ebx, %ebx
	movq	%fs:40, %rax
	movq	%rax, 16968(%rsp)
	xorl	%eax, %eax
	movl	%edi, %ebp
	leaq	576(%rsp), %r12
	.p2align 4,,10
	.p2align 3
.L42:
	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	private_work
	movq	%rax, (%r12,%rbx,8)
	addq	$1, %rbx
	cmpq	$2048, %rbx
	jne	.L42
	leaq	48(%rsp), %rbx
	xorl	%eax, %eax
	movl	$66, %ecx
	movq	%rbx, %rdi
	leaq	16(%rsp), %rsi
	rep stosq
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L46
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%ebp, %ebp
	xorl	%r8d, %r8d
	cvtsi2sdq	16(%rsp), %xmm1
	movabsq	$6364136223846793005, %rdi
	movabsq	$1442695040888963407, %rsi
	cvtsi2sdq	24(%rsp), %xmm0
	divsd	.LC1(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L45:
	movq	%r8, %rax
	movl	$64, %edx
	andl	$2047, %eax
	movq	576(%rsp,%rax,8), %r9
	movq	%r9, %rax
	.p2align 4,,10
	.p2align 3
.L44:
	imulq	%rdi, %rax
	addq	%rsi, %rax
	movq	%rax, %rcx
	shrq	$58, %rcx
	addq	$1, 48(%rsp,%rcx,8)
	subl	$1, %edx
	jne	.L44
	addq	$1, %r8
	cmpq	%r9, %rbp
	cmovb	%r9, %rbp
	cmpq	$300000, %r8
	jne	.L45
	leaq	32(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L46
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorq	$300000, %rbp
	cvtsi2sdq	32(%rsp), %xmm1
	leaq	560(%rsp), %rax
	cvtsi2sdq	40(%rsp), %xmm0
	divsd	.LC1(%rip), %xmm0
	addsd	%xmm1, %xmm0
	subsd	8(%rsp), %xmm0
	.p2align 4,,10
	.p2align 3
.L47:
	xorq	(%rbx), %rbp
	addq	$8, %rbx
	cmpq	%rbx, %rax
	jne	.L47
	movq	sink(%rip), %rax
	divsd	.LC12(%rip), %xmm0
	xorq	%rbp, %rax
	movq	%rax, sink(%rip)
	movq	16968(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L54
	addq	$16976, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L46:
	.cfi_restore_state
	leaq	.LC0(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	exit@PLT
.L54:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE33:
	.size	measure_shared, .-measure_shared
	.section	.rodata.str1.1
.LC15:
	.string	"\nTarget F = %.2f\n"
.LC16:
	.string	"Initial W = %d\n"
	.section	.rodata.str1.8
	.align 8
.LC17:
	.string	"W = %d, T_private = %.3f ns, T_shared = %.3f ns, F = %.4f\n"
	.section	.rodata.str1.1
.LC20:
	.string	"Calibration accepted.\n"
	.section	.rodata.str1.8
	.align 8
.LC21:
	.string	"Calibration NOT verified. Adjust W and rerun.\n"
	.text
	.p2align 4
	.type	calibrate, @function
calibrate:
.LFB34:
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
	movabsq	$1469598103934665603, %r13
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	movabsq	$1099511628211, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	xorl	%ebx, %ebx
	subq	$184, %rsp
	.cfi_def_cfa_offset 240
	movsd	%xmm0, (%rsp)
	leaq	96(%rsp), %rbp
	movq	%fs:40, %rax
	movq	%rax, 168(%rsp)
	xorl	%eax, %eax
	call	now_seconds
	xorl	%r10d, %r10d
	leaq	160(%rsp), %rsi
	movabsq	$-7046029254386353131, %r9
	movabsq	$-4658895280553007687, %r8
	movsd	%xmm0, 8(%rsp)
	movabsq	$-7723592293110705685, %rdi
.L56:
	movq	%rbp, %r11
	movq	%rbp, %rcx
	movq	%r10, %rdx
	.p2align 4,,10
	.p2align 3
.L57:
	addq	%r9, %rdx
	addq	$8, %rcx
	movq	%rdx, %r14
	shrq	$30, %r14
	xorq	%rdx, %r14
	imulq	%r8, %r14
	movq	%r14, %rax
	shrq	$27, %rax
	xorq	%r14, %rax
	imulq	%rdi, %rax
	movq	%rax, %r14
	shrq	$31, %r14
	xorq	%r14, %rax
	movq	%rax, -8(%rcx)
	cmpq	%rcx, %rsi
	jne	.L57
	movq	%r13, %rax
	.p2align 4,,10
	.p2align 3
.L58:
	movzbl	(%r11), %edx
	addq	$1, %r11
	xorq	%rdx, %rax
	imulq	%r12, %rax
	cmpq	%r11, %rsi
	jne	.L58
	addq	$1, %r10
	xorq	%rax, %rbx
	cmpq	$300000, %r10
	jne	.L56
	leaq	48(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L61
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movl	$1, %edi
	movq	sink(%rip), %rax
	cvtsi2sdq	48(%rsp), %xmm1
	leaq	64(%rsp), %r15
	cvtsi2sdq	56(%rsp), %xmm0
	xorq	%rax, %rbx
	divsd	.LC1(%rip), %xmm0
	leaq	80(%rsp), %r14
	movq	%rbx, sink(%rip)
	leaq	.LC17(%rip), %r13
	addsd	%xmm0, %xmm1
	movsd	%xmm1, 24(%rsp)
	call	measure_shared
	movsd	(%rsp), %xmm5
	movsd	24(%rsp), %xmm1
	movl	$1, %eax
	movsd	.LC13(%rip), %xmm2
	subsd	8(%rsp), %xmm1
	movl	$1, %edi
	divsd	.LC12(%rip), %xmm1
	mulsd	%xmm5, %xmm1
	leaq	.LC15(%rip), %rsi
	subsd	%xmm5, %xmm2
	mulsd	%xmm2, %xmm0
	movsd	%xmm2, 16(%rsp)
	divsd	%xmm1, %xmm0
	addsd	.LC14(%rip), %xmm0
	cvttsd2sil	%xmm0, %r12d
	movapd	%xmm5, %xmm0
	testl	%r12d, %r12d
	cmovle	%eax, %r12d
	call	__printf_chk@PLT
	leaq	.LC16(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	movl	%r12d, %edx
	call	__printf_chk@PLT
	movl	$12, 24(%rsp)
.L71:
	movq	%r15, %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L61
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	cvtsi2sdq	64(%rsp), %xmm1
	cvtsi2sdq	72(%rsp), %xmm0
	divsd	.LC1(%rip), %xmm0
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L62:
	movq	%rbx, %rdi
	movl	%r12d, %esi
	addq	$1, %rbx
	call	private_work
	xorq	%rax, %rbp
	cmpq	$300000, %rbx
	jne	.L62
	movq	%r14, %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	testl	%eax, %eax
	jne	.L61
	pxor	%xmm1, %xmm1
	pxor	%xmm0, %xmm0
	movq	sink(%rip), %rax
	movl	%r12d, %edi
	cvtsi2sdq	80(%rsp), %xmm1
	cvtsi2sdq	88(%rsp), %xmm0
	divsd	.LC1(%rip), %xmm0
	xorq	%rax, %rbp
	movq	%rbp, sink(%rip)
	addsd	%xmm1, %xmm0
	subsd	8(%rsp), %xmm0
	movapd	%xmm0, %xmm4
	divsd	.LC12(%rip), %xmm4
	movsd	%xmm4, 8(%rsp)
	call	measure_shared
	movl	%r12d, %edx
	movq	%r13, %rsi
	movl	$1, %edi
	movsd	8(%rsp), %xmm4
	movapd	%xmm0, %xmm3
	movl	$3, %eax
	movsd	.LC1(%rip), %xmm1
	movapd	%xmm3, %xmm2
	movsd	%xmm3, 32(%rsp)
	mulsd	%xmm3, %xmm1
	movapd	%xmm4, %xmm0
	addsd	%xmm3, %xmm0
	divsd	%xmm0, %xmm2
	movsd	.LC1(%rip), %xmm0
	mulsd	%xmm4, %xmm0
	movsd	%xmm2, 40(%rsp)
	call	__printf_chk@PLT
	movsd	40(%rsp), %xmm2
	movsd	.LC19(%rip), %xmm7
	movsd	32(%rsp), %xmm3
	movapd	%xmm2, %xmm0
	subsd	(%rsp), %xmm0
	andpd	.LC18(%rip), %xmm0
	comisd	%xmm0, %xmm7
	jnb	.L87
	movsd	(%rsp), %xmm6
	movsd	16(%rsp), %xmm1
	pxor	%xmm0, %xmm0
	divsd	8(%rsp), %xmm3
	cvtsi2sdl	%r12d, %xmm0
	divsd	%xmm6, %xmm1
	comisd	%xmm6, %xmm2
	mulsd	%xmm1, %xmm0
	mulsd	%xmm3, %xmm0
	addsd	.LC14(%rip), %xmm0
	cvttsd2sil	%xmm0, %eax
	ja	.L66
	cmpl	%r12d, %eax
	setge	%dl
.L67:
	movsd	(%rsp), %xmm6
	comisd	%xmm2, %xmm6
	jbe	.L69
	testb	%dl, %dl
	jne	.L72
.L69:
	testl	%eax, %eax
	movl	$1, %ebx
	cmovg	%eax, %ebx
	cmpl	%r12d, %ebx
	je	.L70
.L88:
	subl	$1, 24(%rsp)
	je	.L70
	movl	%ebx, %r12d
	jmp	.L71
.L66:
	cmpl	%r12d, %eax
	jg	.L68
	leal	1(%r12), %eax
	movl	$1, %edx
	jmp	.L67
.L68:
	movsd	(%rsp), %xmm7
	comisd	%xmm2, %xmm7
	jbe	.L69
.L72:
	leal	-1(%r12), %eax
	movl	$1, %ebx
	testl	%eax, %eax
	cmovg	%eax, %ebx
	cmpl	%r12d, %ebx
	jne	.L88
.L70:
	leaq	.LC21(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	movl	%ebx, %r12d
	call	__printf_chk@PLT
.L55:
	movq	168(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L89
	addq	$184, %rsp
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
.L87:
	.cfi_restore_state
	leaq	.LC20(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	jmp	.L55
.L61:
	leaq	.LC0(%rip), %rdi
	call	perror@PLT
	movl	$1, %edi
	call	exit@PLT
.L89:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE34:
	.size	calibrate, .-calibrate
	.section	.rodata.str1.1
.LC23:
	.string	"\nSink = %lu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB36:
	.cfi_startproc
	endbr64
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movsd	.LC14(%rip), %xmm0
	call	calibrate
	movl	%eax, %edi
	call	run_serial
	movsd	.LC22(%rip), %xmm0
	call	calibrate
	movl	%eax, %edi
	call	run_serial
	movq	sink(%rip), %rdx
	leaq	.LC23(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	call	__printf_chk@PLT
	xorl	%eax, %eax
	addq	$8, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE36:
	.size	main, .-main
	.local	sink
	.comm	sink,8,8
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC1:
	.long	0
	.long	1104006501
	.align 8
.LC5:
	.long	0
	.long	1073741824
	.align 8
.LC12:
	.long	0
	.long	1091719040
	.align 8
.LC13:
	.long	0
	.long	1072693248
	.align 8
.LC14:
	.long	0
	.long	1071644672
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC18:
	.long	-1
	.long	2147483647
	.long	0
	.long	0
	.section	.rodata.cst8
	.align 8
.LC19:
	.long	-1717986918
	.long	1068079513
	.align 8
.LC22:
	.long	-1717986918
	.long	1069128089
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
