34-	shrq	$27, %rax
35-	xorq	%rdx, %rax
36-	imulq	%r10, %rax
37-	movq	%rax, %rdx
38-	shrq	$31, %rdx
39-	xorq	%rdx, %rax
40-	movq	%rax, -8(%rdi)
41-	cmpq	%rdi, %rsi
42-	jne	.L2
43-	movabsq	$1469598103934665603, %rax
44-	testl	%r8d, %r8d
45-	jle	.L1
46:	movabsq	$1099511628211, %rdi
47-	xorl	%r10d, %r10d
48-	.p2align 4,,10
49-	.p2align 3
50-.L5:
51-	movq	%r9, %rdx
52-	.p2align 4,,10
53-	.p2align 3
54-.L4:
55-	movzbl	(%rdx), %ecx
56-	addq	$1, %rdx
57-	xorq	%rcx, %rax
58-	imulq	%rdi, %rax
