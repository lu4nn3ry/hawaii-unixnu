.text


.globl  aesni_cbc_sha256_enc
.type   aesni_cbc_sha256_enc,@function
.align  16
aesni_cbc_sha256_enc:
.cfi_startproc
        leaq    OPENSSL_ia32cap_P(%rip),%r11
        movl    $1,%eax
        cmpq    $0,%rdi
        je      .Lprobe
        movl    0(%r11),%eax
        movq    4(%r11),%r10
        btq     $61,%r10
        jc      aesni_cbc_sha256_enc_shaext
        movq    %r10,%r11
        shrq    $32,%r11

        testl   $2048,%r10d
        jnz     aesni_cbc_sha256_enc_xop
        andl    $296,%r11d
        cmpl    $296,%r11d
        je      aesni_cbc_sha256_enc_avx2
        andl    $268435456,%r10d
        jnz     aesni_cbc_sha256_enc_avx
        ud2
        xorl    %eax,%eax
        cmpq    $0,%rdi
        je      .Lprobe
        ud2
.Lprobe:
        .byte   0xf3,0xc3
.cfi_endproc
.size   aesni_cbc_sha256_enc,.-aesni_cbc_sha256_enc

.section        .rodata
.align  64
.type   K256,@object
K256:
.long   0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5
.long   0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5
.long   0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5
.long   0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5
.long   0xd807aa98,0x12835b01,0x243185be,0x550c7dc3
.long   0xd807aa98,0x12835b01,0x243185be,0x550c7dc3
.long   0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174
.long   0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174
.long   0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc
.long   0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc
.long   0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da
.long   0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da
.long   0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7
.long   0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7
.long   0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967
.long   0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967
.long   0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13
.long   0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13
.long   0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85
.long   0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85
.long   0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3
.long   0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3
.long   0xd192e819,0xd6990624,0xf40e3585,0x106aa070
.long   0xd192e819,0xd6990624,0xf40e3585,0x106aa070
.long   0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5
.long   0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5
.long   0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3
.long   0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3
.long   0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208
.long   0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208
.long   0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
.long   0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2

.long   0x00010203,0x04050607,0x08090a0b,0x0c0d0e0f
.long   0x00010203,0x04050607,0x08090a0b,0x0c0d0e0f
.long   0,0,0,0,   0,0,0,0,   -1,-1,-1,-1
.long   0,0,0,0,   0,0,0,0
.byte   65,69,83,78,73,45,67,66,67,43,83,72,65,50,53,54,32,115,116,105,116,99,104,32,102,111,114,32,120,56,54,95,54,52,44,32,67,82,89,80,84,79,71,65,77,83,32,98,121,32,60,97,112,112,114,111,64,111,112,101,110,115,115,108,46,111,114,103,62,0
.align  64
.previous
.type   aesni_cbc_sha256_enc_xop,@function
.align  64
aesni_cbc_sha256_enc_xop:
.cfi_startproc
.Lxop_shortcut:
        movq    8(%rsp),%r10
        movq    %rsp,%rax
.cfi_def_cfa_register   %rax
        pushq   %rbx
.cfi_offset     %rbx,-16
        pushq   %rbp
.cfi_offset     %rbp,-24
        pushq   %r12
.cfi_offset     %r12,-32
        pushq   %r13
.cfi_offset     %r13,-40
        pushq   %r14
.cfi_offset     %r14,-48
        pushq   %r15
.cfi_offset     %r15,-56
        subq    $128,%rsp
        andq    $-64,%rsp

        shlq    $6,%rdx
        subq    %rdi,%rsi
        subq    %rdi,%r10
        addq    %rdi,%rdx


        movq    %rsi,64+8(%rsp)
        movq    %rdx,64+16(%rsp)

        movq    %r8,64+32(%rsp)
        movq    %r9,64+40(%rsp)
        movq    %r10,64+48(%rsp)
        movq    %rax,120(%rsp)
.cfi_escape     0x0f,0x06,0x77,0xf8,0x00,0x06,0x23,0x08
.Lprologue_xop:
        vzeroall

        movq    %rdi,%r12
        leaq    128(%rcx),%rdi
        leaq    K256+544(%rip),%r13
        movl    240-128(%rdi),%r14d
        movq    %r9,%r15
        movq    %r10,%rsi
        vmovdqu (%r8),%xmm8
        subq    $9,%r14

        movl    0(%r15),%eax
        movl    4(%r15),%ebx
        movl    8(%r15),%ecx
        movl    12(%r15),%edx
        movl    16(%r15),%r8d
        movl    20(%r15),%r9d
        movl    24(%r15),%r10d
        movl    28(%r15),%r11d

        vmovdqa 0(%r13,%r14,8),%xmm14
        vmovdqa 16(%r13,%r14,8),%xmm13
        vmovdqa 32(%r13,%r14,8),%xmm12
        vmovdqu 0-128(%rdi),%xmm10
        jmp     .Lloop_xop
.align  16
.Lloop_xop:
        vmovdqa K256+512(%rip),%xmm7
        vmovdqu 0(%rsi,%r12,1),%xmm0
        vmovdqu 16(%rsi,%r12,1),%xmm1
        vmovdqu 32(%rsi,%r12,1),%xmm2
        vmovdqu 48(%rsi,%r12,1),%xmm3
        vpshufb %xmm7,%xmm0,%xmm0
        leaq    K256(%rip),%rbp
        vpshufb %xmm7,%xmm1,%xmm1
        vpshufb %xmm7,%xmm2,%xmm2
        vpaddd  0(%rbp),%xmm0,%xmm4
        vpshufb %xmm7,%xmm3,%xmm3
        vpaddd  32(%rbp),%xmm1,%xmm5
        vpaddd  64(%rbp),%xmm2,%xmm6
        vpaddd  96(%rbp),%xmm3,%xmm7
        vmovdqa %xmm4,0(%rsp)
        movl    %eax,%r14d
        vmovdqa %xmm5,16(%rsp)
        movl    %ebx,%esi
        vmovdqa %xmm6,32(%rsp)
        xorl    %ecx,%esi
        vmovdqa %xmm7,48(%rsp)
        movl    %r8d,%r13d
        jmp     .Lxop_00_47

.align  16
.Lxop_00_47:
        subq    $-32*4,%rbp
        vmovdqu (%r12),%xmm9
        movq    %r12,64+0(%rsp)
        vpalignr        $4,%xmm0,%xmm1,%xmm4
        rorl    $14,%r13d
        movl    %r14d,%eax
        vpalignr        $4,%xmm2,%xmm3,%xmm7
        movl    %r9d,%r12d
        xorl    %r8d,%r13d
.byte   143,232,120,194,236,14
        rorl    $9,%r14d
        xorl    %r10d,%r12d
        vpsrld  $3,%xmm4,%xmm4
        rorl    $5,%r13d
        xorl    %eax,%r14d
        vpaddd  %xmm7,%xmm0,%xmm0
        andl    %r8d,%r12d
        vpxor   %xmm10,%xmm9,%xmm9
        vmovdqu 16-128(%rdi),%xmm10
        xorl    %r8d,%r13d
        addl    0(%rsp),%r11d
        movl    %eax,%r15d
.byte   143,232,120,194,245,11
        rorl    $11,%r14d
        xorl    %r10d,%r12d
        vpxor   %xmm5,%xmm4,%xmm4
        xorl    %ebx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r11d
        andl    %r15d,%esi
.byte   143,232,120,194,251,13
        xorl    %eax,%r14d
        addl    %r13d,%r11d
        vpxor   %xmm6,%xmm4,%xmm4
        xorl    %ebx,%esi
        addl    %r11d,%edx
        vpsrld  $10,%xmm3,%xmm6
        rorl    $2,%r14d
        addl    %esi,%r11d
        vpaddd  %xmm4,%xmm0,%xmm0
        movl    %edx,%r13d
        addl    %r11d,%r14d
.byte   143,232,120,194,239,2
        rorl    $14,%r13d
        movl    %r14d,%r11d
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        rorl    $9,%r14d
        xorl    %r9d,%r12d
        vpxor   %xmm5,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vpxor   %xmm8,%xmm9,%xmm9
        xorl    %edx,%r13d
        vpsrldq $8,%xmm7,%xmm7
        addl    4(%rsp),%r10d
        movl    %r11d,%esi
        rorl    $11,%r14d
        xorl    %r9d,%r12d
        vpaddd  %xmm7,%xmm0,%xmm0
        xorl    %eax,%esi
        rorl    $6,%r13d
        addl    %r12d,%r10d
        andl    %esi,%r15d
.byte   143,232,120,194,248,13
        xorl    %r11d,%r14d
        addl    %r13d,%r10d
        vpsrld  $10,%xmm0,%xmm6
        xorl    %eax,%r15d
        addl    %r10d,%ecx
.byte   143,232,120,194,239,2
        rorl    $2,%r14d
        addl    %r15d,%r10d
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %ecx,%r13d
        addl    %r10d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r10d
        vpxor   %xmm5,%xmm7,%xmm7
        movl    %edx,%r12d
        xorl    %ecx,%r13d
        rorl    $9,%r14d
        xorl    %r8d,%r12d
        vpslldq $8,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %r10d,%r14d
        andl    %ecx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 32-128(%rdi),%xmm10
        xorl    %ecx,%r13d
        vpaddd  %xmm7,%xmm0,%xmm0
        addl    8(%rsp),%r9d
        movl    %r10d,%r15d
        rorl    $11,%r14d
        xorl    %r8d,%r12d
        vpaddd  0(%rbp),%xmm0,%xmm6
        xorl    %r11d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r9d
        andl    %r15d,%esi
        xorl    %r10d,%r14d
        addl    %r13d,%r9d
        xorl    %r11d,%esi
        addl    %r9d,%ebx
        rorl    $2,%r14d
        addl    %esi,%r9d
        movl    %ebx,%r13d
        addl    %r9d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r9d
        movl    %ecx,%r12d
        xorl    %ebx,%r13d
        rorl    $9,%r14d
        xorl    %edx,%r12d
        rorl    $5,%r13d
        xorl    %r9d,%r14d
        andl    %ebx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 48-128(%rdi),%xmm10
        xorl    %ebx,%r13d
        addl    12(%rsp),%r8d
        movl    %r9d,%esi
        rorl    $11,%r14d
        xorl    %edx,%r12d
        xorl    %r10d,%esi
        rorl    $6,%r13d
        addl    %r12d,%r8d
        andl    %esi,%r15d
        xorl    %r9d,%r14d
        addl    %r13d,%r8d
        xorl    %r10d,%r15d
        addl    %r8d,%eax
        rorl    $2,%r14d
        addl    %r15d,%r8d
        movl    %eax,%r13d
        addl    %r8d,%r14d
        vmovdqa %xmm6,0(%rsp)
        vpalignr        $4,%xmm1,%xmm2,%xmm4
        rorl    $14,%r13d
        movl    %r14d,%r8d
        vpalignr        $4,%xmm3,%xmm0,%xmm7
        movl    %ebx,%r12d
        xorl    %eax,%r13d
.byte   143,232,120,194,236,14
        rorl    $9,%r14d
        xorl    %ecx,%r12d
        vpsrld  $3,%xmm4,%xmm4
        rorl    $5,%r13d
        xorl    %r8d,%r14d
        vpaddd  %xmm7,%xmm1,%xmm1
        andl    %eax,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 64-128(%rdi),%xmm10
        xorl    %eax,%r13d
        addl    16(%rsp),%edx
        movl    %r8d,%r15d
.byte   143,232,120,194,245,11
        rorl    $11,%r14d
        xorl    %ecx,%r12d
        vpxor   %xmm5,%xmm4,%xmm4
        xorl    %r9d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%edx
        andl    %r15d,%esi
.byte   143,232,120,194,248,13
        xorl    %r8d,%r14d
        addl    %r13d,%edx
        vpxor   %xmm6,%xmm4,%xmm4
        xorl    %r9d,%esi
        addl    %edx,%r11d
        vpsrld  $10,%xmm0,%xmm6
        rorl    $2,%r14d
        addl    %esi,%edx
        vpaddd  %xmm4,%xmm1,%xmm1
        movl    %r11d,%r13d
        addl    %edx,%r14d
.byte   143,232,120,194,239,2
        rorl    $14,%r13d
        movl    %r14d,%edx
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %eax,%r12d
        xorl    %r11d,%r13d
        rorl    $9,%r14d
        xorl    %ebx,%r12d
        vpxor   %xmm5,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %edx,%r14d
        andl    %r11d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 80-128(%rdi),%xmm10
        xorl    %r11d,%r13d
        vpsrldq $8,%xmm7,%xmm7
        addl    20(%rsp),%ecx
        movl    %edx,%esi
        rorl    $11,%r14d
        xorl    %ebx,%r12d
        vpaddd  %xmm7,%xmm1,%xmm1
        xorl    %r8d,%esi
        rorl    $6,%r13d
        addl    %r12d,%ecx
        andl    %esi,%r15d
.byte   143,232,120,194,249,13
        xorl    %edx,%r14d
        addl    %r13d,%ecx
        vpsrld  $10,%xmm1,%xmm6
        xorl    %r8d,%r15d
        addl    %ecx,%r10d
.byte   143,232,120,194,239,2
        rorl    $2,%r14d
        addl    %r15d,%ecx
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %r10d,%r13d
        addl    %ecx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%ecx
        vpxor   %xmm5,%xmm7,%xmm7
        movl    %r11d,%r12d
        xorl    %r10d,%r13d
        rorl    $9,%r14d
        xorl    %eax,%r12d
        vpslldq $8,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %ecx,%r14d
        andl    %r10d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 96-128(%rdi),%xmm10
        xorl    %r10d,%r13d
        vpaddd  %xmm7,%xmm1,%xmm1
        addl    24(%rsp),%ebx
        movl    %ecx,%r15d
        rorl    $11,%r14d
        xorl    %eax,%r12d
        vpaddd  32(%rbp),%xmm1,%xmm6
        xorl    %edx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%ebx
        andl    %r15d,%esi
        xorl    %ecx,%r14d
        addl    %r13d,%ebx
        xorl    %edx,%esi
        addl    %ebx,%r9d
        rorl    $2,%r14d
        addl    %esi,%ebx
        movl    %r9d,%r13d
        addl    %ebx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%ebx
        movl    %r10d,%r12d
        xorl    %r9d,%r13d
        rorl    $9,%r14d
        xorl    %r11d,%r12d
        rorl    $5,%r13d
        xorl    %ebx,%r14d
        andl    %r9d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 112-128(%rdi),%xmm10
        xorl    %r9d,%r13d
        addl    28(%rsp),%eax
        movl    %ebx,%esi
        rorl    $11,%r14d
        xorl    %r11d,%r12d
        xorl    %ecx,%esi
        rorl    $6,%r13d
        addl    %r12d,%eax
        andl    %esi,%r15d
        xorl    %ebx,%r14d
        addl    %r13d,%eax
        xorl    %ecx,%r15d
        addl    %eax,%r8d
        rorl    $2,%r14d
        addl    %r15d,%eax
        movl    %r8d,%r13d
        addl    %eax,%r14d
        vmovdqa %xmm6,16(%rsp)
        vpalignr        $4,%xmm2,%xmm3,%xmm4
        rorl    $14,%r13d
        movl    %r14d,%eax
        vpalignr        $4,%xmm0,%xmm1,%xmm7
        movl    %r9d,%r12d
        xorl    %r8d,%r13d
.byte   143,232,120,194,236,14
        rorl    $9,%r14d
        xorl    %r10d,%r12d
        vpsrld  $3,%xmm4,%xmm4
        rorl    $5,%r13d
        xorl    %eax,%r14d
        vpaddd  %xmm7,%xmm2,%xmm2
        andl    %r8d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 128-128(%rdi),%xmm10
        xorl    %r8d,%r13d
        addl    32(%rsp),%r11d
        movl    %eax,%r15d
.byte   143,232,120,194,245,11
        rorl    $11,%r14d
        xorl    %r10d,%r12d
        vpxor   %xmm5,%xmm4,%xmm4
        xorl    %ebx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r11d
        andl    %r15d,%esi
.byte   143,232,120,194,249,13
        xorl    %eax,%r14d
        addl    %r13d,%r11d
        vpxor   %xmm6,%xmm4,%xmm4
        xorl    %ebx,%esi
        addl    %r11d,%edx
        vpsrld  $10,%xmm1,%xmm6
        rorl    $2,%r14d
        addl    %esi,%r11d
        vpaddd  %xmm4,%xmm2,%xmm2
        movl    %edx,%r13d
        addl    %r11d,%r14d
.byte   143,232,120,194,239,2
        rorl    $14,%r13d
        movl    %r14d,%r11d
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        rorl    $9,%r14d
        xorl    %r9d,%r12d
        vpxor   %xmm5,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %edx,%r13d
        vpsrldq $8,%xmm7,%xmm7
        addl    36(%rsp),%r10d
        movl    %r11d,%esi
        rorl    $11,%r14d
        xorl    %r9d,%r12d
        vpaddd  %xmm7,%xmm2,%xmm2
        xorl    %eax,%esi
        rorl    $6,%r13d
        addl    %r12d,%r10d
        andl    %esi,%r15d
.byte   143,232,120,194,250,13
        xorl    %r11d,%r14d
        addl    %r13d,%r10d
        vpsrld  $10,%xmm2,%xmm6
        xorl    %eax,%r15d
        addl    %r10d,%ecx
.byte   143,232,120,194,239,2
        rorl    $2,%r14d
        addl    %r15d,%r10d
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %ecx,%r13d
        addl    %r10d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r10d
        vpxor   %xmm5,%xmm7,%xmm7
        movl    %edx,%r12d
        xorl    %ecx,%r13d
        rorl    $9,%r14d
        xorl    %r8d,%r12d
        vpslldq $8,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %r10d,%r14d
        andl    %ecx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 160-128(%rdi),%xmm10
        xorl    %ecx,%r13d
        vpaddd  %xmm7,%xmm2,%xmm2
        addl    40(%rsp),%r9d
        movl    %r10d,%r15d
        rorl    $11,%r14d
        xorl    %r8d,%r12d
        vpaddd  64(%rbp),%xmm2,%xmm6
        xorl    %r11d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r9d
        andl    %r15d,%esi
        xorl    %r10d,%r14d
        addl    %r13d,%r9d
        xorl    %r11d,%esi
        addl    %r9d,%ebx
        rorl    $2,%r14d
        addl    %esi,%r9d
        movl    %ebx,%r13d
        addl    %r9d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r9d
        movl    %ecx,%r12d
        xorl    %ebx,%r13d
        rorl    $9,%r14d
        xorl    %edx,%r12d
        rorl    $5,%r13d
        xorl    %r9d,%r14d
        andl    %ebx,%r12d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 176-128(%rdi),%xmm10
        xorl    %ebx,%r13d
        addl    44(%rsp),%r8d
        movl    %r9d,%esi
        rorl    $11,%r14d
        xorl    %edx,%r12d
        xorl    %r10d,%esi
        rorl    $6,%r13d
        addl    %r12d,%r8d
        andl    %esi,%r15d
        xorl    %r9d,%r14d
        addl    %r13d,%r8d
        xorl    %r10d,%r15d
        addl    %r8d,%eax
        rorl    $2,%r14d
        addl    %r15d,%r8d
        movl    %eax,%r13d
        addl    %r8d,%r14d
        vmovdqa %xmm6,32(%rsp)
        vpalignr        $4,%xmm3,%xmm0,%xmm4
        rorl    $14,%r13d
        movl    %r14d,%r8d
        vpalignr        $4,%xmm1,%xmm2,%xmm7
        movl    %ebx,%r12d
        xorl    %eax,%r13d
.byte   143,232,120,194,236,14
        rorl    $9,%r14d
        xorl    %ecx,%r12d
        vpsrld  $3,%xmm4,%xmm4
        rorl    $5,%r13d
        xorl    %r8d,%r14d
        vpaddd  %xmm7,%xmm3,%xmm3
        andl    %eax,%r12d
        vpand   %xmm12,%xmm11,%xmm8
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 192-128(%rdi),%xmm10
        xorl    %eax,%r13d
        addl    48(%rsp),%edx
        movl    %r8d,%r15d
.byte   143,232,120,194,245,11
        rorl    $11,%r14d
        xorl    %ecx,%r12d
        vpxor   %xmm5,%xmm4,%xmm4
        xorl    %r9d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%edx
        andl    %r15d,%esi
.byte   143,232,120,194,250,13
        xorl    %r8d,%r14d
        addl    %r13d,%edx
        vpxor   %xmm6,%xmm4,%xmm4
        xorl    %r9d,%esi
        addl    %edx,%r11d
        vpsrld  $10,%xmm2,%xmm6
        rorl    $2,%r14d
        addl    %esi,%edx
        vpaddd  %xmm4,%xmm3,%xmm3
        movl    %r11d,%r13d
        addl    %edx,%r14d
.byte   143,232,120,194,239,2
        rorl    $14,%r13d
        movl    %r14d,%edx
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %eax,%r12d
        xorl    %r11d,%r13d
        rorl    $9,%r14d
        xorl    %ebx,%r12d
        vpxor   %xmm5,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %edx,%r14d
        andl    %r11d,%r12d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 208-128(%rdi),%xmm10
        xorl    %r11d,%r13d
        vpsrldq $8,%xmm7,%xmm7
        addl    52(%rsp),%ecx
        movl    %edx,%esi
        rorl    $11,%r14d
        xorl    %ebx,%r12d
        vpaddd  %xmm7,%xmm3,%xmm3
        xorl    %r8d,%esi
        rorl    $6,%r13d
        addl    %r12d,%ecx
        andl    %esi,%r15d
.byte   143,232,120,194,251,13
        xorl    %edx,%r14d
        addl    %r13d,%ecx
        vpsrld  $10,%xmm3,%xmm6
        xorl    %r8d,%r15d
        addl    %ecx,%r10d
.byte   143,232,120,194,239,2
        rorl    $2,%r14d
        addl    %r15d,%ecx
        vpxor   %xmm6,%xmm7,%xmm7
        movl    %r10d,%r13d
        addl    %ecx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%ecx
        vpxor   %xmm5,%xmm7,%xmm7
        movl    %r11d,%r12d
        xorl    %r10d,%r13d
        rorl    $9,%r14d
        xorl    %eax,%r12d
        vpslldq $8,%xmm7,%xmm7
        rorl    $5,%r13d
        xorl    %ecx,%r14d
        andl    %r10d,%r12d
        vpand   %xmm13,%xmm11,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 224-128(%rdi),%xmm10
        xorl    %r10d,%r13d
        vpaddd  %xmm7,%xmm3,%xmm3
        addl    56(%rsp),%ebx
        movl    %ecx,%r15d
        rorl    $11,%r14d
        xorl    %eax,%r12d
        vpaddd  96(%rbp),%xmm3,%xmm6
        xorl    %edx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%ebx
        andl    %r15d,%esi
        xorl    %ecx,%r14d
        addl    %r13d,%ebx
        xorl    %edx,%esi
        addl    %ebx,%r9d
        rorl    $2,%r14d
        addl    %esi,%ebx
        movl    %r9d,%r13d
        addl    %ebx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%ebx
        movl    %r10d,%r12d
        xorl    %r9d,%r13d
        rorl    $9,%r14d
        xorl    %r11d,%r12d
        rorl    $5,%r13d
        xorl    %ebx,%r14d
        andl    %r9d,%r12d
        vpor    %xmm11,%xmm8,%xmm8
        vaesenclast     %xmm10,%xmm9,%xmm11
        vmovdqu 0-128(%rdi),%xmm10
        xorl    %r9d,%r13d
        addl    60(%rsp),%eax
        movl    %ebx,%esi
        rorl    $11,%r14d
        xorl    %r11d,%r12d
        xorl    %ecx,%esi
        rorl    $6,%r13d
        addl    %r12d,%eax
        andl    %esi,%r15d
        xorl    %ebx,%r14d
        addl    %r13d,%eax
        xorl    %ecx,%r15d
        addl    %eax,%r8d
        rorl    $2,%r14d
        addl    %r15d,%eax
        movl    %r8d,%r13d
        addl    %eax,%r14d
        vmovdqa %xmm6,48(%rsp)
        movq    64+0(%rsp),%r12
        vpand   %xmm14,%xmm11,%xmm11
        movq    64+8(%rsp),%r15
        vpor    %xmm11,%xmm8,%xmm8
        vmovdqu %xmm8,(%r15,%r12,1)
        leaq    16(%r12),%r12
        cmpb    $0,131(%rbp)
        jne     .Lxop_00_47
        vmovdqu (%r12),%xmm9
        movq    %r12,64+0(%rsp)
        rorl    $14,%r13d
        movl    %r14d,%eax
        movl    %r9d,%r12d
        xorl    %r8d,%r13d
        rorl    $9,%r14d
        xorl    %r10d,%r12d
        rorl    $5,%r13d
        xorl    %eax,%r14d
        andl    %r8d,%r12d
        vpxor   %xmm10,%xmm9,%xmm9
        vmovdqu 16-128(%rdi),%xmm10
        xorl    %r8d,%r13d
        addl    0(%rsp),%r11d
        movl    %eax,%r15d
        rorl    $11,%r14d
        xorl    %r10d,%r12d
        xorl    %ebx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r11d
        andl    %r15d,%esi
        xorl    %eax,%r14d
        addl    %r13d,%r11d
        xorl    %ebx,%esi
        addl    %r11d,%edx
        rorl    $2,%r14d
        addl    %esi,%r11d
        movl    %edx,%r13d
        addl    %r11d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r11d
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        rorl    $9,%r14d
        xorl    %r9d,%r12d
        rorl    $5,%r13d
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vpxor   %xmm8,%xmm9,%xmm9
        xorl    %edx,%r13d
        addl    4(%rsp),%r10d
        movl    %r11d,%esi
        rorl    $11,%r14d
        xorl    %r9d,%r12d
        xorl    %eax,%esi
        rorl    $6,%r13d
        addl    %r12d,%r10d
        andl    %esi,%r15d
        xorl    %r11d,%r14d
        addl    %r13d,%r10d
        xorl    %eax,%r15d
        addl    %r10d,%ecx
        rorl    $2,%r14d
        addl    %r15d,%r10d
        movl    %ecx,%r13d
        addl    %r10d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r10d
        movl    %edx,%r12d
        xorl    %ecx,%r13d
        rorl    $9,%r14d
        xorl    %r8d,%r12d
        rorl    $5,%r13d
        xorl    %r10d,%r14d
        andl    %ecx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 32-128(%rdi),%xmm10
        xorl    %ecx,%r13d
        addl    8(%rsp),%r9d
        movl    %r10d,%r15d
        rorl    $11,%r14d
        xorl    %r8d,%r12d
        xorl    %r11d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r9d
        andl    %r15d,%esi
        xorl    %r10d,%r14d
        addl    %r13d,%r9d
        xorl    %r11d,%esi
        addl    %r9d,%ebx
        rorl    $2,%r14d
        addl    %esi,%r9d
        movl    %ebx,%r13d
        addl    %r9d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r9d
        movl    %ecx,%r12d
        xorl    %ebx,%r13d
        rorl    $9,%r14d
        xorl    %edx,%r12d
        rorl    $5,%r13d
        xorl    %r9d,%r14d
        andl    %ebx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 48-128(%rdi),%xmm10
        xorl    %ebx,%r13d
        addl    12(%rsp),%r8d
        movl    %r9d,%esi
        rorl    $11,%r14d
        xorl    %edx,%r12d
        xorl    %r10d,%esi
        rorl    $6,%r13d
        addl    %r12d,%r8d
        andl    %esi,%r15d
        xorl    %r9d,%r14d
        addl    %r13d,%r8d
        xorl    %r10d,%r15d
        addl    %r8d,%eax
        rorl    $2,%r14d
        addl    %r15d,%r8d
        movl    %eax,%r13d
        addl    %r8d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r8d
        movl    %ebx,%r12d
        xorl    %eax,%r13d
        rorl    $9,%r14d
        xorl    %ecx,%r12d
        rorl    $5,%r13d
        xorl    %r8d,%r14d
        andl    %eax,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 64-128(%rdi),%xmm10
        xorl    %eax,%r13d
        addl    16(%rsp),%edx
        movl    %r8d,%r15d
        rorl    $11,%r14d
        xorl    %ecx,%r12d
        xorl    %r9d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%edx
        andl    %r15d,%esi
        xorl    %r8d,%r14d
        addl    %r13d,%edx
        xorl    %r9d,%esi
        addl    %edx,%r11d
        rorl    $2,%r14d
        addl    %esi,%edx
        movl    %r11d,%r13d
        addl    %edx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%edx
        movl    %eax,%r12d
        xorl    %r11d,%r13d
        rorl    $9,%r14d
        xorl    %ebx,%r12d
        rorl    $5,%r13d
        xorl    %edx,%r14d
        andl    %r11d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 80-128(%rdi),%xmm10
        xorl    %r11d,%r13d
        addl    20(%rsp),%ecx
        movl    %edx,%esi
        rorl    $11,%r14d
        xorl    %ebx,%r12d
        xorl    %r8d,%esi
        rorl    $6,%r13d
        addl    %r12d,%ecx
        andl    %esi,%r15d
        xorl    %edx,%r14d
        addl    %r13d,%ecx
        xorl    %r8d,%r15d
        addl    %ecx,%r10d
        rorl    $2,%r14d
        addl    %r15d,%ecx
        movl    %r10d,%r13d
        addl    %ecx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%ecx
        movl    %r11d,%r12d
        xorl    %r10d,%r13d
        rorl    $9,%r14d
        xorl    %eax,%r12d
        rorl    $5,%r13d
        xorl    %ecx,%r14d
        andl    %r10d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 96-128(%rdi),%xmm10
        xorl    %r10d,%r13d
        addl    24(%rsp),%ebx
        movl    %ecx,%r15d
        rorl    $11,%r14d
        xorl    %eax,%r12d
        xorl    %edx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%ebx
        andl    %r15d,%esi
        xorl    %ecx,%r14d
        addl    %r13d,%ebx
        xorl    %edx,%esi
        addl    %ebx,%r9d
        rorl    $2,%r14d
        addl    %esi,%ebx
        movl    %r9d,%r13d
        addl    %ebx,%r14d
        rorl    $14,%r13d
        movl    %r14d,%ebx
        movl    %r10d,%r12d
        xorl    %r9d,%r13d
        rorl    $9,%r14d
        xorl    %r11d,%r12d
        rorl    $5,%r13d
        xorl    %ebx,%r14d
        andl    %r9d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 112-128(%rdi),%xmm10
        xorl    %r9d,%r13d
        addl    28(%rsp),%eax
        movl    %ebx,%esi
        rorl    $11,%r14d
        xorl    %r11d,%r12d
        xorl    %ecx,%esi
        rorl    $6,%r13d
        addl    %r12d,%eax
        andl    %esi,%r15d
        xorl    %ebx,%r14d
        addl    %r13d,%eax
        xorl    %ecx,%r15d
        addl    %eax,%r8d
        rorl    $2,%r14d
        addl    %r15d,%eax
        movl    %r8d,%r13d
        addl    %eax,%r14d
        rorl    $14,%r13d
        movl    %r14d,%eax
        movl    %r9d,%r12d
        xorl    %r8d,%r13d
        rorl    $9,%r14d
        xorl    %r10d,%r12d
        rorl    $5,%r13d
        xorl    %eax,%r14d
        andl    %r8d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 128-128(%rdi),%xmm10
        xorl    %r8d,%r13d
        addl    32(%rsp),%r11d
        movl    %eax,%r15d
        rorl    $11,%r14d
        xorl    %r10d,%r12d
        xorl    %ebx,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r11d
        andl    %r15d,%esi
        xorl    %eax,%r14d
        addl    %r13d,%r11d
        xorl    %ebx,%esi
        addl    %r11d,%edx
        rorl    $2,%r14d
        addl    %esi,%r11d
        movl    %edx,%r13d
        addl    %r11d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r11d
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        rorl    $9,%r14d
        xorl    %r9d,%r12d
        rorl    $5,%r13d
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %edx,%r13d
        addl    36(%rsp),%r10d
        movl    %r11d,%esi
        rorl    $11,%r14d
        xorl    %r9d,%r12d
        xorl    %eax,%esi
        rorl    $6,%r13d
        addl    %r12d,%r10d
        andl    %esi,%r15d
        xorl    %r11d,%r14d
        addl    %r13d,%r10d
        xorl    %eax,%r15d
        addl    %r10d,%ecx
        rorl    $2,%r14d
        addl    %r15d,%r10d
        movl    %ecx,%r13d
        addl    %r10d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r10d
        movl    %edx,%r12d
        xorl    %ecx,%r13d
        rorl    $9,%r14d
        xorl    %r8d,%r12d
        rorl    $5,%r13d
        xorl    %r10d,%r14d
        andl    %ecx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 160-128(%rdi),%xmm10
        xorl    %ecx,%r13d
        addl    40(%rsp),%r9d
        movl    %r10d,%r15d
        rorl    $11,%r14d
        xorl    %r8d,%r12d
        xorl    %r11d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%r9d
        andl    %r15d,%esi
        xorl    %r10d,%r14d
        addl    %r13d,%r9d
        xorl    %r11d,%esi
        addl    %r9d,%ebx
        rorl    $2,%r14d
        addl    %esi,%r9d
        movl    %ebx,%r13d
        addl    %r9d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r9d
        movl    %ecx,%r12d
        xorl    %ebx,%r13d
        rorl    $9,%r14d
        xorl    %edx,%r12d
        rorl    $5,%r13d
        xorl    %r9d,%r14d
        andl    %ebx,%r12d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 176-128(%rdi),%xmm10
        xorl    %ebx,%r13d
        addl    44(%rsp),%r8d
        movl    %r9d,%esi
        rorl    $11,%r14d
        xorl    %edx,%r12d
        xorl    %r10d,%esi
        rorl    $6,%r13d
        addl    %r12d,%r8d
        andl    %esi,%r15d
        xorl    %r9d,%r14d
        addl    %r13d,%r8d
        xorl    %r10d,%r15d
        addl    %r8d,%eax
        rorl    $2,%r14d
        addl    %r15d,%r8d
        movl    %eax,%r13d
        addl    %r8d,%r14d
        rorl    $14,%r13d
        movl    %r14d,%r8d
        movl    %ebx,%r12d
        xorl    %eax,%r13d
        rorl    $9,%r14d
        xorl    %ecx,%r12d
        rorl    $5,%r13d
        xorl    %r8d,%r14d
        andl    %eax,%r12d
        vpand   %xmm12,%xmm11,%xmm8
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 192-128(%rdi),%xmm10
        xorl    %eax,%r13d
        addl    48(%rsp),%edx
        movl    %r8d,%r15d
        rorl    $11,%r14d
        xorl    %ecx,%r12d
        xorl    %r9d,%r15d
        rorl    $6,%r13d
        addl    %r12d,%edx
        andl    %r15d,%esi
        xorl    %r8d,%r14d
        addl    %r13d,%edx
        xorl    %r9d,%esi
        addl    %edx,%r11d
        rorl    $2,%r14d
        addl    %esi,%edx
        movl    %r11d,%r13d
        addl    %edx,%r14d
        rorl    $14, ÃU‹ìjÿhXd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒMüÿ‹ÿpVè³  ‹jZèùXÿÿ‹Môd‰    Y^ÉÃU‹ìjÿh¸Xd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü èMûÿÿƒMüÿ‰uğƒMüÿ‹Î‹ÿpVèQ  ‹jZè—Xÿÿ‹Môd‰    Y^ÉÃj4¸ãXèSç ‹ù‰}ì3Û‰}àjY‰‰_è(Xÿÿ‰ ‰@‰@fÇ@‰ÇEü   SSh d ÿ¤Ğ‹ğ…ö„B  3ÉjZ÷âÁ÷ÙÈQè	Õ Y‹ØVSh d ‰]àÿ¤Ğ…À„  EäPh€d SÿXÒ‹ğƒÄ…ö„ï   ‹Ş3ÒKf‹ƒÃf;Âuõ+ÙÑût‹ú·~PÿHÒf‰~GY;ûrë‹}ìhHd VÿÑYY…Àtƒ} „€   ÿuEĞëphdd VÿÑYY…Àtƒ} t`ÿuEÈëPEèPh„d VÿXÒ‹ØƒÄ…Ût?EèPh„d j ÿXÒ‹ğƒÄ…öt%SÿÔÑYV‰EÜÿÔÑ‰EØEØYPEÀP‹Ïèº  EäPh€d j ÿXÒ‹ğƒÄ…ö…ÿÿÿ‹]àSè¨Ó YƒMüÿ‹ÇèŠå Â U‹ìƒìSVW‹}‹Ù‹G€x tB‹‹p‹ÎÿtÒ‹ÏÿÖ„Àt-‹w<EôÆ  ‹ËVPè™  V‹uüVèé  „Àu‹3;3t°ë2À_^[ÉÂ U‹ìjÿhYd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿè  ‹Môd‰    YÉÃh<  ¸'[èEå ‹ù‰½<şÿÿ‰½şÿÿ3Û‰½Øıÿÿ‰ìıÿÿ‰‰_‰_‰]ü‰_3À@‰…èıÿÿˆEüG‰…şÿÿ‰jXˆEüG‰…Dşÿÿ‰ÆEüwˆ_‰µşÿÿjY‰‰^èUÿÿ3ÉA‰ ‰@‰@ˆHˆH‰ÆEüO$ÿĞÆEü… şÿÿPhˆd ÿlÒ…À…  şÿÿèkøÿÿÆEüj,Y‰ şÿÿ‰$şÿÿè-Uÿÿ3ÉA‰ ‰@‰@ˆHˆH‰… şÿÿÆEü	şÿÿQ‰@şÿÿSé.  ‹…şÿÿ•LşÿÿRP‹‹q(‹ÎÿtÒÿÖ…Lşÿÿh¬K PÿÑYY…À…à  …hÿÿÿP…ÄıÿÿPşÿÿèİ  ‹µÌıÿÿ…hÿÿÿPVè$  „Àu‹µşÿÿ;µşÿÿtT‹F‰…8şÿÿ…ÀtG‹ğjZNf‹òf;Ãuö+ñ3ÉÑşF‹Æ÷âÁ÷ÙÈQètÑ Yÿµ8şÿÿ‰…HşÿÿVPÿLÒƒÄé\  …LşÿÿPM”èLOÿÿÆEü
E”P…¸ıÿÿP şÿÿè~  ‹µÀıÿÿ€~ uFPE”PèE  „À°tŠÃ„Àu‹µ şÿÿÆEü	M”èĞNÿÿ;µ şÿÿuK…LşÿÿPxÿÿÿèáNÿÿÆEü‰]ÆEü…xÿÿÿP…ĞıÿÿP şÿÿè  ‹µĞıÿÿÆEü	xÿÿÿè}Nÿÿj
j E¬Pÿv(ÿĞÑƒÄLşÿÿQj_f‹Ïf;Ãuö+ÊU¬Ñùzf‹ƒÂf;Ãuõ+×yÑú3ÉújZ‹Ç÷âÁ÷ÙÈQèFĞ YLşÿÿ‰…HşÿÿQWPÿLÒƒÄhèK WÿµHşÿÿÿ\ÒƒÄE¬PWÿµHşÿÿÿ\Ò‹½<şÿÿƒÄÿF(‹µşÿÿjHèŠÏ Y‰…şÿÿÆEüjYQÿµHşÿÿ‹ÈVèñWÿÿ‹ğ‰µ8şÿÿÆEü	ƒ~ u‹j‹0‹ÎÿtÒ‹8şÿÿÿÖ‹ó‰µ(şÿÿF‰…,şÿÿ…ötğÿ ë‰…,şÿÿÆEü…ötX…(şÿÿ‹ÏPè‰  ‹…Hşÿÿ…ÀtQ‰…øıÿÿ‹…,şÿÿ‰µüıÿÿğÿ ÆEü…øıÿÿP…àıÿÿPOèE  ÆEüüıÿÿè Lÿÿë‹…Hşÿÿ…ÀtPèåÎ YÆEü	(şÿÿèŞKÿÿ‹@şÿÿ•şÿÿAR‰@şÿÿQ‹… şÿÿP‹0‹N0ÿtÒÿV0= zˆ…²üÿÿ‹… şÿÿP‹‹q‹ÎÿtÒÿÖ3ÉAèº\ÿÿ‰…@şÿÿ…Àtğÿ@ÆEü…@şÿÿwP‹Îè®KÿÿÆEü	@şÿÿèYKÿÿƒ> tdV‹Ïè  jèpÎ Ç$4L ‹ğjVÿLÒ‹GƒÄ‰µ4şÿÿ‰…8şÿÿ…Àtğÿ@ÆEü…4şÿÿP…àıÿÿPOè5  ÆEü	8şÿÿèğJÿÿ3Éè\ÿÿ‰…@şÿÿ…Àtğÿ@ÆEü…@şÿÿwP‹ÎèKÿÿÆEü	@şÿÿè·Jÿÿƒ> tdV‹Ïèë
  jèÎÍ Ç$PL ‹ğjVÿLÒ‹GƒÄ‰µ4şÿÿ‰…8şÿÿ…Àtğÿ@ÆEü…4şÿÿP…àıÿÿPOè“  ÆEü	8şÿÿèNJÿÿj8èÍ Y‰…şÿÿÆEü‹ÈèäAÿÿ‰…8şÿÿÆEü	‰…Hşÿÿ…Àtğÿ@ÆEü‹O;Ot‰ƒG‰Hşÿÿë…HşÿÿPQ‹Ïè'  ÆEü	HşÿÿèåIÿÿjè	Í Ç$|L ‹ğjVÿLÒ‹…8şÿÿƒÄ‰µşÿÿ‰…şÿÿ…Àtğÿ@ÆEü…şÿÿP…àıÿÿPOèË  ÆEü	şÿÿè†Iÿÿ‹G‹Ë¾  …Àt‹H<Î‹W‹Ã…Òt‹B<ÆPQğıÿÿè÷ÿÿÆEü ‹‹w‰…8şÿÿ;Æt‹øWè  ƒÇ;şuó‹½<şÿÿSShìK ÿ¤Ğ‹ğ…ö„ğ   3ÉjZ÷âÁ÷ÙÈQè0Ì YVPhìK ‰…@şÿÿÿ¤Ğ…À„´   ;Æƒ¬   ‹…@şÿÿ‹ğj"Z·f;Êtj'Zf;Êu3p‹ÎQf‹ƒÁf;Ãuõ+ÊÑùj"Z·DNşf;Âtj'Zf;Âu3Àf‰DNş…8şÿÿ‰µ8şÿÿP…ÜıÿÿPOèl  ‹…äıÿÿ€x uÿpVÿTÒY…À°YyŠÃ„Àt‹…äıÿÿë‹…şÿÿ‹ ;Gt	‹@‰…ìıÿÿÿµ@şÿÿè!Ë Y‹G+Áø…À„S  ÿ7_‹Ëèì  ‹G3É+AÁø;Á†4  ‹ÿ3‹4ˆğıÿÿ‰µHşÿÿè@÷ÿÿ„Àu<Vğıÿÿè0÷ÿÿ„Àt,‰µ@şÿÿ…ötğÿFÆEü!…@şÿÿP‹ËèôGÿÿÆEü @şÿÿëmÿ3ğıÿÿèóöÿÿVğıÿÿŠØèåöÿÿ:Ø…™  ‹ìıÿÿ‹G;Ã”Á;ó”Â;Ãt=;óuA‰µ(şÿÿ…ötğÿFj"XˆEü…(şÿÿ_P‹Ëè…GÿÿÆEü (şÿÿè0GÿÿéH  :Ê…=  ‹x‹‹pD‹ÎÿtÒ‹ÏÿÖ‹½Hşÿÿ‹Ø…Û•…3şÿÿ‹‹‹pD‹ÎÿtÒ‹ÏÿÖ…À•À…Ûu;„ÀtC‹…Hşÿÿ‰…,şÿÿğÿ@ÆEü#…,şÿÿ‹Dşÿÿ‹ËPèûFÿÿÆEü ,şÿÿé  8…3şÿÿ…œ  ‹…Dşÿÿ‹Hşÿÿ‹8ŠO„Ét7€{ u1‰üıÿÿğÿCÆEü$…üıÿÿ‹Dşÿÿ‹ËPè£FÿÿÆEü üıÿÿé«   :K…U  ‹•şÿÿ;:”À;”Á;:t2;u6‰şÿÿğÿCÆEü%…şÿÿ‹Dşÿÿ‹ËPèQFÿÿÆEü şÿÿë\:Á…ù   ‹‹p‹ÎÿtÒ‹ÏÿÖ‹ø‹‹p‹ÎÿtÒ‹ËÿÖ;øs<‰şÿÿğÿCÆEü&…şÿÿ‹Dşÿÿ‹ËPèóEÿÿÆEü şÿÿèEÿÿ‹½<şÿÿé°   ‹…Dşÿÿ‹8‹‹p‹ÎÿtÒ‹ÏÿÖ‹ø‹‹p‹ÎÿtÒ‹ËÿÖ;øue‹…Dşÿÿ‹8‹‹p‹ÎÿtÒ‹ÏÿÖ„ÀtH‹‹p‹ÎÿtÒ‹ËÿÖ„Àu3‰8şÿÿğÿCj'XˆEü…8şÿÿ‹Dşÿÿ‹ËPèSEÿÿÆEü 8şÿÿé[ÿÿÿ‹½<şÿÿ‹Dşÿÿë‹½<şÿÿ‹Øë_‹G‹èıÿÿ+AÁø‰èıÿÿ;È‚ÌüÿÿÆEü	…ğıÿÿ‰…şÿÿÆEü	‹Èè´  ÆEü‹… şÿÿÿp… şÿÿP‹Èè\
  ‹ şÿÿj,ZèÈJÿÿÆEü+şÿÿèMíÿÿÆEü…şÿÿ‰…şÿÿÆEü‹şÿÿÿq‹ÈPèD  ‹şÿÿjZè†JÿÿƒMüÿ‹Çè/Ù Ã‹ÈèëÿÿÌj0¸X[è<Ù ‹E‹8‹‹p‹ÎÿtÒ‹ÏÿÖ‹‰Eğ‹q‹ÎÿtÒ‹ÏÿÖ‹ğèG´ ‹ØMÈSÿĞƒeü ‹K$‹Eğ‰Eä‰uè‰}ì;K(t‰‹Eè‰A‹Eì‰AƒC$ëEäPQK èûÄ ‹C0Š@„ÀtEä‹ËPè;´ ƒMüÿMÈÿĞèhØ Â U‹ìjÿh{[d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒMüÿ‹ÿpVè‘
  ‹jZè„Iÿÿ‹Môd‰    Y^ÉÃU‹ìjÿh[d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒMüÿ‹ÿpVèÄ  ‹j,Zè4Iÿÿ‹Môd‰    Y^ÉÃU‹ìjÿhÁ[d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèµCÿÿ‹Môd‰    YÉÃU‹ìjÿhç[d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿƒÁèrBÿÿ‹Môd‰    YÉÃU‹ìjÿh\d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‰MğƒMüÿè8  ‹Môd‰    YÉÃU‹ìjÿh}\d¡    PQQSVW¡ 3ÅPEôd£    ‹ù‰}ìÇEü   ‹G‹0;ğtFÿvèÕÄ ‹FY€x t‹Fë
;pu‹ğ‹@€x tğ‹ğë‹ğ‹€y u‹‹ñ‹È€x tô;wuº‹w3Û+7Áş…öt*‹ƒeğ ‹˜ÆEüEğPƒÁè¿AÿÿÆEüMğèmAÿÿC;ŞrÖÆEüO$ÿ(ĞÆEü_‰]ğÆEü‹Ë‹ÿpSè‰  ‹jZè|GÿÿÆEüOè*AÿÿÆEüOèAÿÿÆEü OèAÿÿƒMüÿ‹Ïèu  ‹Môd‰    Y_^[ÉÃU‹ìƒìVWEPyEô‹ÏPèÒ  ‹uü€~ uÿvÿuÿTÒYY…Àx‹ë‹7‹Æ;ğt‹Fë3À_^ÉÂ j¸K<è¹Õ ‹ñF$PMØÿĞƒeü ÆF‹vƒMüÿMØÿĞ‹ÆèTÕ Ãj¸­\è~Õ ¿|ÊW‰}ğÿÀĞƒeü ‹5¼É…öu"jDèÃ Y‰EìÆEü‹Èè+ğÿÿ‹ğÆEü ‰5¼ÉƒMüÿWÿ¼Ğ‹ÆèöÔ ÃV‹ñ‹ÿpVèÎ  ‹j,Z^é=FÿÿVW‹ù‹‹q€~ uÿv‹ÏWè¡  j‹Î‹6ZèFÿÿ€~ tã‹jZ_^éFÿÿU‹ì‹Q;Qt‹E‹ ‰…Àtğÿ@ƒAë	ÿuRè¨  ]Â VW‹ù‹7…öt2S‹_;ót‹Îèy?ÿÿƒÆ;óuò‹7‹W‹Î+Öƒâüè§Eÿÿ3À‰‰G‰G[_^ÃV‹ñ‹ÿpVè  ‹jZ^é€EÿÿV‹ñ‹ÿpVè"  ‹jZ^égEÿÿU‹ìQ‹EV‹ñ‹ ‹;Èt‰…Àtğÿ@…ÉtƒÈÿğÁAHuèÙL  ‹Æ^ÉÂ U‹ìV‹uë
‹ÎèÚ>ÿÿƒÆ;uuñ^]Â j¸È\èHÔ ‹ñ‹]+Áû‹F+Áø¿ÿÿÿ?;Ç„®   @‰EäPè‡Fÿÿ‰Eè‹ÈÁá;ÇvƒÉÿèŒDÿÿ‹ø‰}ÜŸC‰Eà‰Eìƒeü ‹M‹‰ƒ! ‰]ì‹FW‹Î9Eu
Pÿ6èÈ  ëÿuÿ6è  ‰}ìCPÿvÿu‹Îèò  ƒMüÿÿuèÿuäW‹ÎèD  ‹ÃèûÒ Â ÿuàÿuìèÿÿÿÿuèÿuÜè“?ÿÿj j èÂÑ è¢EÿÿÌj¸ã\èiÓ ‹ñ‹]+Áû‹F+Áø¿ÿÿÿ?;Ç„³   @‰EäPè¨Eÿÿ‰Eè‹ÈÁá;ÇvƒÉÿè­Cÿÿ‹ø‰}ÜŸC‰Eà‰Eìƒeü ‹E‹ ‰…Àtğÿ@‰]ì‹FW‹Î9Eu
Pÿ6èä   ëÿuÿ6è"  ‰}ìCPÿvÿu‹Îè  ƒMüÿÿuèÿuäW‹Îè`   ‹ÃèÒ Â ÿuàÿuìè:şÿÿÿuèÿuÜè¯>ÿÿj j èŞĞ è¾DÿÿÌU‹ìV‹uW‹ùëÿv‹Ïÿuèçÿÿÿj‹Î‹6Zè+Cÿÿ€~ tá_^]Â U‹ìVW‹ù‹7…öt(S‹_;ót‹Îè½<ÿÿƒÆ;óuò‹7‹W‹Î+ÖƒâüèëBÿÿ[‹M‹E‰‰G‹E‰G_^]Â j¸]è—Ñ ‹E‹U‰Eì‰Eè‰Mğƒeü ë‹
‰…ÉtğÿAƒÀƒÂ‰Eì;Uuæ‰EèƒMüÿè%Ñ Â j¸]èMÑ ‹U‹u‰Uì‰Uè‰Mğƒeü ë‹‰ƒÂƒ& ƒÆ‰Uì;uuë‰UèƒMüÿ‹ÂèŞĞ Â j(¸Y]èÑ ‹Á‰Eğ‹‰Eä3À‰Eè‰EüjY‰EèèÕAÿÿ‹È‰Mì‰MèÇEü   A‹u‹ø¥¥¥‰‰Y‰YfÇA  ÇEü   ‹]ğ‹ËPEÌPèÇ  ‹ğ}Ø¥¥¥‹}ìGPÿuàè
  „Àt‹u‹Eà‰ÆF ƒMüÿ‹ÏjZè Aÿÿ‹Æë*{I’$	t)ƒeè ƒMüÿ‹ËWÿuÜÿuØèà  ‹M‰‹ÁÆAèĞ Â è½âÿÿÌj¸Œ]è.Ğ ‹ÙÿuEäPè<  ÿu‹ğ}Ø¥¥¥‹uàVè‚  „Àt‹E‰0Æ@ ëN{ªªª
tMÿuMèÿ3SèÏ  ƒeü ‹pƒ` ƒMüÿ‹Mì…ÉtjZèò@ÿÿVÿuÜ‹ËÿuØèG  ‹M‰‹ÁÆAèsÏ Â è$âÿÿÌU‹ì‹VW‹}‹pƒg €~ ‰7‰Gu-S‹]SF‰7Pè´  „Àt‹v3Àë3À‰w‹6@‰G€~ tØ[‹Ç_^]Â U‹ìjÿh¯]d¡    PQSVW¡ 3ÅPEôd£    ‹Ù‹}ë'ÿw‹ËÿuèÆÿÿÿ‹÷‹?NƒMüÿèî:ÿÿj,Z‹Îè&@ÿÿ€ tÓ‹Môd‰    Y_^[ÉÂ U‹ì‹‹U‹Hƒb ‰
‰B€y u:V‹uW‹~‰
9yu
‹A;’ÀëœÀ„Àt‹I3Àë3À‰J‹	@‰B€y tĞ_^‹Â]Â U‹ì‹M€y u ‹U‹A9Bu
‹;A’ÀëœÀ„ÀuşÀë2À]Â U‹ìV‹uW‹ùëÿv‹Ïÿuèçÿÿÿj‹Î‹6Zè]?ÿÿ€~ tá_^]Â U‹ì‹VW‹}‹pƒg €~ ‰7‰Gu0S‹]ÿ3‰7ÿvÿTÒYY…Ày‹v3Àë3À‰w‹6@‰G€~ tÕ[‹Ç_^]Â U‹ìjÿhÕ]d¡    PQSVW¡ 3ÅPEôd£    ‹Ù‹}ë'ÿw‹ËÿuèÆÿÿÿ‹÷‹?ƒMüÿNèm8ÿÿjZ‹Îè©>ÿÿ€ tÓ‹Môd‰    Y_^[ÉÂ V‹1W‹yë
‹Îè;8ÿÿƒÆ;÷uò_^ÃU‹ìjÿh ^d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‹I…ÉtjZè>>ÿÿ‹Môd‰    YÉÃU‹ìjÿh+^d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‹I…ÉtjZèø=ÿÿ‹Môd‰    YÉÃU‹ì‹E‹Ğƒxr‹VW‹}‹Ïƒr‹‹p‹Æ‹;÷r‹ÇPè  Y…Àu;÷vƒÈÿëÀ÷Ø_Áè^]Â U‹ìÿA‹ES‹V‹u‰F;Ãu‰3‰s‰sÆFéÆ   ƒ} u‰p;Cu‰së‰0;u‰3‹FW‹şé   ‹G‹P‹;Âu7‹P‹R€z t1;xu‹øWè¥  ‹GÆ@‹G‹@Æ@ ‹GÿpèC  ëH€z uÆ@ÆB‹G‹@Æ@ ‹G‹xë(;8u‹øWè  ‹GÆ@‹G‹@Æ@ ‹Gÿpè?  ‹G€x „hÿÿÿ‹C_Æ@‹Æ^[]Â U‹ì‹EVW…Àt+Ê·4·:f;÷uƒÂƒèuì3À_^]ÃÀƒàş@ëôU‹ìjÿhN^d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‹I…ÉtjZè><ÿÿ‹Môd‰    YÉÃU‹ìjÿhq^d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‹I…ÉtjZèø;ÿÿ‹Môd‰    YÉÃ‹I…ÉtjZéÜ;ÿÿÃ‹I…ÉtjZéÌ;ÿÿÃU‹ì‹UV‹2‹F‰‹F€x u‰P‹B‰F‹;Pu‰pë‹B;Pu‰pë‰0‰V‰r^]Â U‹ì‹UV‹r‹‰B‹€x u‰P‹B‰F‹;Pu‰pë‹B;u‰0ë‰p‰‰r^]Â j¸œ^èÊ ‹ñ‰uğ‹E3Û‰‰^‰]üjY‰^èÚ:ÿÿ‰FÇEü   ‹V‹M‹‰B‹A‹M‰B‹F‰‹F‰H‹F‰H‹FˆX‹FˆXƒMüÿ‹ÆèqÉ Â j¸×^è™É ‹ÙÿuEäPèêùÿÿ‹ğ}Ø¥¥¥‹uà€~ uFPÿuè­üÿÿ„Àu‹E‰0Æ@ ëk{]tÑtjÿuMèÿ3SèI  ƒeü ‹pƒ` ÇEü   ‹Mì…ÉtƒÁ‰MğÆEüè5ÿÿƒMüÿ‹Mì…Étj,Zè7:ÿÿVÿuÜ‹ËÿuØèŒüÿÿ‹M‰‹ÁÆAè¸È Â èiÛÿÿÌj¸_èÚÈ ‹ÙÿuEäPè¥úÿÿ‹ğ}Ø¥¥¥‹uà‹}€~ uÿvÿ7ÿTÒYY…Àx‹E‰0Æ@ ël{ªªª
tkWÿ3MèSè#  ƒeü ‹pƒ` ÇEü   ‹Mì…ÉtƒÁ‰MğÆEüƒÁè@3ÿÿƒMüÿ‹Mì…ÉtjZès9ÿÿVÿuÜ‹ËÿuØèÈûÿÿ‹M‰‹ÁÆAèôÇ Â è¥ÚÿÿÌU‹ìjÿhK_d¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü ‹N…ÉtA‰EìÆEü ƒÁè¿2ÿÿƒMüÿ‹N…ÉtjZèò8ÿÿ‹Môd‰    Y^ÉÃU‹ìjÿh~_d¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü ‹N…ÉtƒÁ‰MìÆEü è^3ÿÿƒMüÿ‹N…Étj,Zè8ÿÿ‹Môd‰    Y^ÉÃU‹ìjÿh¡_d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‹I…Étj,ZèF8ÿÿ‹Môd‰    YÉÃ‹I…Étj,Zé*8ÿÿÃj¸Ô_èóÆ ‹Ù‰]ğ‹E‰3À‰C‰Eüj,Y‰CèÂ7ÿÿ‰CÇEü   P‹E‹úƒb ‹ğƒb jYó¥ƒ` 3É‰UìÇ@   f‰ÆEü‹@‰BÆEü‹C‹M‰‹C‰H‹C‰H‹CÆ@ ‹CÆ@ ƒMüÿ‹Ãè0Æ Â j¸
`èXÆ ‹ñ‰uğ‹E3Û‰‰^‰]üjY‰^è'7ÿÿ‰FÇEü   ‹V‹MƒÂ‰Uì‹‰‹A‰B‰YÆEü‹F‹M‰‹F‰H‹F‰H‹FˆX‹FˆXƒMüÿ‹Æè²Å Â U‹ìjÿh%`d¡    PQQV¡ 3ÅPEôd£    ‹ñ‹EV‰EìEìÇà ƒ" ƒb RPÆEğÿ¬ÑYY‹Æ‹Môd‰    Y^ÉÂ U‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    Qÿ$ÑY‹Môd‰    YÉÃU‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ‹ñÿuVÿ(ÑYY‹Æ‹Môd‰    Y^ÉÂ U‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ‹ñÿuVÿ,ÑYY‹Æ‹Môd‰    Y^ÉÂ Qÿ4ÑÌU‹ìjÿhr`d¡    PQQSVW¡ 3ÅPEôd£    ‹ù‰}ìƒeğ 3ÛC‰]üWÿ Ñj^W‰uğÿ8Ñ‰uğƒæıYY‰uğƒeü ‰]ğ‹Ç‹Môd‰    Y_^[ÉÃj ¸•`èGÄ ƒeü MèrÿÿÿÌj¸¸`è.Ä ‹ñ‰uğh´d è9şÿÿƒeü Çğ_ ƒMüÿ‹ÆèÓÃ Â ÌÌÌU‹ìV‹ñè%   öEt
jVèˆ± YY‹Æ^]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿhÛ`d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿAPÇà ÿ°ÑY‹Môd‰    YÉÃÌÌÌÌÌÌÌÌU‹ì‹E‹U‰‰H]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìQQVWÿu‹ùMøQ‹‹p‹ÎÿtÒ‹ÏÿÖ‹u‹H‹V‹I;Ju
‹ ;u°ë2À_^ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌU‹ì‹AV‹u‹V;Bu‹;Eu°ë2À^]Â SVW»ÔÉ‹úShP:hĞÉ‹ñÿìĞƒÄ…Àuÿ,Ò‰>‹Æ_‰^^[Ãj,¸0aèãÂ ‹Á‰EĞ‰EÌ‰EÈƒeÔ ÇEü   ƒ}  j[tShüa Mè¦Dÿÿˆ]üMØ‹}ÿuQ‹‹p‹ÎÿtÒ‹ÏÿÖ‰]Ô‹Èƒxr‹ÿpQMèoDÿÿ‰]Ôƒãı‰]ÔÆEüMØè‰Cÿÿ‹MĞEPè CÿÿÇEÔ   ÆEü MèjCÿÿ‹EĞèíÁ Ãj0¸uaè6Â ‹Ù‰]Ğ‹uƒì‹Ä‰]È‰eÄ‰EÌƒ` ƒ` ƒ~‹N‰MĞr‹6ƒùs‹øj¥¥¥¥_ë3‹Á¿ÿÿÿƒÈ;Çw‹øOèš2ÿÿ‹È‹Ä‰‹EĞ@PVQèÄ ‹EÌƒÄ‹MĞ‰H‰xƒeü ÿuÿuƒMüÿMÔè¼şÿÿƒÄ ÇEü   ƒxr‹ P‹ËèwûÿÿÆEüÇğ_ ÆEüMÔèšBÿÿ‹M‰K‹MÇä_ ‰KƒMüÿ‹ÃèÁ Â ÌÌÌU‹ìjÿh¢ad¡    PQV¡ 3ÅPEôd£    ‹ñƒMüÿè!ıÿÿöEt
jVè„® YY‹Æ‹Môd‰    Y^ÉÂ U‹ìjÿhÅad¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèĞüÿÿ‹Môd‰    YÉÃj$¸ğaè¿À ‹ñ‰uÔ3Û‰uĞ‰]èMØ‰]ìh\b ‰]èÇEì   ˆ]Øè+Bÿÿ‰]üEØÿu‹ÎÿuPè?şÿÿÆEüMØè”AÿÿÇØ_ ƒMüÿ‹ÆèÀ Â ÌÌÌÌÌÌÌÌÌU‹ìjÿh%bd¡    PQV¡ 3ÅPEôd£    ‹ñƒMüÿè!üÿÿöEt
jVè„­ YY‹Æ‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿhPbd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèÁûÿÿ‹Môd‰    YÉÃÌÌÌÌ¸¬d ÃÌÌÌÌÌÌÌÌÌÌj¸„bèh¿ ÿuƒeğ ÿ<ÑY‹MPèø@ÿÿƒeü ÇEğ   ‹Eè¿ Â ÌÌÌÌÌÌÌU‹ìöEV‹ñt
jVè½¬ YY‹Æ^]Â SƒËÿW‹ù‹ÃğÁGu+‹V‹0‹ÎÿtÒ‹ÏÿÖğÁ_Ku‹‹p‹ÎÿtÒ‹ÏÿÖ^_[ÃÌÌÌÌÌU‹ìjÿh§bd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÿuè/   ƒeü ÇØ_ ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿhÊbd¡    PQVW¡ 3ÅPEôd£    ‹ù‰}ğ‹uVè-   ƒeü Çä_ ‹F‰G‹F‰GƒMüÿ‹Ç‹Môd‰    Y_^ÉÂ U‹ìjÿhíbd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÿuèïÿÿƒeü Çğ_ ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ U‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    QÿHÑY‹Môd‰    YÉÃU‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    QÿXÑY‹Môd‰    YÉÃU‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    Qÿ\ÑY…ÀtPÿ@Ñ‹Môd‰    YÉÃU‹ì‹Eÿ0Qÿ`ÑYY…ÀtPÿ@Ñ]Â U‹ìjÿhcd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿQÿHÑY‹Môd‰    YÉÃU‹ìjÿhíbd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğhĞd è›öÿÿƒeü Ç°_ ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ U‹ìjÿhÛ`d¡    PQ¡ 3ÅPEôd£    ‰Mğ3ÀÇà ‰A‰A‰EüÇ¤_ ƒMüÿ‹Á‹Môd‰    YÉÃÌÌÌÌÌÌÌÌÌÌÌÌÌj¸3cèø» ‹}‰}ğƒeü ‹w‹ÎÿwÿtÒÿÖƒMüÿWÿlÑjWèh© ƒÄèŒ» ÃÌÌÌÌÌÌÌÌÌÌÌÌÌÌj¸[cè¨» jèL© ‹ğ‰uğƒeü ƒ& ‹M‹EÇFx‰v‰N‰FƒMüÿVÿpÑYY…Àuè2» Â Q‹Îè   QMäè÷ÿÿh0cEäPèù¹ ÌU‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ‹ñVÿlÑjVè¯¨ ƒÄ‹Æ‹Môd‰    Y^ÉÂ Ç˜_ ÃSW‹ÙƒÏÿğÁ{Ou‹V‹r‹ÎÿtÒ‹ËÿÖ^‹Ç_[ÃÌÌÌÌÌÌÌÌÌÌÌW‹ù…ÿt‹Vj‹0‹ÎÿtÒ‹ÏÿÖ^_ÃÌÌÌU‹ìöEV‹ñÇ˜_ t
jVè'¨ YY‹Æ^]Â U‹ìjÿhœcd¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğÇˆ_ ÇEü   F4‰EìÆEüPÿHÑÆEü FPÿXÑYYƒMüÿÇ˜_ ‹Môd‰    Y^ÉÃj¸¿cèº ‹ùÿtÑ‹ØO‹Ó3Àğ±…ÀuP‹‹p‹ÎÿtÒ‹ÏÿÖjY‹ÃWğ±
;Ãt‹Øƒûu(G4PMğèï   ƒeü ÆGdƒMüÿMğè˜   OèGüÿÿ‹ÏèŸşÿÿèY¹ ÃÌÌÌÌÌÌÌÌÌÌÌU‹ìV‹ñèøşÿÿöEt
jlVè§ YY‹Æ^]Â j¸ïcèV¹ ‹ñ‹}3ÒG‡ğÿG‰wh³‹F…ÀuWFPMğèe   ƒeü ‹F…Àu0j2ÛèÅ¦ Y‹È‰MìÆEü3À‰9‰AˆEü9F<u‰N<ë‹F@‰H‰N@ƒMüÿMğèÛŸ  „Ût‹ÏèËşÿÿè ¸ Â j¸dèÈ¸ ‹ùG3ÛPMğèïŸ  ‰]ü‹G<‹u…ÀtB‹Ë‹P90t
‹È‹Â…Àuñë…Éu‰W<ë‰Q9Xu‰O@jPè¦ YYj~X‡‹Îèuıÿÿë³~ƒMüÿMğèLŸ  „Ûtd3É3ÀAğ±‹ø…ÿtUj[~	;û~LƒÿtGÿtÑ;øt=F‡ƒût3F4PMìè¼Ÿ  ÇEü   ëEìPNèïúÿÿ€~d tîƒMüÿMìèLŸ  è´· Â j¸NdèÜ· ‰Mì3À‰Eğ‰‰EüÇEğ   ‹ÁèŠ· ÃU‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ‹ñ‹…Étèšüÿÿƒ& ‹Môd‰    Y^ÉÃÇ|_ ÃÌÌÌÌj¸qdèh· ‹}‰}ğƒeü ‹‹p‹ÎÿtÒ‹ÏÿÖƒMüÿ‹j‹0‹ÎÿtÒ‹ÏÿÖèû¶ ÃÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìöEV‹ñÇ|_ t
jVè§¤ YY‹Æ^]Â j¸”dèõ¶ ‹ñF(PMìèŒ  ƒeü ëEì‹ÎPèÃùÿÿƒ~d|ïƒMüÿMìè   èˆ¶ Ãj¸¿cè²¶ ‹ñF(PMğèÛ  ƒeü jX9Fd}‰Fd‹Îè9ùÿÿƒMüÿMğèv  èF¶ ÃU‹ìjÿh·dd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‹I…Étè/÷ÿÿ‹Môd‰    YÉÃU‹ìjÿhÚdd¡    PQV¡ 3ÅPEôd£    ‰Mğ‹uVèÕœ  ƒeü ‹F‰AƒMüÿ‹Á‹Môd‰    Y^ÉÂ ÌÌÌÌÌU‹ìjÿhíbd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÿuè¿ÿÿƒeü Ç¤_ ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ U‹ìƒìQMôèĞøÿÿhôbEôPè(´ ÌÌU‹ìjÿhíbd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÿuèOÿÿƒeü Ç°_ ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ j¸eèµ ‰Mì3ö‰uü‰uğ‰q‰q‰q3À@‰Eü‰1‰uü‰Eğ‰‹Áèµ´ ÃU‹ìjÿh?ed¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿƒÁè ÿÿ‹Môd‰    YÉÃU‹ìjÿheed¡    PQV¡ 3ÅPEôd£    ‰Mğ‹U3ö‹‰‰q‰q‰q‹B‰A‹B‰A‹B‰A‰r‰r‰rƒMüÿ‹Á‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌj¸˜eè(´ ‹u‰uğƒeü ‹Îèš  ƒMüÿ…ötƒMüÿ‰uğƒMüÿ‹Îè4&ÿÿj(Vè’¡ YYè·³ ÃU‹ìjÿhÃed¡    PQV¡ 3ÅPEôd£    ‹1…ötƒMüÿ‰uğƒMüÿ‹Îèè%ÿÿj(VèF¡ YY‹Môd‰    Y^ÉÃj¸ûeè³ ‹ú‹ñj(è-¡ ‹ØY‰]èƒeü ‹ËVè$  ƒMüÿƒÿÿu	Sè-ÿÿÿYë_UïÆEï èá£  ÿ5àÉMàèš  ÇEü   ‹}àShà…ÿt‹‹0‹ÎÿtÒ‹ÏÿÖëMèÇEèt_ è[÷ÿÿƒMüÿ‹Mä…ÉtèèóÿÿèÃ² ÃU‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    ÿ|Ñ‹Môd‰    YÉÃj¸,fè¸² ‹ñ‰uğÿuƒ& FPÿ(ÑYYƒeü Nÿuè¿   ƒMüÿ‹ÆèP² Â U‹ìjÿhhfd¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğÇEü   ‹…ÀuÿÑÌÿÑÆEü N‰MìÆEü ƒÁè†ÿÿƒMüÿFPÿ$ÑY‹Môd‰    Y^ÉÃj¸‹fè² ‹ñ‹…Àu3ÒBè£  QQF‰eğ‹ÌPè’ìÿÿƒeü ƒMüÿèíÿÿÌj¸±fèÇ± ‹ñ‰uğ‹UN‹‰BPèÊ—  ƒMüÿ‹Æèm± Â j¸ífè•± ‹ñ‰uìƒeğ ÿÑƒeü ÇEğ   ‹Æè=± ÃU‹ìjÿhgd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿÿ|Ñ‹Môd‰    YÉÃU‹ìQ‹UÆ‹ƒÂ‰AƒÁ;ÊtÆEü ÿuüRè\  ÉÂ j¸‚gè ± ‹ñ‰uì3ÛUóˆ]óè}¡  ÿ5àÉMÜè¬—  ‰]ü‰uäÇEü   ‹EÜ‰‹Eà‰F‰]Ü‰]àÆEü‹‰FÇEü   NèÂøÿÿÆEüNèışÿÿÆEüNA‰Mä‰Eà‰X‰X‰XÆEü‰ÆEüˆÆEüf‰^,ƒMüÿ‹Æè/° Ãj¸¶gèY° ƒeğ ‹I…ÉtğÿA‹E‰ƒeü ÇEğ   èş¯ Â j¸ògè&° ‹ùƒeğ ÿw‹u‹Îÿ„Ñ3À@‰EüŠOˆNƒeü ‰Eğ‹ÆèÁ¯ Â j¸&hèé¯ ƒeğ Q‹Mè£ùÿÿƒeü ÇEğ   ‹Eè’¯ Â U‹ìjÿhWhd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿƒÁ‰MğƒMüÿƒÁèæÿÿ‹Môd‰    YÉÃj`¸Éièq¯ ‹ò‹ù‰}ä3Û‰]ğ8^,t$Eè‹ÎPèğşÿÿC‰]ü‰]ğ‹ ‰Eì…ÀuÇEì   ë!]ìƒeü öÃtƒãş‰]ğ‹Mè…Étè(ôÿÿƒeè €~- tE¼‹ÎPèÿÿÿjY‰MüÙëÿuMØè»øÿÿÇEü   ƒËPMÈ‰]ğè¥øÿÿÇEü   öÃtƒãû‰]ğÆEü‹MÜ…Étè¥ïÿÿÆEüöÃtƒãı‰]ğÆEü‹MÀ…Étè†ïÿÿEÜ‹ÎPè`şÿÿÆEü	3ÉŠ@„À”ÁI‰MèÆEüMÜÿ|ÑŠFM˜ˆE”FPèüÿÿÆEü€}” t$‹E˜MØ‰EÔEœPè`”  ÆEüEÔÆEüƒË3öë$3ö‰u¼‰uÀ‰uÄÇEü   ‰u¸ÆEüjYE¸‰MüÙPM¨‰]ğèWùÿÿÇEü   öÃtƒãï‰]ğÆEüM¼èAÿÿÆEüöÃtƒã÷‰]ğÆEüMØè&ÿÿE¨PM¸èëûÿÿÆEüEÈPMØèu÷ÿÿÆEüO‹Eì‰EØPè`÷ÿÿÆEüE¸POè¶ûÿÿÆEü‹Eè‰G ‹E‰G$ÆEü‹MÜ…ÉtèRîÿÿÆEüM¼è¹ÿÿƒË ‰]ğÆEüM¬è§ÿÿÆEüE˜‰EèÆEüMœè‘ÿÿ‰uü‹MÌ…Étèîÿÿ‹Çèè¬ ÃU‹ìjÿhjd¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü N‰MìÆEü ƒÁè:ÿÿƒMüÿF‰EìƒMüÿ‹H…Étè­íÿÿ‹Môd‰    Y^ÉÃU‹ìjÿhCjd¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğÇd_ ƒeü N‰MìÆEü ÿ|ÑƒMüÿÇ|_ ‹Môd‰    Y^ÉÃÌÌÌÌÌÌU‹ìV‹ñè“ÿÿÿöEt
jVèØ™ YY‹Æ^]Â U‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    ‹	ÿÑ‹Môd‰    YÉÃj¸îjèï« ‹ù‰}ğ3Û‰]üÇX_ ‰_f‰_‰_‰_ÆEüGjP‰EìÿDÑYYÆEüEPMÜ‰_D‰_LènõÿÿÆEüwP‰uìÆEüVÿTÑÆEüF(jP‰EèÿDÑƒÄÆEüEÜPNXè3õÿÿÆEü	‰^dÆEü‹Mà…Étè>ìÿÿÆEü‡¸   ‰Eè‰X‰X‰XÆEü‰ÆEü‹E‰¿È   f‰ŸÌ   ‰GHƒøtğÿ@ƒMüÿ‹M…Étèòëÿÿ‹ÇèËª Â U‹ìjÿhKkd¡    PQQV¡ 3ÅPEôd£    ‹ñ‰uğÇX_ ÇEü   ‹NHƒùtèÅïÿÿÆEü¸   ‰MìÆEüƒÁèşÿÿÆEüNPèW  ÆEü F‰EìÆEü PÿHÑYƒMüÿ‹N…ÉtèYëÿÿ‹Môd‰    Y^ÉÃj¸nkèÁª ‹ñ‰uì€~ u%ƒeü NPè>óÿÿƒMüÿë¸á‰ÃƒMüÿ‹uì€~	 tNPèóÿÿNƒ9 uFë¸á‰Ã‹N3Àƒù”À@èÆ© Ã‹}ìƒ u Mèè*åÿÿÆEüP‹Ïèl   ÆEüMèèMäÿÿOèçš  ‹Èè·÷ÿÿÌU‹ìVW‹ù‹7GPj j ÿu‹v‹ÎÿtÒ‹ÏÿÖ_^]Â U‹ìVWÿu‹ùjjj‹7‹v‹ÎÿtÒ‹ÏÿÖ_^]Â j ¸¡kèg© ‹ùEÔ3ÛPèM  ‰]üMä‹UPèjš  YÆEü‹PSj‹q‹ÎjÿtÒ‹ÏÿÖŠØÆEü ‹Mè…ÉtèêÿÿƒMüÿMØèmÿÿŠÃèÓ¨ Â j¸ékèû¨ ‹ñ3Û‰]ü‹U‰]è‰]ì…Òt‹E‰Eè‰UìğÿBÆEüjtèz– Y‰EğÆEüMèQ‹Èè0  ÆEü‹NHP‰FLèJïÿÿˆ]üMèè«  ƒMüÿMèŸ  èY¨ Â j¸lè¨ ‹Ù3À‰Eğ‰Eü‹ğ3ÿ‰uì‰EèG‹C‰}ğ…Àtp‹…ÒtJ‹Âğ±;Ât'‹Ğ…Àuí‹uì‰}ğƒçş‰}ğƒMüÿ…öt‹Îèéÿÿèï§ Ã‹‰Mè‹s‰uì…ÉtÓj rl    %ebx,%esi
        vpshufd $250,%xmm1,%xmm7
        addl    %r11d,%edx
        shrdl   $2,%r14d,%r14d
        addl    %esi,%r11d
        vpsrld  $11,%xmm6,%xmm6
        movl    %edx,%r13d
        addl    %r11d,%r14d
        shrdl   $14,%r13d,%r13d
        vpxor   %xmm5,%xmm4,%xmm4
        movl    %r14d,%r11d
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        vpslld  $11,%xmm5,%xmm5
        shrdl   $9,%r14d,%r14d
        xorl    %r9d,%r12d
        shrdl   $5,%r13d,%r13d
        vpxor   %xmm6,%xmm4,%xmm4
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %edx,%r13d
        vpsrld  $10,%xmm7,%xmm6
        addl    36(%rsp),%r10d
        movl    %r11d,%esi
        shrdl   $11,%r14d,%r14d
        vpxor   %xmm5,%xmm4,%xmm4
        xorl    %r9d,%r12d
        xorl    %eax,%esi
        shrdl   $6,%r13d,%r13d
        vpsrlq  $17,%xmm7,%xmm7
        addl    %r12d,%r10d
        andl    %esi,%r15d
        xorl    %r11d,%r14d
        vpaddd  %xmm4,%xmm2,%xmm2
        addl    %r13d,%r10d
        xorl    %eax,%r15d
        addl    %r10d,%ecx
        vpxor   %xmm7,%xmm6,%xmm6
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%r10d
        movl    %ecx,%r13d
        vpsrlq  $2,%xmm7,%xmm7
        addl    %r10d,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r10d
        vpxor   %xmm7,%xmm6,%xmm6
        movl    %edx,%r12d
        xorl    %ecx,%r13d
        shrdl   $9,%r14d,%r14d
        vpshufd $132,%xmm6,%xmm6
        xorl    %r8d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %r10d,%r14d
        vpsrldq $8,%xmm6,%xmm6
        andl    %ecx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 160-128(%rdi),%xmm10
        xorl    %ecx,%r13d
        addl    40(%rsp),%r9d
        vpaddd  %xmm6,%xmm2,%xmm2
        movl    %r10d,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %r8d,%r12d
        vpshufd $80,%xmm2,%xmm7
        xorl    %r11d,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r9d
        vpsrld  $10,%xmm7,%xmm6
        andl    %r15d,%esi
        xorl    %r10d,%r14d
        addl    %r13d,%r9d
        vpsrlq  $17,%xmm7,%xmm7
        xorl    %r11d,%esi
        addl    %r9d,%ebx
        shrdl   $2,%r14d,%r14d
        vpxor   %xmm7,%xmm6,%xmm6
        addl    %esi,%r9d
        movl    %ebx,%r13d
        addl    %r9d,%r14d
        vpsrlq  $2,%xmm7,%xmm7
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r9d
        movl    %ecx,%r12d
        vpxor   %xmm7,%xmm6,%xmm6
        xorl    %ebx,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %edx,%r12d
        vpshufd $232,%xmm6,%xmm6
        shrdl   $5,%r13d,%r13d
        xorl    %r9d,%r14d
        andl    %ebx,%r12d
        vpslldq $8,%xmm6,%xmm6
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 176-128(%rdi),%xmm10
        xorl    %ebx,%r13d
        addl    44(%rsp),%r8d
        movl    %r9d,%esi
        vpaddd  %xmm6,%xmm2,%xmm2
        shrdl   $11,%r14d,%r14d
        xorl    %edx,%r12d
        xorl    %r10d,%esi
        vpaddd  64(%rbp),%xmm2,%xmm6
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r8d
        andl    %esi,%r15d
        xorl    %r9d,%r14d
        addl    %r13d,%r8d
        xorl    %r10d,%r15d
        addl    %r8d,%eax
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%r8d
        movl    %eax,%r13d
        addl    %r8d,%r14d
        vmovdqa %xmm6,32(%rsp)
        vpalignr        $4,%xmm3,%xmm0,%xmm4
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r8d
        movl    %ebx,%r12d
        vpalignr        $4,%xmm1,%xmm2,%xmm7
        xorl    %eax,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %ecx,%r12d
        vpsrld  $7,%xmm4,%xmm6
        shrdl   $5,%r13d,%r13d
        xorl    %r8d,%r14d
        andl    %eax,%r12d
        vpaddd  %xmm7,%xmm3,%xmm3
        vpand   %xmm12,%xmm11,%xmm8
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 192-128(%rdi),%xmm10
        xorl    %eax,%r13d
        addl    48(%rsp),%edx
        movl    %r8d,%r15d
        vpsrld  $3,%xmm4,%xmm7
        shrdl   $11,%r14d,%r14d
        xorl    %ecx,%r12d
        xorl    %r9d,%r15d
        vpslld  $14,%xmm4,%xmm5
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%edx
        andl    %r15d,%esi
        vpxor   %xmm6,%xmm7,%xmm4
        xorl    %r8d,%r14d
        addl    %r13d,%edx
        xorl    %r9d,%esi
        vpshufd $250,%xmm2,%xmm7
        addl    %edx,%r11d
        shrdl   $2,%r14d,%r14d
        addl    %esi,%edx
        vpsrld  $11,%xmm6,%xmm6
        movl    %r11d,%r13d
        addl    %edx,%r14d
        shrdl   $14,%r13d,%r13d
        vpxor   %xmm5,%xmm4,%xmm4
        movl    %r14d,%edx
        movl    %eax,%r12d
        xorl    %r11d,%r13d
        vpslld  $11,%xmm5,%xmm5
        shrdl   $9,%r14d,%r14d
        xorl    %ebx,%r12d
        shrdl   $5,%r13d,%r13d
        vpxor   %xmm6,%xmm4,%xmm4
        xorl    %edx,%r14d
        andl    %r11d,%r12d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 208-128(%rdi),%xmm10
        xorl    %r11d,%r13d
        vpsrld  $10,%xmm7,%xmm6
        addl    52(%rsp),%ecx
        movl    %edx,%esi
        shrdl   $11,%r14d,%r14d
        vpxor   %xmm5,%xmm4,%xmm4
        xorl    %ebx,%r12d
        xorl    %r8d,%esi
        shrdl   $6,%r13d,%r13d
        vpsrlq  $17,%xmm7,%xmm7
        addl    %r12d,%ecx
        andl    %esi,%r15d
        xorl    %edx,%r14d
        vpaddd  %xmm4,%xmm3,%xmm3
        addl    %r13d,%ecx
        xorl    %r8d,%r15d
        addl    %ecx,%r10d
        vpxor   %xmm7,%xmm6,%xmm6
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%ecx
        movl    %r10d,%r13d
        vpsrlq  $2,%xmm7,%xmm7
        addl    %ecx,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%ecx
        vpxor   %xmm7,%xmm6,%xmm6
        movl    %r11d,%r12d
        xorl    %r10d,%r13d
        shrdl   $9,%r14d,%r14d
        vpshufd $132,%xmm6,%xmm6
        xorl    %eax,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %ecx,%r14d
        vpsrldq $8,%xmm6,%xmm6
        andl    %r10d,%r12d
        vpand   %xmm13,%xmm11,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 224-128(%rdi),%xmm10
        xorl    %r10d,%r13d
        addl    56(%rsp),%ebx
        vpaddd  %xmm6,%xmm3,%xmm3
        movl    %ecx,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %eax,%r12d
        vpshufd $80,%xmm3,%xmm7
        xorl    %edx,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%ebx
        vpsrld  $10,%xmm7,%xmm6
        andl    %r15d,%esi
        xorl    %ecx,%r14d
        addl    %r13d,%ebx
        vpsrlq  $17,%xmm7,%xmm7
        xorl    %edx,%esi
        addl    %ebx,%r9d
        shrdl   $2,%r14d,%r14d
        vpxor   %xmm7,%xmm6,%xmm6
        addl    %esi,%ebx
        movl    %r9d,%r13d
        addl    %ebx,%r14d
        vpsrlq  $2,%xmm7,%xmm7
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%ebx
        movl    %r10d,%r12d
        vpxor   %xmm7,%xmm6,%xmm6
        xorl    %r9d,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r11d,%r12d
        vpshufd $232,%xmm6,%xmm6
        shrdl   $5,%r13d,%r13d
        xorl    %ebx,%r14d
        andl    %r9d,%r12d
        vpslldq $8,%xmm6,%xmm6
        vpor    %xmm11,%xmm8,%xmm8
        vaesenclast     %xmm10,%xmm9,%xmm11
        vmovdqu 0-128(%rdi),%xmm10
        xorl    %r9d,%r13d
        addl    60(%rsp),%eax
        movl    %ebx,%esi
        vpaddd  %xmm6,%xmm3,%xmm3
        shrdl   $11,%r14d,%r14d
        xorl    %r11d,%r12d
        xorl    %ecx,%esi
        vpaddd  96(%rbp),%xmm3,%xmm6
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%eax
        andl    %esi,%r15d
        xorl    %ebx,%r14d
        addl    %r13d,%eax
        xorl    %ecx,%r15d
        addl    %eax,%r8d
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%eax
        movl    %r8d,%r13d
        addl    %eax,%r14d
        vmovdqa %xmm6,48(%rsp)
        movq    64+0(%rsp),%r12
        vpand   %xmm14,%xmm11,%xmm11
        movq    64+8(%rsp),%r15
        vpor    %xmm11,%xmm8,%xmm8
        vmovdqu %xmm8,(%r15,%r12,1)
        leaq    16(%r12),%r12
        cmpb    $0,131(%rbp)
        jne     .Lavx_00_47
        vmovdqu (%r12),%xmm9
        movq    %r12,64+0(%rsp)
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%eax
        movl    %r9d,%r12d
        xorl    %r8d,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r10d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %eax,%r14d
        andl    %r8d,%r12d
        vpxor   %xmm10,%xmm9,%xmm9
        vmovdqu 16-128(%rdi),%xmm10
        xorl    %r8d,%r13d
        addl    0(%rsp),%r11d
        movl    %eax,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %r10d,%r12d
        xorl    %ebx,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r11d
        andl    %r15d,%esi
        xorl    %eax,%r14d
        addl    %r13d,%r11d
        xorl    %ebx,%esi
        addl    %r11d,%edx
        shrdl   $2,%r14d,%r14d
        addl    %esi,%r11d
        movl    %edx,%r13d
        addl    %r11d,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r11d
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r9d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vpxor   %xmm8,%xmm9,%xmm9
        xorl    %edx,%r13d
        addl    4(%rsp),%r10d
        movl    %r11d,%esi
        shrdl   $11,%r14d,%r14d
        xorl    %r9d,%r12d
        xorl    %eax,%esi
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r10d
        andl    %esi,%r15d
        xorl    %r11d,%r14d
        addl    %r13d,%r10d
        xorl    %eax,%r15d
        addl    %r10d,%ecx
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%r10d
        movl    %ecx,%r13d
        addl    %r10d,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r10d
        movl    %edx,%r12d
        xorl    %ecx,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r8d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %r10d,%r14d
        andl    %ecx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 32-128(%rdi),%xmm10
        xorl    %ecx,%r13d
        addl    8(%rsp),%r9d
        movl    %r10d,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %r8d,%r12d
        xorl    %r11d,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r9d
        andl    %r15d,%esi
        xorl    %r10d,%r14d
        addl    %r13d,%r9d
        xorl    %r11d,%esi
        addl    %r9d,%ebx
        shrdl   $2,%r14d,%r14d
        addl    %esi,%r9d
        movl    %ebx,%r13d
        addl    %r9d,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r9d
        movl    %ecx,%r12d
        xorl    %ebx,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %edx,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %r9d,%r14d
        andl    %ebx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 48-128(%rdi),%xmm10
        xorl    %ebx,%r13d
        addl    12(%rsp),%r8d
        movl    %r9d,%esi
        shrdl   $11,%r14d,%r14d
        xorl    %edx,%r12d
        xorl    %r10d,%esi
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r8d
        andl    %esi,%r15d
        xorl    %r9d,%r14d
        addl    %r13d,%r8d
        xorl    %r10d,%r15d
        addl    %r8d,%eax
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%r8d
        movl    %eax,%r13d
        addl    %r8d,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r8d
        movl    %ebx,%r12d
        xorl    %eax,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %ecx,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %r8d,%r14d
        andl    %eax,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 64-128(%rdi),%xmm10
        xorl    %eax,%r13d
        addl    16(%rsp),%edx
        movl    %r8d,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %ecx,%r12d
        xorl    %r9d,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%edx
        andl    %r15d,%esi
        xorl    %r8d,%r14d
        addl    %r13d,%edx
        xorl    %r9d,%esi
        addl    %edx,%r11d
        shrdl   $2,%r14d,%r14d
        addl    %esi,%edx
        movl    %r11d,%r13d
        addl    %edx,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%edx
        movl    %eax,%r12d
        xorl    %r11d,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %ebx,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %edx,%r14d
        andl    %r11d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 80-128(%rdi),%xmm10
        xorl    %r11d,%r13d
        addl    20(%rsp),%ecx
        movl    %edx,%esi
        shrdl   $11,%r14d,%r14d
        xorl    %ebx,%r12d
        xorl    %r8d,%esi
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%ecx
        andl    %esi,%r15d
        xorl    %edx,%r14d
        addl    %r13d,%ecx
        xorl    %r8d,%r15d
        addl    %ecx,%r10d
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%ecx
        movl    %r10d,%r13d
        addl    %ecx,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%ecx
        movl    %r11d,%r12d
        xorl    %r10d,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %eax,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %ecx,%r14d
        andl    %r10d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 96-128(%rdi),%xmm10
        xorl    %r10d,%r13d
        addl    24(%rsp),%ebx
        movl    %ecx,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %eax,%r12d
        xorl    %edx,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%ebx
        andl    %r15d,%esi
        xorl    %ecx,%r14d
        addl    %r13d,%ebx
        xorl    %edx,%esi
        addl    %ebx,%r9d
        shrdl   $2,%r14d,%r14d
        addl    %esi,%ebx
        movl    %r9d,%r13d
        addl    %ebx,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%ebx
        movl    %r10d,%r12d
        xorl    %r9d,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r11d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %ebx,%r14d
        andl    %r9d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 112-128(%rdi),%xmm10
        xorl    %r9d,%r13d
        addl    28(%rsp),%eax
        movl    %ebx,%esi
        shrdl   $11,%r14d,%r14d
        xorl    %r11d,%r12d
        xorl    %ecx,%esi
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%eax
        andl    %esi,%r15d
        xorl    %ebx,%r14d
        addl    %r13d,%eax
        xorl    %ecx,%r15d
        addl    %eax,%r8d
        shrdl   $2,%r14d,%r14d
        addl    %r15d,%eax
        movl    %r8d,%r13d
        addl    %eax,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%eax
        movl    %r9d,%r12d
        xorl    %r8d,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r10d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %eax,%r14d
        andl    %r8d,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 128-128(%rdi),%xmm10
        xorl    %r8d,%r13d
        addl    32(%rsp),%r11d
        movl    %eax,%r15d
        shrdl   $11,%r14d,%r14d
        xorl    %r10d,%r12d
        xorl    %ebx,%r15d
        shrdl   $6,%r13d,%r13d
        addl    %r12d,%r11d
        andl    %r15d,%esi
        xorl    %eax,%r14d
        addl    %r13d,%r11d
        xorl    %ebx,%esi
        addl    %r11d,%edx
        shrdl   $2,%r14d,%r14d
        addl    %esi,%r11d
        movl    %edx,%r13d
        addl    %r11d,%r14d
        shrdl   $14,%r13d,%r13d
        movl    %r14d,%r11d
        movl    %r8d,%r12d
        xorl    %edx,%r13d
        shrdl   $9,%r14d,%r14d
        xorl    %r9d,%r12d
        shrdl   $5,%r13d,%r13d
        xorl    %r11d,%r14d
        andl    %edx,%r12d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %edx,%r13d
        addl   E”Pÿµ|ÿÿÿxÿÿÿèkh  é‹   ƒ}¬ …   öEt{ÿu‹M´è_Óÿÿ‹O„Àt_EƒÁ0Pè“ÿÿ‹OƒÁ4è$C  ‹OEPEèƒÁ4Pè±p  ‹Wƒz t6‹J‹‹@ƒx t(‹B$;Et ‹;Át‹Hƒa ‹ ;Buòë
j Q‹Ëè   ‹?;{H…ëşÿÿ‹u ‹½xÿÿÿ‹Ç‹|ÿÿÿ‰}´;Át]‰Mœ‹Ñ‹0;út:€ t‹;ğtÿv,‹H,èêÉÿÿ„Àu
‹MœƒÇ;ùuÛ‹E´;½|ÿÿÿtÆ@ ‹½xÿÿÿ‹|ÿÿÿƒÀ‰E´‹Ñ‰Mœ;Áu«‹u ;½|ÿÿÿ„c  ‹µ8ÿÿÿ‹ƒe´ ‰MœÆEü€ „¨   öEuÿq,‹ÎèvÉÿÿ‹Mœ„À…   ƒy@uƒ}¬ u<ADPM´è* ë.ÿu¬…DÿÿÿQP‹Ëèœ  ÆEüM´Pèí) ÆEüDÿÿÿè) QE´‰eˆ‹ÌPèoÕÿÿÆEü…<ÿÿÿPÆEü‹M°è8* ÆEü ‹M°Pè«) ÆEü<ÿÿÿèL) ‹Mœƒ}¬ …v  ƒy@AD‰…4ÿÿÿtÇA@   M´Q‹Èèn) ‹Mœë‰…4ÿÿÿ‹A0;Eu3ÒBëŠEöĞ¶ĞÑêƒâ‹E°‰Uˆƒ8 uEƒ¥Lÿÿÿ ÇA@   ÆEü"…Lÿÿÿ‹4ÿÿÿPè) ÆEüLÿÿÿè»( ÿuˆ‹Ëÿuœè  éà   …Xÿÿÿ‰Xÿÿÿ‰EˆğÿCÆEü#‰\ÿÿÿ‰•`ÿÿÿ‰dÿÿÿÆEü$ƒeÜ ÆEü%jèìR ‹ØY‰]ŒÆEü&SÇ\^ ‰U˜‹Xÿÿÿ‰
ƒ¥Xÿÿÿ ‰]ˆÆEü'‹…\ÿÿÿ‰B‹…`ÿÿÿ‰B‹…dÿÿÿ‰BÆEü&ƒeŒ ÆEü%‰]ÜÆEüXÿÿÿèÀÏşÿÆEü*E¸‹M°PEìPè* ÆEü+‹M°Pè7( ÆEü*MìèÛ' ÆEüM¸èÚÖşÿ‹pÿÿÿÆEüM´è½' ƒÇ;½|ÿÿÿ…¦ıÿÿ‹u €}« „`  ‹E¤ƒì‹Ì‰e˜‰Mì‹½8ÿÿÿ‰‰y…ÿtğÿGÆEü-‹E‰A…Àtğÿ@ÆEü/‹KHQ‹PÆEüMìè*Z  ‹EìƒÄ;CH…“  ƒ}¬ ‹[…n  ‰<ÿÿÿC…Ûtğÿ ÆEü0`ÿÿÿ‰M˜‰`ÿÿÿ…Ûtğÿ ÆEü1‰½dÿÿÿ…ÿtğÿGÆEü2‰µhÿÿÿ…ötğÿFÆEü43Û‰]ÜÆEü5jèXQ ‹ĞY‰UìÆEü6JÇ@^ ‰Dÿÿÿ‹…`ÿÿÿ‰‰U˜‰`ÿÿÿÆEü7‹…dÿÿÿ‰A‰dÿÿÿÆEü8‹…hÿÿÿ‰A‰hÿÿÿÆEü6‰]ìÆEü5‰UÜÆEü0`ÿÿÿèQ  ÆEü;E¸‹]°‹ËPEŒPèf( ÆEü<‹ËPèš& ÆEü;MŒè>& ÆEü0M¸è=Õşÿ‹E¤ƒ`@ ‹E‰E„…Àtğÿ@ÆEü>MˆSè ÒÿÿÆEü@E„‹]¤PE”PKHèå’  ÆEüAMˆèí% ÆEü0M„è™ÍşÿÆEü<ÿÿÿèŠÍşÿéš   ‹ÏèÁşÿ‹È‹C ÷á‹M¬Qëwƒ}¬ …y  ‹xEP…`ÿÿÿPOHèl  ‹•hÿÿÿ€z u‹B9Es‹WHQB‰e˜‹ÌPè_ÑÿÿÆEüCEìPÆEü‹]°‹Ëè)& ÆEüD‹ËPè% ÆEüMìèA% ‹M¬…É…  ‹]¤‹½tÿÿÿ‹GŠ@
„À„Î   V‹ËèÓÌÿÿ‰µ@ÿÿÿ…@ÿÿÿ‰E˜…ötğÿFÆEüE‹E‰…DÿÿÿÆEüFƒeÜ ÆEüGjè_O ‹ØY‰]ìÆEüHSÇ$^ ‰•<ÿÿÿ‹@ÿÿÿ‰
ƒ¥@ÿÿÿ ‰]˜ÆEüI‹…Dÿÿÿ‰BÆEüHƒeì ÆEüG‰]ÜÆEü@ÿÿÿèBÌşÿÆEüLE¸‹M°PEŒPè†& ÆEüM‹M°Pè¹$ ÆEüLMŒè]$ ÆEüM¸è\Óşÿ‹pÿÿÿ‰PÿÿÿğÿCÆEüO‰µTÿÿÿ…ötğÿFÆEüP‹E‰…Xÿÿÿ…Àtğÿ@ÆEüQ‰½\ÿÿÿğÿGÆEüR‹E‰…`ÿÿÿ‹E¤‰…dÿÿÿ‰hÿÿÿÆEüS‹E°ƒ8 uPÿÿÿè  é‘   … ÿÿÿ‰E˜ ÿÿÿ…PÿÿÿPèI  ÆEüT‹E¤‰…ÿÿÿ‰ ÿÿÿÆEüUƒeÜ ÆEüV ÿÿÿè@‘  ‰EÜÆEüS ÿÿÿè‰&ÿÿÆEüXE¸‹]°‹ËPEìPèw% ÆEüY‹ËPè«# ÆEüXMìèO# ÆEüSM¸èNÒşÿÆEüPÿÿÿè@&ÿÿë‹½tÿÿÿÆEü‹xÿÿÿ…Ét‹U€+ÑƒâøèÑşÿƒ¥xÿÿÿ ƒ¥|ÿÿÿ ƒe€ ‹Eä‹;Ît‰0…ötğÿF…ÉtƒÈÿğÁAHuèxØÿÿƒ}¬ …>  ‹Îè7åÿÿ„ÀtPj Q‰e˜‹Ä‰8…ÿtğÿGÆEü[ÆEüMàè‘ÔÿÿÆEü\EèP‹ÎÇE   è+ãÿÿÇEü]   jY‰M‹ ;Eàu³ë‹M2Ûj\X‰EüöÁtƒáû‰M‰EüMèè
Êşÿ‹MÇEü   öÁtƒáı‰MÆEüMàèéÉşÿ„Û„™   ‰u´E´‰E˜…ötğÿFÆEüa3Û‰]ÜÆEübjèƒL ‹ĞY‰UäÆEücJÇì] ‰MŒ‹E´‰‰U˜‰]´ÆEüc‰]äÆEüb‰UÜÆEüM´èÉşÿÆEügE¸‹M°PEìPèÅ# ÆEüh‹M°Pèø! ÆEügMìèœ! ÆEüM¸è›ĞşÿÆEü,ÿÿÿè9ÉşÿÆEü(ÿÿÿè*ÉşÿÆEüM èÉşÿÆEü0ÿÿÿèÉşÿÆEüàşÿÿÿĞÆEü MèóÈşÿ‹E°èå] Â V‹ñ‹N‹F;A$u‹Fÿpÿ1èÈÿÿöFt‹F€x< t	‹NPèD  ^Ãj$¸ÓèÃ] ‹ùƒeì MĞ‹GƒÀdPÿĞÇEü   _‹OEğSP‹qHƒÁDèìAÿÿ90t6‹ƒeğ ÇA@   ÆEüEğPƒÁDèë  ÆEüMğè  ÿw‹Oÿ3èè
  ‹uƒ& ÆEüÇEì   ÆEü MĞÿĞ‹Æèú\ Â U‹ìQQSV‹ñ3ÉWƒ~‹V‹F•Á3ÛM   ‰
;B$u	‹FÿpQë9öFt‹J‹;Át1‹H‰Y‹ ;Buóë"9Zu‹Ãë‹B‹ ‹@‹@¨t
Sj‹ÊècÇÿÿ‹N~WƒÁ0èpˆÿÿ‹NƒÁ4öFtè 8  ‹N9Y@u;ÇA@   ƒÁHèÛ6  ë*WEøPè}e  ‹N9Y@uWƒÁHèÜ6  ‹F9XLuÇ@@   öFt‹F8X<t	‹NPèµ
  _^[ÉÃU‹ìjÿh‚d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÇEü   NèéÆşÿÆEü NèİÆşÿƒMüÿ‹ÎèÒÆşÿ‹Môd‰    Y^ÉÃj¸E‚èÔ[ ‰Mğ‹U‹‰…Àtğÿ@ƒeü ‹B‰A…Àtğÿ@ÆEü‹B‰A‹B‰A‹B‰A…Àtğÿ@ÆEü‹B‰AƒMüÿ‹ÁèF[ Â U‹ìjÿhh‚d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèÿÿÿ‹Môd‰    YÉÃU‹ìjÿh™‚d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü NèíÅşÿƒMüÿNèáÅşÿ‹Môd‰    Y^ÉÃU‹ìjÿhÒ‚d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÇEü   Nè›ÅşÿÆEü NèÅşÿƒMüÿ‹Îè„Åşÿ‹Môd‰    Y^ÉÃU‹ìjÿh ƒd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü Nè‰ ƒMüÿ‹Îè6Åşÿ‹Môd‰    Y^ÉÃj¸Dƒè8Z ‰Mğ‹U‹‰…Àtğÿ@ƒeü ‹B‰A…Àtğÿ@ÆEü‹B‰A…Àtğÿ@ÆEü‹B‰A…Àtğÿ@ÆEü‹B‰A‹B‰A‹B‰AƒMüÿ‹Áè˜Y Â U‹ìjÿhgƒd¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèÕÿÿ‹Môd‰    YÉÃÌÌÌÌÌÌÌÌÌÌÌÌj$¸‹ƒèxY ‹ÙCdPMĞÿĞƒeü EPEìPK$èáB  ‹ ‹H‹CH‰Mğ‹Q,‹0‰Uì;ğt5‹~;ùtÿw,‹Êèî»ÿÿ„ÀtöÆG<t
jW‹Ëè¨  ‹6‹Mğ‹Uì;sHuËƒMüÿMĞÿĞèÀX Â j¸¿ƒèèX ƒeğ ‹E‹I‰…ÉtğÿAƒeü ÇEğ   èX Â ÌÌÌÌÌÌÌÌÌÌÌÌÌj$¸üƒè¨X ‹ñƒeğ FdPMĞÿĞ3ÿG‰}üEPEìPN$èB  ‹u‹ ‹@‹H,‰…ÉtğÿA‰}ğÆEü MĞÿĞ‹ÆèX Â j¸g„èDX ‹ñ‰uì3ÉÇÜY ‰N‰MüÇ_ ‰NÆEü‹E‰N‰F‹EˆNN‰Fè‚4  ÆEüN$‰MèEğÙîQPÙ]ğè=ÿÿÆEüND‰MèEğÙîQPÙ]ğèÏ@  ÆEüNdÿĞƒMüÿ‹Æè‰W Â ÌÌÌÌÌÌÌÌÌU‹ìV‹ñèÀ  öEth„   Vè5E YY‹Æ^]Â U‹ìjÿhŠ„d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒMüÿ‹ÿpVèOa  ‹jZèwÈşÿ‹Môd‰    Y^ÉÃj¸-…ègW ‹ù‰}ä‹u‰}Øƒg ÇÜY ƒeü EèP‹ÎÇ_ è%Ûÿÿ‹ÈÆEü‹‰Gƒ! ÆEüMèèÓÁşÿ‰wO‹F ‰G‹F$‰GÆGèL3  ÆEüO$‰MìEäÙîQPÙ]äèY<ÿÿÆEüOD‰MìEäÙîQPÙ]äè™?  ÆEü	OdÿĞÆEü
‹G‰EÜ…Àtğÿ@ÆEü‹G‰Eà…Àtğÿ@ÆEüEÜPEèPOèOˆ  ÆEüMàè5ÁşÿÆEü
MÜè)ÁşÿƒMüÿ‹ÇèV Â U‹ìjÿhe…d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü NèæÀşÿƒMüÿ‹ÎèÛÀşÿ‹Môd‰    Y^ÉÃj¸Ø…èİU ‹ù‰}ìÇ_ ÇEü   ‹O…Ét_ƒyu	è5Ûÿÿ„ÀuP‹GH‹0;ğtG‹Fƒx@u‹HD…Ét0è² ë)j PEğ‹ÏPè¥   ÆEü‹…Étè“ ÆEüMğè˜ ‹6;wHu¹‹GH‹0;ğt‹^…Ût‹ËèèÿÿjPSèãB YY‹6;wHuáÆEüOdÿ(ĞÆEüOD‰MğÆEüèøÁÿÿÆEüO$‰MğÆEüè¿öşÿÆEüOèoıÿÿÆEü OèÖ¿şÿƒMüÿÇÜY è¬T Ãj¸,†èÖT ‹Á‰Eğ3Ò‰Uü‰Uì‹}‰‰Uü‹uÇEì   8V<…§   ö„   ‹N0;H„’   ‹]…ÛuqRQ‹ÈèŒ   ‹Ø‹EğQ‹N,‰eè‹P‹Ä‰…ÉtğÿAÇEü   RQ‹N,‹Ä‰eä‰…ÉtğÿAÆEüEğSPÆEü èm  ƒÄÇEü   ‹ÏPè« ÆEü MğèO ë‹N,è‘²şÿ‹È‹Eğ‹@‹@ ÷áS‹ÇèÉS Â j$¸·†è%T ‹Ù‹u‰uÜ…ötğÿFƒeü MÜQMàQKè]  ‹}è€ u;ws‹{ƒMüÿMÜè”¾şÿ;{t‹Gé-  3À‰EÜÇEü   ‹ø8E„  ~h   €PÿsÿsQQ‰eØ‹ÌPQ‰eÔ‹Ä‰0…ötğÿÆEüÆEüèuÈÿÿÆEüQQ‰eÔ‹Ìj Q‰eè‹Ä‰0…ötğÿÆEüÆEüèLÈÿÿÆEüÆEüèßÑÿÿƒÄ ‰EØ…Àtğÿ@ÆEüEØPMÜè/¾şÿÆEüMØèİ½şÿ‰uä…ötğÿÆEü‹}Ü‰}è…ÿtğÿGÆEü	EäPEĞPKè»„  ÆEü
Mèè¡½şÿÆEüMäè•½şÿƒ{ u'Eä‰{P‹Ïè¹ÖÿÿÆEüKPèº½şÿÆEüMäèh½şÿƒMüÿMÜè\½şÿ‹ÇèOR Â j¸ô†èbR ‹Ù‹u‹}ötƒÿuF0ƒ8 tPEèN4Pè?[  ‰>ƒ~ t‹F‹ ‹@ƒx t
j W‹ÎèÂ¼ÿÿ…ÿuS!}ğ!}üEğPN0è/½şÿƒMüÿMğèİ¼şÿN4èU-  j_NH‰~@è9,  ƒeì ‰}üEìPNDèL ƒMüÿMìèğ ƒ~ u)V‹Ëèû   „ÀuEPKDèo-  ‹ÎèRäÿÿjPVè4? YYèYQ Â U‹ìQQW‹}‹Á‰Eü€< t>‹O,ÆG< ‹@HV‰Mø‹0;ğt)‹EüS‹^;ßtÿs,èR³ÿÿ‹Mø„À‹EütÆC< ‹6;pHuÜ[^_ÉÂ U‹ìQQ‹ESVW‹ù…Àt'‰EüO$EüPEøPè:  ‹ 9G(u3Àë‹@€x< u?‹GH‹]‹0‹S,‰Uü;ğt$‹N;Ët€y< t‹I,Rè—³ÿÿ„Àu‹Uü‹6;wHuÜ2À_^[ÉÂ °ëõU‹ìQS‹]‰MüötG€{< uA‹C0;At9VW‹yH‹7;÷t$‹Nöt;Ëtÿs,‹I,è<³ÿÿ„Àu‹6;÷uß‹Mü;qH_”À^ë2À[ÉÂ U‹ìƒìöESV‹ñW‰uôtp‹]€{< ug‹E;Ft_ötP‹Ëè¬»ÿÿ„ÀuN‹~HÆEÿ‹7ë/‹F‰Eøö t";Ãtÿs,‹H,èÃ²ÿÿ„Àtÿu‹Møèt»ÿÿ„Àu‹6;÷uÍ‹Eô;pH•ÀşÈ"Eÿë2À_^[ÉÂ j ¸1‡èÄO ‹ñƒeğ FdPMÔÿĞ3ÿG‰}ü‹Îÿuÿuÿuè±   ‰}ğÆEü MÔÿĞ‹EèLO Â U‹ìjÿhT‡d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿè   ‹Môd‰    YÉÃU‹ìjÿh…‡d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü NèkºşÿƒMüÿ‹Vè×P  ‹NjZè"Àşÿ‹Môd‰    Y^ÉÃjH¸ˆèO ‹Ù‰]Ğƒeü ‹E‹È‹u‹}‰E´ƒeÄ ‰EÔ‰uØ‰}Àèû+  ƒeü ÇEÄ   …ÿtÆ …ö„[  EØPEÌPK$è8  ‹ ;C(„@  ‹@2É‰EÌˆMß‹P,‹CH‰UØ‹8;ø„V  ‹Gƒ8 „7  ‹p,‹ÎRèK°ÿÿ„À„  ÿuØ‹Îèú°ÿÿ„À„ì   ‹G‹H0…ÉtDj Q‹Ä‰eÈ‰ğÿAÇEü   ÆEü Màè"ÃÿÿÇEü   ‹MÔPE¬Pè„D  ƒeü MàèÊ¸şÿ‹G‹@4‹0;ğ„‘   ‹]Ôj Q‹N‹Ä‰eÈ‰…ÉtğÿAÇEü   ÆEü MèèÇÂÿÿÇEü   ‹ËPE¸Pè*D  ƒeü Mèèp¸şÿ‹F€x t‹Fë
;pu‹ğ‹@€x tğ‹ğë‹ğ‹€y u‹‹ñ‹È€x tô‹G;p4…uÿÿÿ‹]Ğ‹Gö t€x< u‹@0‹UØ;Ct
±ˆMßë‹UØŠMß‹?;{H…²şÿÿ„É…Ì   EĞ‹ËPèôÿÿÇEü   ‹0ÆEü MĞèĞ·şÿ…öt/Eè‹ËPè©ĞÿÿÇEü   ‹uÔ‹ÎPE¸PèYC  ƒeü MèèŸ·şÿë‹uÔ‹EÌ€x< tm‹EÀ…ÀtÆ ‹K‹‰EØ;ÁtW‹@j Q‰eÈ‹Ì‰…Àtğÿ@ÇEü
   ÆEü Mèè‹ÁÿÿÇEü   ‹ÎPE¸PèîB  ƒeü Mèè4·şÿMØè:  ‹EØ;Cu©‹EÔèL Â j8¸ˆè]L ‹ù‹]ƒeà ‹U‹K€y
 „<  ;_„-  EçÆEç PRE¼‹ÏPè	ıÿÿ3Ò‰Uü8Uç…±   9UÄ„¨   RQ‹O‹Ä‰eÜ‰…ÉtğÿAÆEüˆUüMèèÕÀÿÿÆEüEè‹uÀM¼PEÜÇEà   Pè>4  90t‹G‹@#E;Eu3À@ˆEçë3ÀÆEç @ƒeü ‰Eàƒàş‰EàÆEü MèèE¶şÿ€}ç u9‹EÀ‹0;ğtj ÿv‹ÏèI÷ÿÿ‹@#E;Et‹6;uÀuâ‹G…Àt‹@#E;Eu
‹wë$‹vë‹GMÜÿuPÿ0èB  ‹EÜƒÄ;Gt‹pƒMüÿM¼è©ûÿÿ‹Æë;ƒMüÿM¼è™ûÿÿ‹K€y
 u$‹O…Ét‹W‹B€x
 t;Út9Yu€y) ‹Ât‹Ãè‡J Â ÌÌj,¸ÔˆèÌJ ‹ù‹u‹G#Æ;Æ„µ   Wè¼% ‹Èèµ. ƒeÔ ‹Øƒeü MØh|L èu¶şÿÆEüEØPMÌè‘¨şÿÆEüQQ‹Ì‰eÈQ‹Èè»ÿÿÆEüEÔPVÆEü‹×MĞèÑşÿƒÄÆEü‹…Étè1 ÆEüMĞè6 ÆEüMÌèâ´şÿÆEü MØèÚµşÿ‹EÔS‹@‰è % ‹Èèy' ƒMüÿMÔèµ´şÿèªI Â ÌÌÌÌÌj¸‰è¸I j(è\7 Y‹È‰Mğ3À‰EüÇÜY ‰AÆEüÙE‰AˆA‹E‰A‹EÇü^ ‰AÙYÙEÙYÙEÙY ÙEÙY$ƒMüÿ‹Áè'I ÃÌÌÌÌÌÌÌÌÌj¸‰èHI j(èì6 Y‹È‰Mğƒeü ƒa ÇÜY ÆEü‹EÇü^ ‰AÆAƒMüÿ‹Áè×H ÃÌÌÌÌÌÌÌÌÌj¸uvèøH ‹ñÇü^ ƒeü ƒ~ tÿvèJ&ÿÿƒf YƒMüÿöEÇÜY t
j(Vè^6 YY‹ÆèH Â Ìj¸>‰è¨H ¿”ÊW‰}ğÿÀĞƒeü ‹5ÀÉ…öu"j$è/6 Y‰EìÆEü‹ÈèÒ ‹ğÆEü ‰5ÀÉƒMüÿWÿ¼Ğÿu‹ÎÿuèZ èH ÃÌÌÌÌÌÌÌh˜   ¸‰‹èiH ‹U‹E‹]‹M‰•\ÿÿÿƒ¥pÿÿÿ ‰…|ÿÿÿ‰E€‹E‰…xÿÿÿ‰…`ÿÿÿ‹E‰M„‰•hÿÿÿ‰EŒ…Û„õ  …É„í  …Àu!!EüÇ…pÿÿÿ   ‹Âè©G ÃEÀPèËÿÿ‹ğÇEü   EÈP‹ËèyËÿÿÆEü‹8‹6ÆEüMÈè}²şÿƒeü MÀèq²şÿ;şu6‹…xÿÿÿ‹Ë‹U„‹µhÿÿÿP‹…|ÿÿÿP‹EŒPRVè1Éÿÿƒeü Ç…pÿÿÿ   ‹Æëƒ3ÿ‰}”ÇEü   öCtYjEˆ‹ËPèÈÿÿÆEü	EˆQ‹Ì‰eÌPè=¶ÿÿÆEü
EPÆEü	M”è	 ÆEüM”Pè|
 ÆEü	Mè 
 ÆEüMˆè
 ‹u„‹FÑè¨tYjEˆ‹ÎPè+ÈÿÿÆEüEˆQ‹Ì‰eÌPèØµÿÿÆEüEPÆEüM”è¤
 ÆEüM”Pè
 ÆEüMè»	 ÆEüMˆè¯	 ‰]ÌKğÿÆEüV‰uÄğÿÆEü‹FÑèöC„%  ¨‰]ÜEÜ‰E€„‹   ğÿCÆEü‰uàğÿFÆEü‹EŒ‰Eä‹…|ÿÿÿ‰Eè‹…xÿÿÿ‰EìÆEü‰}¼ÆEüMÜè“z  ‰E¼ÆEüMàèà°şÿÆEüMÜèÔ°şÿÆEüE˜PEPM”è ÆEüM”PèK	 ÆEüMèï é  ğÿÆEü‹…|ÿÿÿ‰Eà‰uäğÿÆEü‹EŒ‰Eè‹…xÿÿÿ‰EìÆEü‰}¼ÆEüMÜè³z  ‰E¼ÆEüMäèW°şÿÆEüMÜèK°şÿÆEü E˜PEPM”è
 ÆEü!M”PèÂ ÆEü Mèf é•   ¨„   EÜ‰]Ü‰E€ğÿÆEü#‹…|ÿÿÿ‰Eà‰uäğÿÆEü$‹EŒ‰Eè‹…xÿÿÿ‰EìÆEü%‰}¼ÆEü&MÜèƒz  ‰E¼ÆEü'Mäè½¯şÿÆEüMÜè±¯şÿÆEü)E˜PEPM”èõ	 ÆEü*M”Pè( ÆEü)MèÌ ÆEüM˜èË¶şÿéO  ‰]ğÿÆEü,‰µlÿÿÿğÿÆEü-‹E ‹ğ‹}Œ‰Eˆ…Àu‹Ç¯C Pè¹Õşÿ3Ò÷s Y‰E ‹ğ‰Eˆ;şs‹÷ÿs VQQ‹Ä‰¥dÿÿÿP‹ËèÿÇÿÿÆEü.ÆEü-èÒÄÿÿƒÄ‰EŒ…Àtğÿ@ÆEü/‹U„‹K ‹R èÆA  3Ò‹MŒ÷s ‰…tÿÿÿ;q$v‹q$;şw‹÷ë‹Æ3Ò÷µtÿÿÿ+ò‹…|ÿÿÿj Vj QP…tÿÿÿ‰µdÿÿÿSPèxûÿÿƒÄÆEü0M”Pè( ÆEü/tÿÿÿèÉ +ş‰½tÿÿÿ„‰   EˆP…tÿÿÿP…dÿÿÿP…`ÿÿÿP…lÿÿÿPE€PEPEŒPMĞè[  ÆEü1ƒe¼ ÆEü2MĞèLy  ‰E¼ÆEü/MĞè  ÆEü3E˜PE„PM”è` ÆEü4M”Pè“ ÆEü3M„è7 é“   EÜ‰…`ÿÿÿ‹EŒ‰EÜğÿ@ÆEü6‹E„‰Eàğÿ@ÆEü7‹…xÿÿÿ‰Eä‹E ‰uè‰EìÆEü8ƒe¼ ÆEü9MÜèCy  ‰E¼ÆEü:Màè­şÿÆEü/MÜè„­şÿÆEü<E˜PE€PM”èÈ ÆEü=M”Pèû ÆEü<M€èŸ ÆEü/M˜è´şÿÆEü-MŒè?­şÿÆEü,lÿÿÿè0­şÿÆEüMè$­şÿ‹hÿÿÿE”PèM±ÿÿÇ…pÿÿÿ   ÆEüMÄèÿ¬şÿÆEüMÌèó¬şÿÆEü M”è/ ‹…hÿÿÿé(úÿÿhœP MØè’ÃşÿÇEü   ºW €MØèW«ÿÿÌj<¸ŒèşA ‹ù‹EMĞ‰E¼ƒeÄ h|L ‰EÈèÁ­şÿÇEü   EĞPMÌèÚŸşÿÆEüMèQ‹ÈèX²ÿÿÆEüMÌèd¬şÿÆEüMĞè\­şÿ‹7Eèÿv ÿv$QQ‹Ì‰eÌPè´ÿÿÆEü‹FPÆEüèÇÀÿÿ‹ØƒÄ‰]À…ÛtğÿCÆEüEè‹wÿv ÿv$QQ‹Ì‰e¸PèÊ³ÿÿÆEü	‹FPÆEüè‰ÀÿÿƒÄ‰EÌ…Àtğÿ@ÆEü
‹Ëÿw‹uÈÿwÿwPVè²ÂÿÿÇEÄ   ÆEüMÌè·«şÿÆEüMÀè««şÿƒeü MèèŸ«şÿ‹Æè’@ Â j¸hŒè¥@ ‹Ùƒeè 3Ò‹s‹C‹{‹Kø¯F ÿsÿs÷q CPQWEìVPè.øÿÿÇEü   Eğÿsÿsÿsÿsj ÿ3PèøÿÿÆEüƒÄ4Eì‰eä‹ÌPèY¯ÿÿÆEüÿuÆEüMğè& ÇEè   ÆEüMğèC ÆEü Mìè7 ‹EèÌ? Â j¸¡Œèô? ‰Mğ‹E‹ ‰…Àtğÿ@ƒeü ‹E‹ ‰A…Àtğÿ@ÆEü‹E‹ ‰A‹E‹ ‰A…Àtğÿ@ÆEü‹E‹ ‰A‹E‹ ‰A‹E ‹ ‰A‹E$‹ ‰AƒMüÿ‹ÁèL? Â  U‹ìjÿhÏŒd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü Nè/ªşÿƒMüÿ‹Îè$ªşÿ‹Môd‰    Y^ÉÃU‹ìjÿhd¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÇEü   NèŞ©şÿÆEü NèÒ©şÿƒMüÿ‹ÎèÇ©şÿ‹Môd‰    Y^ÉÃÌh¸   ¸èù> ‹E‹]‰…|ÿÿÿ‹E‰…<ÿÿÿƒ¥lÿÿÿ ‰…pÿÿÿÇEü   ‹u‹FŠ „Àt1‹ÎèÅºÿÿ‰Eˆ…Àtğÿ@ÆEüEˆPMè˜©şÿÆEüMˆèF©şÿ‹u‹}‹GŠ „Àt4‹Ïèˆºÿÿ‰Eˆ…Àtğÿ@ÆEüEˆPMè[©şÿÆEüMˆè	©şÿ‹}‹u‹V;W…™  ‹F‹Lü‹…|ÿÿÿ¯H ‹G‹Dü¯C ;È…b  ƒúv‹GJÿ‹VPèpœşÿƒÄ„À„C  E€‹ÎP…tÿÿÿPè|œşÿ„ÀtaEì‹ÏPE„Pèiœşÿ„ÀtN‹µpÿÿÿj ÿu€ÿu„Sÿµtÿÿÿÿµ|ÿÿÿVèBõÿÿƒÄÇ…lÿÿÿ   ÆEüMèQ¨şÿÆEü MèE¨şÿ‹Æè8= Ã‹ÎèÊ›şÿ‰…hÿÿÿ‹ËEèPèÁÿÿ‹ğÆEüEà‹|ÿÿÿPèøÀÿÿÆEü‹8‹6ÆEüMàèü§şÿÆEüMèèğ§şÿ;şuM‹EQ‰eì‹Ì‰…Àtğÿ@ÆEü‹EQ‰¥xÿÿÿ‹Ì‰…Àtğÿ@ÆEü‹µpÿÿÿSVÆEü‹|ÿÿÿè<¿ÿÿé8ÿÿÿƒeŒ ÆEü‹µ|ÿÿÿöFtYjEˆ‹ÎPèö½ÿÿÆEüEˆQ‹Ì‰eìPè£«ÿÿÆEüE€PÆEüMŒèo  ÆEüMŒPèâÿ  ÆEüM€è†ÿ  ÆEüMˆèzÿ  ‹CÑè¨tYjEˆ‹ËPè”½ÿÿÆEüEˆQ‹Ì‰eìPèA«ÿÿÆEüE€PÆEüMŒè  ÆEüMŒPè€ÿ  ÆEüM€è$ÿ  ÆEüMˆèÿ  ‰uˆ…ötğÿFÆEüC‰dÿÿÿ‰…tÿÿÿ…Ûtğÿ ë‰…tÿÿÿÆEüöF„   ‹CÑè¨„²   ‰µ@ÿÿÿ…@ÿÿÿ‰Eì…ötğÿFÆEü‰Dÿÿÿ…ÛtğÿCÆEü‹E‰…Hÿÿÿ…Àtğÿ@ÆEü‹E‰…Lÿÿÿ…Àtğÿ@ÆEüƒeÜ ÆEü@ÿÿÿè,r  ‰EÜÆEü@ÿÿÿè`ÿÿÆEüE¸PE€PMŒèP  ÆEüMŒPèƒş  ÆEüM€è'ş  ÆEüM¸ëy…hÿÿÿPEPEP…dÿÿÿPEˆPMÈèF  ÆEü ƒe´ ÆEü!MÈèr  ‰E´ÆEüMÈèå ÿÿÆEü"EPE€PMŒèÕÿ  ÆEü#MŒPèş  ÆEü"M€è¬ı  ÆEüMè«¬şÿ‹pÿÿÿEŒPè©ÿÿÇ…lÿÿÿ   ÆEüdÿÿÿè0¥şÿÆEüMˆè$¥şÿÆEüMŒè`ı  ÆEüMè¥şÿÆEü Mè ¥şÿ‹…pÿÿÿé²üÿÿh|L MÈè¦şÿÆEü%EÈjÿv M„ÿµhÿÿÿPè(˜şÿÆEü&QQ‹Ì‰eìQ‹Èè¢ªÿÿÆEü'QQ‹Ä‰¥xÿÿÿP‹ÎèŒ½ÿÿÆEü(ÆEü&è¿¹ÿÿ‹øƒÄ‰}€…ÿtğÿGÆEü*M„è{¤şÿÆEü,MÈès¥şÿ‹Eƒe„ QM„QÿpDÿÿÿè€ÿÿÆEü-‹Ej ÿpÿµDÿÿÿÿpj ÿpèNµÿÿ‹ÈƒÄ‰|ÿÿÿQ‰U„…Étğÿë‰U„ÆEü.Q‰eì‹Ä‰…ÉtğÿÆEü/‹EQ‰eä‹Ì‰…Àtğÿ@ÆEü0…xÿÿÿWPÆEü.‹Îèp»ÿÿÆEü1MŒPècü  ÆEü.xÿÿÿèü  ‹CÑè¨„*  ‰xÿÿÿ…Ût	‹…tÿÿÿğÿ ÆEü2…Pÿÿÿ‰Eä‰½Pÿÿÿ…ÿtğÿGÆEü3‹…|ÿÿÿ‰…Tÿÿÿ…Àt‹E„ğÿ ÆEü4‰Xÿÿÿ…ÛtğÿCÆEü5‹E‰…\ÿÿÿ…Àtğÿ@ÆEü7ƒe´ ÆEü8Pÿÿÿèp  ‰E´ÆEü2PÿÿÿèkşşÿÆEü9E‹µpÿÿÿMŒPVèXı  Ç…lÿÿÿ   ÆEü2Mè=ªşÿÆEü.xÿÿÿèÛ¢şÿÆEü-|ÿÿÿèÌ¢şÿÆEü,Dÿÿÿè5£şÿÆEüM€è±¢şÿÆEüdÿÿÿè¢¢şÿÆEüMˆè–¢şÿÆEüMŒèÒú  é(úÿÿh|L MÈè§£şÿÆEü;EÈjÿv xÿÿÿÿµhÿÿÿPèµ•şÿÆEü<QQ‹Ì‰eäQ‹Èè/¨ÿÿÆEü=QQ‹Ä‰e„P‹Ëè»ÿÿÆEü>ÆEü<èO·ÿÿ‹ğƒÄ‰uìF‰E„…ötğÿ ë‰E„ÆEü@xÿÿÿèş¡şÿÆEüBMÈèö¢şÿjj‹Îè/¸ÿÿ‰tÿÿÿ…ÛtğÿCÆEüC…Pÿÿÿ‰Eä‰½Pÿÿÿ…ÿtğÿGÆEüD‰µTÿÿÿ…ötğÿFÆEüE‹…hÿÿÿ‰…XÿÿÿÆEüFƒe´ ÆEüGPÿÿÿèçn  ‰E´ÆEüHTÿÿÿès¡şÿÆEüCPÿÿÿèd¡şÿÆEüJEP…xÿÿÿPMŒè¥û  ÆEüKMŒPèØù  ÆEüJxÿÿÿèyù  ÆEüCMèx¨şÿ‰uĞEĞ‰Eä…öt‹E„ğÿ ÆEüM‰]Ô…ÛtğÿCÆEüN‹…|ÿÿÿ‰EØ…Àtğÿ@ÆEüO‹E‰EÜ…Àtğÿ@ÆEüQƒe´ ÆEüRMĞèˆn  ‰E´ÆEüCMĞèüşÿÆEüSE‹µpÿÿÿMŒPVèúú  Ç…lÿÿÿ   ÆEüCMèß§şÿÆEüBtÿÿÿè} şÿÆEü.Mìé‘ıÿÿhèP MÈè'·şÿÆEüëh¼P MÈè·şÿÆEüºW €MÈè©ªşÿÌjP¸¼èƒ5 ‹ñ‰uÀ‹EMØ‰E°ƒe¸ h|L ‰E¼èC¡şÿ3ÿG‰}ü3Ò‹‹F‹^W¯A ‰MÄMÔÿs ÷s PEØPèD“şÿÆEüQQ‹Ì‰eÌQ‹Èè¾¥ÿÿÆEüQQ‹Ä‰eÈP‹Ëè«¸ÿÿÆEüÆEüèŞ´ÿÿ‹ØƒÄ‰]Ğ…ÛtğÿCÆEüMÔèšŸşÿÆEüMØè’ şÿWj‹ËèÌµÿÿ‹^EÔƒeÔ QPÿsM¤è˜ÿÿÆEü	‹Fj ÿpÿu¤ÿpj ÿsèi°ÿÿ‹øƒÄ‰}Ìw…ÿtğÿÆEü
Q‰eÈ‹Ä‰8…ÿtğÿÆEüÿuĞQ‰e´‹Ä‰…ÛtğÿCÆEüEÔÿuÄPÆEü
èIõÿÿƒÄÆEü‹…Étè&ü  ÆEü
MÔè+÷  ‹UÀQ‹Ä‰e´‹J‰…ÉtğÿAÆEüQ‰eÈ‹Ä‰8…ÿtğÿÆEüÿr‹u¼VÆEü
‹MĞè;¶ÿÿÇE¸   ÆEü	MÌèşÿÆEüM¤èüşÿÆEü MĞèxşÿ‹Æèk3 Â j¸Dƒè~3 ‰Mğ‹E‹ ‰…Àtğÿ@ƒeü ‹E‹ ‰A…Àtğÿ@ÆEü‹E‹ ‰A…Àtğÿ@ÆEü‹E‹ ‰A…Àtğÿ@ÆEü‹E‹ ‰AƒMüÿ‹Áèâ2 Â ÌÌh  ¸‹’è93 ‹M‹u‹]‹E$‰Tÿÿÿ‹M‰Xÿÿÿ‹M(‰Dÿÿÿ‹M‰èşÿÿƒ¥8ÿÿÿ ‰<ÿÿÿ‹M‰,ÿÿÿ‰0ÿÿÿ‹M ‰4ÿÿÿ‰(ÿÿÿ‹N‰Lÿÿÿ‰…Hÿÿÿ‰µPÿÿÿ‰@ÿÿÿ…É„¹   ƒ{ „¯   ‹8‹…Tÿÿÿ‹Vp¯Vl‹H¯N|‹@¯Fx‹µTÿÿÿ¯úÈ‹‹µ@ÿÿÿ¯Â‹•XÿÿÿÁïÁèÈ‹B¯C|ñ‹Kp¯Kl¯
ÁéÈ‹B¯Cx‹SÈ‹…Pÿÿÿÿp|
‹Hÿÿÿÿpxÿs|ÿsxÿqÿq‹HTWVèñ/  ‹µ<ÿÿÿƒÄ ƒ& ƒeü Ç…8ÿÿÿ   é  Eà‹ËPè’µÿÿ‹ğÇEü   Eè‹PÿÿÿPèzµÿÿÆEü‹8‹6ÆEüMèè~œşÿƒeü Màèrœşÿ‹Pÿÿÿ;şu1ÿµ4ÿÿÿ‹µTÿÿÿÿµ,ÿÿÿÿµXÿÿÿVÿµHÿÿÿ‹µ<ÿÿÿSVè´¾ÿÿéoÿÿÿƒy „¬  ƒeì ÇEü   ‹…Dÿÿÿ…Àt
‹ğ}”¥¥¥ë%‹KTE”P‹Cp¯ClP‹…Hÿÿÿÿp‹ÿpè{–ÿÿƒÄ‹µXÿÿÿ}Ğ¥¥¥‹µTÿÿÿ}Ä¥¥¥‹µHÿÿÿ}¬¥¥¥ƒ¥Xÿÿÿ ÆEü…XÿÿÿPEÜ‹ËPE¬PU”è•ÿÿ‹µXÿÿÿƒÄ‹Îˆ…_ÿÿÿjjèÏ±ÿÿ3À}¸«««E”PEÜPj E¸PVÿµ,ÿÿÿEÄPÿµPÿÿÿ…TÿÿÿPè\ıÿÿƒÄ$ÆEü	‰Hÿÿÿ…ÛtğÿCÆEü
…øşÿÿ‰…0ÿÿÿ‰µøşÿÿ…ötğÿFÆEü‰üşÿÿ…ÛtğÿCÆEüuÜ½ ÿÿÿ‹…4ÿÿÿ¥¥¥u¸½ÿÿÿ¥¥¥uĞ½ÿÿÿ¥¥¥‰…$ÿÿÿÆEüƒe„ ÆEüøşÿÿèòh  ‰E„ÆEüüşÿÿè²šşÿÆEü
øşÿÿè£šşÿÆEü…`ÿÿÿP…LÿÿÿPTÿÿÿèŞô  ÆEüTÿÿÿPèó  ÆEüLÿÿÿè¯ò  ÆEü
`ÿÿÿè«¡şÿQ…Tÿÿÿ‰¥0ÿÿÿ‹ÌPè{ÿÿÆEü…DÿÿÿPÆEü
MìèDó  ÆEüMìPè·ò  ÆEü
DÿÿÿèXò  €½_ÿÿÿ t‹KT‹DØDÌ‹…Pÿÿÿ‹HT‹DØDÀÆEü	HÿÿÿèÜ™şÿÆEüTÿÿÿèò  ÆEüXÿÿÿè¾™şÿ€½_ÿÿÿ …ìıÿÿ‹<ÿÿÿEìPèÚÿÿÇ…8ÿÿÿ   ÆEü MìèÔñ  ‹…<ÿÿÿéè  ‹…Dÿÿÿ…Àt
‹ğ}Ü¥¥¥ë+EÜP‹Ap¯Al‹ITP‹…Hÿÿÿÿp‹ÿpèÚ“ÿÿ‹PÿÿÿƒÄƒeì ÇEü   }¸‹µHÿÿÿEìPE P¥E¸PUÜ¥¥èŒ’ÿÿ‹Tÿÿÿ}Ğ‹ñŠØ3ÀƒÄ¥j ÿµ,ÿÿÿ¥¥‹µXÿÿÿ}Ä¥¥¥}ˆ«««EˆPQ‹PÿÿÿE Pÿuì…@ÿÿÿPèB»ÿÿÆEü„Û…  ‹Lÿÿÿ‰Lÿÿÿ…ÉtğÿAÆEü}¬‹µXÿÿÿ…ìşÿÿ‰…0ÿÿÿ‹Eì‰…ìşÿÿ¥¥¥…Àtğÿ@ÆEüuˆ½ğşÿÿ¥¥¥‰üşÿÿ…ÉtğÿAÆEüu¬‹…4ÿÿÿ½ ÿÿÿ¥¥¥u ½ÿÿÿ¥¥¥‰…ÿÿÿuÜ½ÿÿÿ¥¥¥ÆEüƒe„ ÆEüìşÿÿèıf  ‰E„ÆEüüşÿÿè˜şÿÆEüìşÿÿèó—şÿÆEü…`ÿÿÿ‹µ<ÿÿÿ@ÿÿÿPVè.ò  Ç…8ÿÿÿ   ÆEü`ÿÿÿèŸşÿÆEüLÿÿÿéó   ‹…Pÿÿÿ‰…Dÿÿÿ…Àtğÿ@ÆEü!‹Lÿÿÿ‰Lÿÿÿ…ÉtğÿAÆEü"ƒìh‹HT}¬‹µXÿÿÿ‰¥4ÿÿÿ‹DœDÌDÀ‹ÌEÜ¥P…(ÿÿÿP…0ÿÿÿ¥PE PE¬¥PEˆPEìPE¸PEÄP…LÿÿÿPEĞP…DÿÿÿPè/  ÆEü#ÆEü"`ÿÿÿèĞ*  ÆEü$@ÿÿÿ‹µ<ÿÿÿPVèEñ  Ç…8ÿÿÿ   ÆEü"`ÿÿÿè'şÿÆEü!LÿÿÿèÅ–şÿÆEüDÿÿÿè¶–şÿÆEü@ÿÿÿèïî  ÆEü Mìè›–şÿ‹Æè+ Ãj¸hŒè£+ ‹ùƒeè w\VG PÿwXGPÿwGÿwTPÿ7EìPèeøÿÿ3ÛC‰]üGHVPÿwXG<PÿwG0j Pÿw,EğPè>øÿÿƒÄHÆEüEìQ‹Ì‰eäPèXšÿÿÆEüÿuÆEüMğè%ï  ‰]èˆ]üMğèGî  ÆEü Mìè;î  ‹EèĞ* Â j¸Ñ’èø* ‰Mğ‹E‹ ‰…Àtğÿ@ƒeü y‹u‹E¥‹ ¥¥‰A…Àtğÿ@ÆEüy‹u‹E¥‹ ¥¥‹uy ¥¥¥‰A,…Àtğÿ@ÆEüy0‹u ‹E,¥‹ ‰AT‹E0¥‹ ¥‹u$y<‰AX¥¥¥‹u(yH¥¥¥‹u4y\¥¥¥ƒMüÿ‹Áè)* Â0 U‹ìjÿhÿ’d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü Nè•şÿƒMüÿ‹Îè•şÿ‹Môd‰    Y^ÉÃU‹ìjÿh8“d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÇEü   N,è»”şÿÆEü Nè¯”şÿƒMüÿ‹Îè¤”şÿ‹Môd‰    Y^ÉÃÌÌÌÌÌÌÌÌÌÌÌÌÌÌj(¸Ä“è˜) ‹}EÌ3öVW‰uğ‹OPè²Ùÿÿ3ÛC‰]ü9uÔuG‹OEìPèwĞÿÿÆEü‹0ˆ]üMìè>”şÿ…öuÿu‹Mè÷›ÿÿ‰]ğéî   ÿu‹Oè­ÿÿ‰]ğéÛ   9]Ôu‹EĞ‹M‹ ƒÀPèÆ›ÿÿ‰]ğ‰uüé¾   ÿuEìPMÌè£  ‹uĞ90tÿu‹Mèš›ÿÿ‰]ğé‘   ‹>;ştNEìOPè0œÿÿÆEü‹ÈèÈÿÿŠØÆEüMìèŸ“şÿ„Ûu‹?;şuÑ‹uĞ;şt‹MƒÇWèJ›ÿÿÇEğ   ë@3ÛCÿuMìVÿ6è(  ‹EìƒÄ‹MĞ;Át‹MƒÀPè›ÿÿ‰]ğë‹‹MƒÀPè›ÿÿ‰]ğƒeü MÌèÙÿÿ‹Eè
( ÃÌÌÌÌÌÌÌÌÌÌÌÌj¸ï“è(( ‹MEğPèx›ÿÿƒeü ‹ ‹pvpslld  $11,%ymm5,%ymm5
        andnl   %ebx,%r11d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r11d,%r14d
        vpxor   %ymm6,%ymm4,%ymm4
        leal    (%rcx,%r12,1),%ecx
        xorl    %r14d,%r13d
        movl    %edx,%esi
        vpsrld  $10,%ymm7,%ymm6
        rorxl   $22,%edx,%r12d
        leal    (%rcx,%r13,1),%ecx
        xorl    %r8d,%esi
        vpxor   %ymm5,%ymm4,%ymm4
        rorxl   $13,%edx,%r14d
        rorxl   $2,%edx,%r13d
        leal    (%r10,%rcx,1),%r10d
        vpsrlq  $17,%ymm7,%ymm7
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 80-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r8d,%r15d
        vpaddd  %ymm4,%ymm1,%ymm1
        xorl    %r13d,%r14d
        leal    (%rcx,%r15,1),%ecx
        movl    %r11d,%r12d
        vpxor   %ymm7,%ymm6,%ymm6
        addl    40+128(%rsp),%ebx
        andl    %r10d,%r12d
        rorxl   $25,%r10d,%r13d
        vpsrlq  $2,%ymm7,%ymm7
        rorxl   $11,%r10d,%r15d
        leal    (%rcx,%r14,1),%ecx
        leal    (%rbx,%r12,1),%ebx
        vpxor   %ymm7,%ymm6,%ymm6
        andnl   %eax,%r10d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r10d,%r14d
        vpshufd $132,%ymm6,%ymm6
        leal    (%rbx,%r12,1),%ebx
        xorl    %r14d,%r13d
        movl    %ecx,%r15d
        vpsrldq $8,%ymm6,%ymm6
        rorxl   $22,%ecx,%r12d
        leal    (%rbx,%r13,1),%ebx
        xorl    %edx,%r15d
        vpaddd  %ymm6,%ymm1,%ymm1
        rorxl   $13,%ecx,%r14d
        rorxl   $2,%ecx,%r13d
        leal    (%r9,%rbx,1),%r9d
        vpshufd $80,%ymm1,%ymm7
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 96-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %edx,%esi
        vpsrld  $10,%ymm7,%ymm6
        xorl    %r13d,%r14d
        leal    (%rbx,%rsi,1),%ebx
        movl    %r10d,%r12d
        vpsrlq  $17,%ymm7,%ymm7
        addl    44+128(%rsp),%eax
        andl    %r9d,%r12d
        rorxl   $25,%r9d,%r13d
        vpxor   %ymm7,%ymm6,%ymm6
        rorxl   $11,%r9d,%esi
        leal    (%rbx,%r14,1),%ebx
        leal    (%rax,%r12,1),%eax
        vpsrlq  $2,%ymm7,%ymm7
        andnl   %r11d,%r9d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r9d,%r14d
        vpxor   %ymm7,%ymm6,%ymm6
        leal    (%rax,%r12,1),%eax
        xorl    %r14d,%r13d
        movl    %ebx,%esi
        vpshufd $232,%ymm6,%ymm6
        rorxl   $22,%ebx,%r12d
        leal    (%rax,%r13,1),%eax
        xorl    %ecx,%esi
        vpslldq $8,%ymm6,%ymm6
        rorxl   $13,%ebx,%r14d
        rorxl   $2,%ebx,%r13d
        leal    (%r8,%rax,1),%r8d
        vpaddd  %ymm6,%ymm1,%ymm1
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 112-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ecx,%r15d
        vpaddd  32(%rbp),%ymm1,%ymm6
        xorl    %r13d,%r14d
        leal    (%rax,%r15,1),%eax
        movl    %r9d,%r12d
        vmovdqa %ymm6,32(%rsp)
        leaq    -64(%rsp),%rsp
.cfi_escape     0x0f,0x05,0x77,0x38,0x06,0x23,0x08

        pushq   64-8(%rsp)
.cfi_escape     0x0f,0x05,0x77,0x00,0x06,0x23,0x08
        leaq    8(%rsp),%rsp
.cfi_escape     0x0f,0x05,0x77,0x78,0x06,0x23,0x08
        vpalignr        $4,%ymm2,%ymm3,%ymm4
        addl    0+128(%rsp),%r11d
        andl    %r8d,%r12d
        rorxl   $25,%r8d,%r13d
        vpalignr        $4,%ymm0,%ymm1,%ymm7
        rorxl   $11,%r8d,%r15d
        leal    (%rax,%r14,1),%eax
        leal    (%r11,%r12,1),%r11d
        vpsrld  $7,%ymm4,%ymm6
        andnl   %r10d,%r8d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r8d,%r14d
        vpaddd  %ymm7,%ymm2,%ymm2
        leal    (%r11,%r12,1),%r11d
        xorl    %r14d,%r13d
        movl    %eax,%r15d
        vpsrld  $3,%ymm4,%ymm7
        rorxl   $22,%eax,%r12d
        leal    (%r11,%r13,1),%r11d
        xorl    %ebx,%r15d
        vpslld  $14,%ymm4,%ymm5
        rorxl   $13,%eax,%r14d
        rorxl   $2,%eax,%r13d
        leal    (%rdx,%r11,1),%edx
        vpxor   %ymm6,%ymm7,%ymm4
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 128-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ebx,%esi
        vpshufd $250,%ymm1,%ymm7
        xorl    %r13d,%r14d
        leal    (%r11,%rsi,1),%r11d
        movl    %r8d,%r12d
        vpsrld  $11,%ymm6,%ymm6
        addl    4+128(%rsp),%r10d
        andl    %edx,%r12d
        rorxl   $25,%edx,%r13d
        vpxor   %ymm5,%ymm4,%ymm4
        rorxl   $11,%edx,%esi
        leal    (%r11,%r14,1),%r11d
        leal    (%r10,%r12,1),%r10d
        vpslld  $11,%ymm5,%ymm5
        andnl   %r9d,%edx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%edx,%r14d
        vpxor   %ymm6,%ymm4,%ymm4
        leal    (%r10,%r12,1),%r10d
        xorl    %r14d,%r13d
        movl    %r11d,%esi
        vpsrld  $10,%ymm7,%ymm6
        rorxl   $22,%r11d,%r12d
        leal    (%r10,%r13,1),%r10d
        xorl    %eax,%esi
        vpxor   %ymm5,%ymm4,%ymm4
        rorxl   $13,%r11d,%r14d
        rorxl   $2,%r11d,%r13d
        leal    (%rcx,%r10,1),%ecx
        vpsrlq  $17,%ymm7,%ymm7
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %eax,%r15d
        vpaddd  %ymm4,%ymm2,%ymm2
        xorl    %r13d,%r14d
        leal    (%r10,%r15,1),%r10d
        movl    %edx,%r12d
        vpxor   %ymm7,%ymm6,%ymm6
        addl    8+128(%rsp),%r9d
        andl    %ecx,%r12d
        rorxl   $25,%ecx,%r13d
        vpsrlq  $2,%ymm7,%ymm7
        rorxl   $11,%ecx,%r15d
        leal    (%r10,%r14,1),%r10d
        leal    (%r9,%r12,1),%r9d
        vpxor   %ymm7,%ymm6,%ymm6
        andnl   %r8d,%ecx,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%ecx,%r14d
        vpshufd $132,%ymm6,%ymm6
        leal    (%r9,%r12,1),%r9d
        xorl    %r14d,%r13d
        movl    %r10d,%r15d
        vpsrldq $8,%ymm6,%ymm6
        rorxl   $22,%r10d,%r12d
        leal    (%r9,%r13,1),%r9d
        xorl    %r11d,%r15d
        vpaddd  %ymm6,%ymm2,%ymm2
        rorxl   $13,%r10d,%r14d
        rorxl   $2,%r10d,%r13d
        leal    (%rbx,%r9,1),%ebx
        vpshufd $80,%ymm2,%ymm7
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 160-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r11d,%esi
        vpsrld  $10,%ymm7,%ymm6
        xorl    %r13d,%r14d
        leal    (%r9,%rsi,1),%r9d
        movl    %ecx,%r12d
        vpsrlq  $17,%ymm7,%ymm7
        addl    12+128(%rsp),%r8d
        andl    %ebx,%r12d
        rorxl   $25,%ebx,%r13d
        vpxor   %ymm7,%ymm6,%ymm6
        rorxl   $11,%ebx,%esi
        leal    (%r9,%r14,1),%r9d
        leal    (%r8,%r12,1),%r8d
        vpsrlq  $2,%ymm7,%ymm7
        andnl   %edx,%ebx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%ebx,%r14d
        vpxor   %ymm7,%ymm6,%ymm6
        leal    (%r8,%r12,1),%r8d
        xorl    %r14d,%r13d
        movl    %r9d,%esi
        vpshufd $232,%ymm6,%ymm6
        rorxl   $22,%r9d,%r12d
        leal    (%r8,%r13,1),%r8d
        xorl    %r10d,%esi
        vpslldq $8,%ymm6,%ymm6
        rorxl   $13,%r9d,%r14d
        rorxl   $2,%r9d,%r13d
        leal    (%rax,%r8,1),%eax
        vpaddd  %ymm6,%ymm2,%ymm2
        andl    %esi,%r15d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 176-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r10d,%r15d
        vpaddd  64(%rbp),%ymm2,%ymm6
        xorl    %r13d,%r14d
        leal    (%r8,%r15,1),%r8d
        movl    %ebx,%r12d
        vmovdqa %ymm6,0(%rsp)
        vpalignr        $4,%ymm3,%ymm0,%ymm4
        addl    32+128(%rsp),%edx
        andl    %eax,%r12d
        rorxl   $25,%eax,%r13d
        vpalignr        $4,%ymm1,%ymm2,%ymm7
        rorxl   $11,%eax,%r15d
        leal    (%r8,%r14,1),%r8d
        leal    (%rdx,%r12,1),%edx
        vpsrld  $7,%ymm4,%ymm6
        andnl   %ecx,%eax,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%eax,%r14d
        vpaddd  %ymm7,%ymm3,%ymm3
        leal    (%rdx,%r12,1),%edx
        xorl    %r14d,%r13d
        movl    %r8d,%r15d
        vpsrld  $3,%ymm4,%ymm7
        rorxl   $22,%r8d,%r12d
        leal    (%rdx,%r13,1),%edx
        xorl    %r9d,%r15d
        vpslld  $14,%ymm4,%ymm5
        rorxl   $13,%r8d,%r14d
        rorxl   $2,%r8d,%r13d
        leal    (%r11,%rdx,1),%r11d
        vpxor   %ymm6,%ymm7,%ymm4
        andl    %r15d,%esi
        vpand   %xmm12,%xmm11,%xmm8
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 192-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r9d,%esi
        vpshufd $250,%ymm2,%ymm7
        xorl    %r13d,%r14d
        leal    (%rdx,%rsi,1),%edx
        movl    %eax,%r12d
        vpsrld  $11,%ymm6,%ymm6
        addl    36+128(%rsp),%ecx
        andl    %r11d,%r12d
        rorxl   $25,%r11d,%r13d
        vpxor   %ymm5,%ymm4,%ymm4
        rorxl   $11,%r11d,%esi
        leal    (%rdx,%r14,1),%edx
        leal    (%rcx,%r12,1),%ecx
        vpslld  $11,%ymm5,%ymm5
        andnl   %ebx,%r11d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r11d,%r14d
        vpxor   %ymm6,%ymm4,%ymm4
        leal    (%rcx,%r12,1),%ecx
        xorl    %r14d,%r13d
        movl    %edx,%esi
        vpsrld  $10,%ymm7,%ymm6
        rorxl   $22,%edx,%r12d
        leal    (%rcx,%r13,1),%ecx
        xorl    %r8d,%esi
        vpxor   %ymm5,%ymm4,%ymm4
        rorxl   $13,%edx,%r14d
        rorxl   $2,%edx,%r13d
        leal    (%r10,%rcx,1),%r10d
        vpsrlq  $17,%ymm7,%ymm7
        andl    %esi,%r15d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 208-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r8d,%r15d
        vpaddd  %ymm4,%ymm3,%ymm3
        xorl    %r13d,%r14d
        leal    (%rcx,%r15,1),%ecx
        movl    %r11d,%r12d
        vpxor   %ymm7,%ymm6,%ymm6
        addl    40+128(%rsp),%ebx
        andl    %r10d,%r12d
        rorxl   $25,%r10d,%r13d
        vpsrlq  $2,%ymm7,%ymm7
        rorxl   $11,%r10d,%r15d
        leal    (%rcx,%r14,1),%ecx
        leal    (%rbx,%r12,1),%ebx
        vpxor   %ymm7,%ymm6,%ymm6
        andnl   %eax,%r10d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r10d,%r14d
        vpshufd $132,%ymm6,%ymm6
        leal    (%rbx,%r12,1),%ebx
        xorl    %r14d,%r13d
        movl    %ecx,%r15d
        vpsrldq $8,%ymm6,%ymm6
        rorxl   $22,%ecx,%r12d
        leal    (%rbx,%r13,1),%ebx
        xorl    %edx,%r15d
        vpaddd  %ymm6,%ymm3,%ymm3
        rorxl   $13,%ecx,%r14d
        rorxl   $2,%ecx,%r13d
        leal    (%r9,%rbx,1),%r9d
        vpshufd $80,%ymm3,%ymm7
        andl    %r15d,%esi
        vpand   %xmm13,%xmm11,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 224-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %edx,%esi
        vpsrld  $10,%ymm7,%ymm6
        xorl    %r13d,%r14d
        leal    (%rbx,%rsi,1),%ebx
        movl    %r10d,%r12d
        vpsrlq  $17,%ymm7,%ymm7
        addl    44+128(%rsp),%eax
        andl    %r9d,%r12d
        rorxl   $25,%r9d,%r13d
        vpxor   %ymm7,%ymm6,%ymm6
        rorxl   $11,%r9d,%esi
        leal    (%rbx,%r14,1),%ebx
        leal    (%rax,%r12,1),%eax
        vpsrlq  $2,%ymm7,%ymm7
        andnl   %r11d,%r9d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r9d,%r14d
        vpxor   %ymm7,%ymm6,%ymm6
        leal    (%rax,%r12,1),%eax
        xorl    %r14d,%r13d
        movl    %ebx,%esi
        vpshufd $232,%ymm6,%ymm6
        rorxl   $22,%ebx,%r12d
        leal    (%rax,%r13,1),%eax
        xorl    %ecx,%esi
        vpslldq $8,%ymm6,%ymm6
        rorxl   $13,%ebx,%r14d
        rorxl   $2,%ebx,%r13d
        leal    (%r8,%rax,1),%r8d
        vpaddd  %ymm6,%ymm3,%ymm3
        andl    %esi,%r15d
        vpor    %xmm11,%xmm8,%xmm8
        vaesenclast     %xmm10,%xmm9,%xmm11
        vmovdqu 0-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ecx,%r15d
        vpaddd  96(%rbp),%ymm3,%ymm6
        xorl    %r13d,%r14d
        leal    (%rax,%r15,1),%eax
        movl    %r9d,%r12d
        vmovdqa %ymm6,32(%rsp)
        vmovq   %xmm15,%r13
        vpextrq $1,%xmm15,%r15
        vpand   %xmm14,%xmm11,%xmm11
        vpor    %xmm11,%xmm8,%xmm8
        vmovdqu %xmm8,(%r15,%r13,1)
        leaq    16(%r13),%r13
        leaq    128(%rbp),%rbp
        cmpb    $0,3(%rbp)
        jne     .Lavx2_00_47
        vmovdqu (%r13),%xmm9
        vpinsrq $0,%r13,%xmm15,%xmm15
        addl    0+64(%rsp),%r11d
        andl    %r8d,%r12d
        rorxl   $25,%r8d,%r13d
        rorxl   $11,%r8d,%r15d
        leal    (%rax,%r14,1),%eax
        leal    (%r11,%r12,1),%r11d
        andnl   %r10d,%r8d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r8d,%r14d
        leal    (%r11,%r12,1),%r11d
        xorl    %r14d,%r13d
        movl    %eax,%r15d
        rorxl   $22,%eax,%r12d
        leal    (%r11,%r13,1),%r11d
        xorl    %ebx,%r15d
        rorxl   $13,%eax,%r14d
        rorxl   $2,%eax,%r13d
        leal    (%rdx,%r11,1),%edx
        andl    %r15d,%esi
        vpxor   %xmm10,%xmm9,%xmm9
        vmovdqu 16-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ebx,%esi
        xorl    %r13d,%r14d
        leal    (%r11,%rsi,1),%r11d
        movl    %r8d,%r12d
        addl    4+64(%rsp),%r10d
        andl    %edx,%r12d
        rorxl   $25,%edx,%r13d
        rorxl   $11,%edx,%esi
        leal    (%r11,%r14,1),%r11d
        leal    (%r10,%r12,1),%r10d
        andnl   %r9d,%edx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%edx,%r14d
        leal    (%r10,%r12,1),%r10d
        xorl    %r14d,%r13d
        movl    %r11d,%esi
        rorxl   $22,%r11d,%r12d
        leal    (%r10,%r13,1),%r10d
        xorl    %eax,%esi
        rorxl   $13,%r11d,%r14d
        rorxl   $2,%r11d,%r13d
        leal    (%rcx,%r10,1),%ecx
        andl    %esi,%r15d
        vpxor   %xmm8,%xmm9,%xmm9
        xorl    %r12d,%r14d
        xorl    %eax,%r15d
        xorl    %r13d,%r14d
        leal    (%r10,%r15,1),%r10d
        movl    %edx,%r12d
        addl    8+64(%rsp),%r9d
        andl    %ecx,%r12d
        rorxl   $25,%ecx,%r13d
        rorxl   $11,%ecx,%r15d
        leal    (%r10,%r14,1),%r10d
        leal    (%r9,%r12,1),%r9d
        andnl   %r8d,%ecx,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%ecx,%r14d
        leal    (%r9,%r12,1),%r9d
        xorl    %r14d,%r13d
        movl    %r10d,%r15d
        rorxl   $22,%r10d,%r12d
        leal    (%r9,%r13,1),%r9d
        xorl    %r11d,%r15d
        rorxl   $13,%r10d,%r14d
        rorxl   $2,%r10d,%r13d
        leal    (%rbx,%r9,1),%ebx
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 32-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r11d,%esi
        xorl    %r13d,%r14d
        leal    (%r9,%rsi,1),%r9d
        movl    %ecx,%r12d
        addl    12+64(%rsp),%r8d
        andl    %ebx,%r12d
        rorxl   $25,%ebx,%r13d
        rorxl   $11,%ebx,%esi
        leal    (%r9,%r14,1),%r9d
        leal    (%r8,%r12,1),%r8d
        andnl   %edx,%ebx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%ebx,%r14d
        leal    (%r8,%r12,1),%r8d
        xorl    %r14d,%r13d
        movl    %r9d,%esi
        rorxl   $22,%r9d,%r12d
        leal    (%r8,%r13,1),%r8d
        xorl    %r10d,%esi
        rorxl   $13,%r9d,%r14d
        rorxl   $2,%r9d,%r13d
        leal    (%rax,%r8,1),%eax
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 48-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r10d,%r15d
        xorl    %r13d,%r14d
        leal    (%r8,%r15,1),%r8d
        movl    %ebx,%r12d
        addl    32+64(%rsp),%edx
        andl    %eax,%r12d
        rorxl   $25,%eax,%r13d
        rorxl   $11,%eax,%r15d
        leal    (%r8,%r14,1),%r8d
        leal    (%rdx,%r12,1),%edx
        andnl   %ecx,%eax,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%eax,%r14d
        leal    (%rdx,%r12,1),%edx
        xorl    %r14d,%r13d
        movl    %r8d,%r15d
        rorxl   $22,%r8d,%r12d
        leal    (%rdx,%r13,1),%edx
        xorl    %r9d,%r15d
        rorxl   $13,%r8d,%r14d
        rorxl   $2,%r8d,%r13d
        leal    (%r11,%rdx,1),%r11d
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 64-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r9d,%esi
        xorl    %r13d,%r14d
        leal    (%rdx,%rsi,1),%edx
        movl    %eax,%r12d
        addl    36+64(%rsp),%ecx
        andl    %r11d,%r12d
        rorxl   $25,%r11d,%r13d
        rorxl   $11,%r11d,%esi
        leal    (%rdx,%r14,1),%edx
        leal    (%rcx,%r12,1),%ecx
        andnl   %ebx,%r11d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r11d,%r14d
        leal    (%rcx,%r12,1),%ecx
        xorl    %r14d,%r13d
        movl    %edx,%esi
        rorxl   $22,%edx,%r12d
        leal    (%rcx,%r13,1),%ecx
        xorl    %r8d,%esi
        rorxl   $13,%edx,%r14d
        rorxl   $2,%edx,%r13d
        leal    (%r10,%rcx,1),%r10d
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 80-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r8d,%r15d
        xorl    %r13d,%r14d
        leal    (%rcx,%r15,1),%ecx
        movl    %r11d,%r12d
        addl    40+64(%rsp),%ebx
        andl    %r10d,%r12d
        rorxl   $25,%r10d,%r13d
        rorxl   $11,%r10d,%r15d
        leal    (%rcx,%r14,1),%ecx
        leal    (%rbx,%r12,1),%ebx
        andnl   %eax,%r10d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r10d,%r14d
        leal    (%rbx,%r12,1),%ebx
        xorl    %r14d,%r13d
        movl    %ecx,%r15d
        rorxl   $22,%ecx,%r12d
        leal    (%rbx,%r13,1),%ebx
        xorl    %edx,%r15d
        rorxl   $13,%ecx,%r14d
        rorxl   $2,%ecx,%r13d
        leal    (%r9,%rbx,1),%r9d
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 96-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %edx,%esi
        xorl    %r13d,%r14d
        leal    (%rbx,%rsi,1),%ebx
        movl    %r10d,%r12d
        addl    44+64(%rsp),%eax
        andl    %r9d,%r12d
        rorxl   $25,%r9d,%r13d
        rorxl   $11,%r9d,%esi
        leal    (%rbx,%r14,1),%ebx
        leal    (%rax,%r12,1),%eax
        andnl   %r11d,%r9d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r9d,%r14d
        leal    (%rax,%r12,1),%eax
        xorl    %r14d,%r13d
        movl    %ebx,%esi
        rorxl   $22,%ebx,%r12d
        leal    (%rax,%r13,1),%eax
        xorl    %ecx,%esi
        rorxl   $13,%ebx,%r14d
        rorxl   $2,%ebx,%r13d
        leal    (%r8,%rax,1),%r8d
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 112-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ecx,%r15d
        xorl    %r13d,%r14d
        leal    (%rax,%r15,1),%eax
        movl    %r9d,%r12d
        addl    0(%rsp),%r11d
        andl    %r8d,%r12d
        rorxl   $25,%r8d,%r13d
        rorxl   $11,%r8d,%r15d
        leal    (%rax,%r14,1),%eax
        leal    (%r11,%r12,1),%r11d
        andnl   %r10d,%r8d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r8d,%r14d
        leal    (%r11,%r12,1),%r11d
        xorl    %r14d,%r13d
        movl    %eax,%r15d
        rorxl   $22,%eax,%r12d
        leal    (%r11,%r13,1),%r11d
        xorl    %ebx,%r15d
        rorxl   $13,%eax,%r14d
        rorxl   $2,%eax,%r13d
        leal    (%rdx,%r11,1),%edx
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 128-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ebx,%esi
        xorl    %r13d,%r14d
        leal    (%r11,%rsi,1),%r11d
        movl    %r8d,%r12d
        addl    4(%rsp),%r10d
        andl    %edx,%r12d
        rorxl   $25,%edx,%r13d
        rorxl   $11,%edx,%esi
        leal    (%r11,%r14,1),%r11d
        leal    (%r10,%r12,1),%r10d
        andnl   %r9d,%edx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%edx,%r14d
        leal    (%r10,%r12,1),%r10d
        xorl    %r14d,%r13d
        movl    %r11d,%esi
        rorxl   $22,%r11d,%r12d
        leal    (%r10,%r13,1),%r10d
        xorl    %eax,%esi
        rorxl   $13,%r11d,%r14d
        rorxl   $2,%r11d,%r13d
        leal    (%rcx,%r10,1),%ecx
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %eax,%r15d
        xorl    %r13d,%r14d
        leal    (%r10,%r15,1),%r10d
        movl    %edx,%r12d
        addl    8(%rsp),%r9d
        andl    %ecx,%r12d
        rorxl   $25,%ecx,%r13d
        rorxl   $11,%ecx,%r15d
        leal    (%r10,%r14,1),%r10d
        leal    (%r9,%r12,1),%r9d
        andnl   %r8d,%ecx,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%ecx,%r14d
        leal    (%r9,%r12,1),%r9d
        xorl    %r14d,%r13d
        movl    %r10d,%r15d
        rorxl   $22,%r10d,%r12d
        leal    (%r9,%r13,1),%r9d
        xorl    %r11d,%r15d
        rorxl   $13,%r10d,%r14d
        rorxl   $2,%r10d,%r13d
        leal    (%rbx,%r9,1),%ebx
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 160-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r11d,%esi
        xorl    %r13d,%r14d
        leal    (%r9,%rsi,1),%r9d
        movl    %ecx,%r12d
        addl    12(%rsp),%r8d
        andl    %ebx,%r12d
        rorxl   $25,%ebx,%r13d
        rorxl   $11,%ebx,%esi
        leal    (%r9,%r14,1),%r9d
        leal    (%r8,%r12,1),%r8d
        andnl   %edx,%ebx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%ebx,%r14d
        leal    (%r8,%r12,1),%r8d
        xorl    %r14d,%r13d
        movl    %r9d,%esi
        rorxl   $22,%r9d,%r12d
        leal    (%r8,%r13,1),%r8d
        xorl    %r10d,%esi
        rorxl   $13,%r9d,%r14d
        rorxl   $2,%r9d,%r13d
        leal    (%rax,%r8,1),%eax
        andl    %esi,%r15d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 176-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r10d,%r15d
        xorl    %r13d,%r14d
        leal    (%r8,%r15,1),%r8d
        movl    %ebx,%r12d
        addl    32(%rsp),%edx
        andl    %eax,%r12d
        rorxl   $25,%eax,%r13d
        rorxl   $11,%eax,%r15d
        leal    (%r8,%r14,1),%r8d
        leal    (%rdx,%r12,1),%edx
        andnl   %ecx,%eax,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%eax,%r14d
        leal    (%rdx,%r12,1),%edx
        xorl    %r14d,%r13d
        movl    %r8d,%r15d
        rorxl   $22,%r8d,%r12d
        leal    (%rdx,%r13,1),%edx
        xorl    %r9d,%r15d
        rorxl   $13,%r8d,%r14d
        rorxl   $2,%r8d,%r13d
        leal    (%r11,%rdx,1),%r11d
        andl    %r15d,%esi
        vpand   %xmm12,%xmm11,%xmm8
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 192-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r9d,%esi
        xorl    %r13d,%r14d
        leal    (%rdx,%rsi,1),%edx
        movl    %eax,%r12d
        addl    36(%rsp),%ecx
        andl    %r11d,%r12d
        rorxl   $25,%r11d,%r13d
        rorxl   $11,%r11d,%esi
        leal    (%rdx,%r14,1),%edx
        leal    (%rcx,%r12,1),%ecx
        andnl   %ebx,%r11d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r11d,%r14d
        leal    (%rcx,%r12,1),%ecx
        xorl    %r14d,%r13d
        movl    %edx,%esi
        rorxl   $22,%edx,%r12d
        leal    (%rcx,%r13,1),%ecx
        xorl    %r8d,%esi
        rorxl   $13,%edx,%r14d
        rorxl   $2,%edx,%r13d
        leal    (%r10,%rcx,1),%r10d
        andl    %esi,%r15d
        vaesenclast     %xmm10,%xmm9,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 208-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r8d,%r15d
        xorl    %r13d,%r14d
        leal    (%rcx,%r15,1),%ecx
        movl    %r11d,%r12d
        addl    40(%rsp),%ebx
        andl    %r10d,%r12d
        rorxl   $25,%r10d,%r13d
        rorxl   $11,%r10d,%r15d
        leal    (%rcx,%r14,1),%ecx
        leal    (%rbx,%r12,1),%ebx
        andnl   %eax,%r10d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r10d,%r14d
        leal    (%rbx,%r12,1),%ebx
        xorl    %r14d,%r13d
        movl    %ecx,%r15d
        rorxl   $22,%ecx,%r12d
        leal    (%rbx,%r13,1),%ebx
        xorl    %edx,%r15d
        rorxl   $13,%ecx,%r14d
        rorxl   $2,%ecx,%r13d
        leal    (%r9,%rbx,1),%r9d
        andl    %r15d,%esi
        vpand   %xmm13,%xmm11,%xmm11
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 224-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %edx,%esi
        xorl    %r13d,%r14d
        leal    (%rbx,%rsi,1),%ebx
        movl    %r10d,%r12d
        addl    44(%rsp),%eax
        andl    %r9d,%r12d
        rorxl   $25,%r9d,%r13d
        rorxl   $11,%r9d,%esi
        leal    (%rbx,%r14,1),%ebx
        leal    (%rax,%r12,1),%eax
        andnl   %r11d,%r9d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r9d,%r14d
        leal    (%rax,%r12,1),%eax
        xorl    %r14d,%r13d
        movl    %ebx,%esi
        rorxl   $22,%ebx,%r12d
        leal    (%rax,%r13,1),%eax
        xorl    %ecx,%esi
        rorxl   $13,%ebx,%r14d
        rorxl   $2,%ebx,%r13d
        leal    (%r8,%rax,1),%r8d
        andl    %esi,%r15d
        vpor    %xmm11,%xmm8,%xmm8
        vaesenclast     %xmm10,%xmm9,%xmm11
        vmovdqu 0-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ecx,%r15d
        xorl    %r13d,%r14d
        leal    (%rax,%r15,1),%eax
        movl    %r9d,%r12d
        vpextrq $1,%xmm15,%r12
        vmovq   %xmm15,%r13
        movq    552(%rsp),%r15
        addl    %r14d,%eax
        leaq    448(%rsp),%rbp

        vpand   %xmm14,%xmm11,%xmm11
        vpor    %xmm11,%xmm8,%xmm8
        vmovdqu %xmm8,(%r12,%r13,1)
        leaq    16(%r13),%r13

        addl    0(%r15),%eax
        addl    4(%r15),%ebx
        addl    8(%r15),%ecx
        addl    12(%r15),%edx
        addl    16(%r15),%r8d
        addl    20(%r15),%r9d
        addl    24(%r15),%r10d
        addl    28(%r15),%r11d

        movl    %eax,0(%r15)
        movl    %ebx,4(%r15)
        movl    %ecx,8(%r15)
        movl    %edx,12(%r15)
        movl    %r8d,16(%r15)
        movl    %r9d,20(%r15)
        movl    %r10d,24(%r15)
        movl    %r11d,28(%r15)

        cmpq    80(%rbp),%r13
        je      .Ldone_avx2

        xorl    %r14d,%r14d
        movl    %ebx,%esi
        movl    %r9d,%r12d
        xorl    %ecx,%esi
        jmp     .Lower_avx2
.align  16
.Lower_avx2:
        vmovdqu (%r13),%xmm9
        vpinsrq $0,%r13,%xmm15,%xmm15
        addl    0+16(%rbp),%r11d
        andl    %r8d,%r12d
        rorxl   $25,%r8d,%r13d
        rorxl   $11,%r8d,%r15d
        leal    (%rax,%r14,1),%eax
        leal    (%r11,%r12,1),%r11d
        andnl   %r10d,%r8d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r8d,%r14d
        leal    (%r11,%r12,1),%r11d
        xorl    %r14d,%r13d
        movl    %eax,%r15d
        rorxl   $22,%eax,%r12d
        leal    (%r11,%r13,1),%r11d
        xorl    %ebx,%r15d
        rorxl   $13,%eax,%r14d
        rorxl   $2,%eax,%r13d
        leal    (%rdx,%r11,1),%edx
        andl    %r15d,%esi
        vpxor   %xmm10,%xmm9,%xmm9
        vmovdqu 16-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ebx,%esi
        xorl    %r13d,%r14d
        leal    (%r11,%rsi,1),%r11d
        movl    %r8d,%r12d
        addl    4+16(%rbp),%r10d
        andl    %edx,%r12d
        rorxl   $25,%edx,%r13d
        rorxl   $11,%edx,%esi
        leal    (%r11,%r14,1),%r11d
        leal    (%r10,%r12,1),%r10d
        andnl   %r9d,%edx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%edx,%r14d
        leal    (%r10,%r12,1),%r10d
        xorl    %r14d,%r13d
        movl    %r11d,%esi
        rorxl   $22,%r11d,%r12d
        leal    (%r10,%r13,1),%r10d
        xorl    %eax,%esi
        rorxl   $13,%r11d,%r14d
        rorxl   $2,%r11d,%r13d
        leal    (%rcx,%r10,1),%ecx
        andl    %esi,%r15d
        vpxor   %xmm8,%xmm9,%xmm9
        xorl    %r12d,%r14d
        xorl    %eax,%r15d
        xorl    %r13d,%r14d
        leal    (%r10,%r15,1),%r10d
        movl    %edx,%r12d
        addl    8+16(%rbp),%r9d
        andl    %ecx,%r12d
        rorxl   $25,%ecx,%r13d
        rorxl   $11,%ecx,%r15d
        leal    (%r10,%r14,1),%r10d
        leal    (%r9,%r12,1),%r9d
        andnl   %r8d,%ecx,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%ecx,%r14d
        leal    (%r9,%r12,1),%r9d
        xorl    %r14d,%r13d
        movl    %r10d,%r15d
        rorxl   $22,%r10d,%r12d
        leal    (%r9,%r13,1),%r9d
        xorl    %r11d,%r15d
        rorxl   $13,%r10d,%r14d
        rorxl   $2,%r10d,%r13d
        leal    (%rbx,%r9,1),%ebx
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 32-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r11d,%esi
        xorl    %r13d,%r14d
        leal    (%r9,%rsi,1),%r9d
        movl    %ecx,%r12d
        addl    12+16(%rbp),%r8d
        andl    %ebx,%r12d
        rorxl   $25,%ebx,%r13d
        rorxl   $11,%ebx,%esi
        leal    (%r9,%r14,1),%r9d
        leal    (%r8,%r12,1),%r8d
        andnl   %edx,%ebx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%ebx,%r14d
        leal    (%r8,%r12,1),%r8d
        xorl    %r14d,%r13d
        movl    %r9d,%esi
        rorxl   $22,%r9d,%r12d
        leal    (%r8,%r13,1),%r8d
        xorl    %r10d,%esi
        rorxl   $13,%r9d,%r14d
        rorxl   $2,%r9d,%r13d
        leal    (%rax,%r8,1),%eax
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 48-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r10d,%r15d
        xorl    %r13d,%r14d
        leal    (%r8,%r15,1),%r8d
        movl    %ebx,%r12d
        addl    32+16(%rbp),%edx
        andl    %eax,%r12d
        rorxl   $25,%eax,%r13d
        rorxl   $11,%eax,%r15d
        leal    (%r8,%r14,1),%r8d
        leal    (%rdx,%r12,1),%edx
        andnl   %ecx,%eax,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%eax,%r14d
        leal    (%rdx,%r12,1),%edx
        xorl    %r14d,%r13d
        movl    %r8d,%r15d
        rorxl   $22,%r8d,%r12d
        leal    (%rdx,%r13,1),%edx
        xorl    %r9d,%r15d
        rorxl   $13,%r8d,%r14d
        rorxl   $2,%r8d,%r13d
        leal    (%r11,%rdx,1),%r11d
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 64-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r9d,%esi
        xorl    %r13d,%r14d
        leal    (%rdx,%rsi,1),%edx
        movl    %eax,%r12d
        addl    36+16(%rbp),%ecx
        andl    %r11d,%r12d
        rorxl   $25,%r11d,%r13d
        rorxl   $11,%r11d,%esi
        leal    (%rdx,%r14,1),%edx
        leal    (%rcx,%r12,1),%ecx
        andnl   %ebx,%r11d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r11d,%r14d
        leal    (%rcx,%r12,1),%ecx
        xorl    %r14d,%r13d
        movl    %edx,%esi
        rorxl   $22,%edx,%r12d
        leal    (%rcx,%r13,1),%ecx
        xorl    %r8d,%esi
        rorxl   $13,%edx,%r14d
        rorxl   $2,%edx,%r13d
        leal    (%r10,%rcx,1),%r10d
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 80-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r8d,%r15d
        xorl    %r13d,%r14d
        leal    (%rcx,%r15,1),%ecx
        movl    %r11d,%r12d
        addl    40+16(%rbp),%ebx
        andl    %r10d,%r12d
        rorxl   $25,%r10d,%r13d
        rorxl   $11,%r10d,%r15d
        leal    (%rcx,%r14,1),%ecx
        leal    (%rbx,%r12,1),%ebx
        andnl   %eax,%r10d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r10d,%r14d
        leal    (%rbx,%r12,1),%ebx
        xorl    %r14d,%r13d
        movl    %ecx,%r15d
        rorxl   $22,%ecx,%r12d
        leal    (%rbx,%r13,1),%ebx
        xorl    %edx,%r15d
        rorxl   $13,%ecx,%r14d
        rorxl   $2,%ecx,%r13d
        leal    (%r9,%rbx,1),%r9d
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 96-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %edx,%esi
        xorl    %r13d,%r14d
        leal    (%rbx,%rsi,1),%ebx
        movl    %r10d,%r12d
        addl    44+16(%rbp),%eax
        andl    %r9d,%r12d
        rorxl   $25,%r9d,%r13d
        rorxl   $11,%r9d,%esi
        leal    (%rbx,%r14,1),%ebx
        leal    (%rax,%r12,1),%eax
        andnl   %r11d,%r9d,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%r9d,%r14d
        leal    (%rax,%r12,1),%eax
        xorl    %r14d,%r13d
        movl    %ebx,%esi
        rorxl   $22,%ebx,%r12d
        leal    (%rax,%r13,1),%eax
        xorl    %ecx,%esi
        rorxl   $13,%ebx,%r14d
        rorxl   $2,%ebx,%r13d
        leal    (%r8,%rax,1),%r8d
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 112-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ecx,%r15d
        xorl    %r13d,%r14d
        leal    (%rax,%r15,1),%eax
        movl    %r9d,%r12d
        leaq    -64(%rbp),%rbp
        addl    0+16(%rbp),%r11d
        andl    %r8d,%r12d
        rorxl   $25,%r8d,%r13d
        rorxl   $11,%r8d,%r15d
        leal    (%rax,%r14,1),%eax
        leal    (%r11,%r12,1),%r11d
        andnl   %r10d,%r8d,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%r8d,%r14d
        leal    (%r11,%r12,1),%r11d
        xorl    %r14d,%r13d
        movl    %eax,%r15d
        rorxl   $22,%eax,%r12d
        leal    (%r11,%r13,1),%r11d
        xorl    %ebx,%r15d
        rorxl   $13,%eax,%r14d
        rorxl   $2,%eax,%r13d
        leal    (%rdx,%r11,1),%edx
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 128-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %ebx,%esi
        xorl    %r13d,%r14d
        leal    (%r11,%rsi,1),%r11d
        movl    %r8d,%r12d
        addl    4+16(%rbp),%r10d
        andl    %edx,%r12d
        rorxl   $25,%edx,%r13d
        rorxl   $11,%edx,%esi
        leal    (%r11,%r14,1),%r11d
        leal    (%r10,%r12,1),%r10d
        andnl   %r9d,%edx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%edx,%r14d
        leal    (%r10,%r12,1),%r10d
        xorl    %r14d,%r13d
        movl    %r11d,%esi
        rorxl   $22,%r11d,%r12d
        leal    (%r10,%r13,1),%r10d
        xorl    %eax,%esi
        rorxl   $13,%r11d,%r14d
        rorxl   $2,%r11d,%r13d
        leal    (%rcx,%r10,1),%ecx
        andl    %esi,%r15d
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 144-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %eax,%r15d
        xorl    %r13d,%r14d
        leal    (%r10,%r15,1),%r10d
        movl    %edx,%r12d
        addl    8+16(%rbp),%r9d
        andl    %ecx,%r12d
        rorxl   $25,%ecx,%r13d
        rorxl   $11,%ecx,%r15d
        leal    (%r10,%r14,1),%r10d
        leal    (%r9,%r12,1),%r9d
        andnl   %r8d,%ecx,%r12d
        xorl    %r15d,%r13d
        rorxl   $6,%ecx,%r14d
        leal    (%r9,%r12,1),%r9d
        xorl    %r14d,%r13d
        movl    %r10d,%r15d
        rorxl   $22,%r10d,%r12d
        leal    (%r9,%r13,1),%r9d
        xorl    %r11d,%r15d
        rorxl   $13,%r10d,%r14d
        rorxl   $2,%r10d,%r13d
        leal    (%rbx,%r9,1),%ebx
        andl    %r15d,%esi
        vaesenc %xmm10,%xmm9,%xmm9
        vmovdqu 160-128(%rdi),%xmm10
        xorl    %r12d,%r14d
        xorl    %r11d,%esi
        xorl    %r13d,%r14d
        leal    (%r9,%rsi,1),%r9d
        movl    %ecx,%r12d
        addl    12+16(%rbp),%r8d
        andl    %ebx,%r12d
        rorxl   $25,%ebx,%r13d
        rorxl   $11,%ebx,%esi
        leal    (%r9,%r14,1),%r9d
        leal    (%r8,%r12,1),%r8d
        andnl   %edx,%ebx,%r12d
        xorl    %esi,%r13d
        rorxl   $6,%ebx,%r14d
        leal    (%r8,%r12,1),%r8d
        xorl    %r14d,%r13d
        movl   u‹EÔ‰EÌ‹OLE¼PEˆPèºŒÿÿ‹]Ğ‹Ã‹w;ÆsJ‹uÄë‹uÔS‹Ïè(şÿ„Àu ‹Gƒ<0 u‹D0‹M¼9Hu‹GT‹MÌ‹ ‰˜ƒÆC‰uÔ‹w;ŞrÃ‹]Äégÿÿÿ‹]ÄébÿÿÿhàT MØè8şÿÆEü	ºW €MØèÍşÿÌU‹ìƒìS‹ÙVW€{  t9‹C‹8;øtS‹MGPEüP‹qèõÿÿ90uWEø‹ËPè 	  ‹8ë‹?;{uÒë#‹}‹‹7ëF‹ËPEôPèf	  ‹6;÷uëÆC _^[ÉÂ hˆ  ¸§·è0—  ‹Ù‹;…ÿ…¦  3ö9sv;V‹Ëè)şÿ„Àu$‹Cƒ< u‹Ly   @„:  ƒ<„=  FƒÇ;srÇ‹;…ÿ…\  ûÿÿÆ…ÂûÿÿèÚsÿÿ!}üÆ…°ûÿÿ ÇEü   lûÿÿè¾sÿÿÆEüÆ…Œûÿÿ ÆEü‹C$‰½¸ûÿÿ‹@Áè$ˆ…Áûÿÿ9{†w  3ö‰µ´ûÿÿW‹Ëèşÿ„À…  ‹Cƒ<0„  ‹D0ÃûÿÿQPÈûÿÿÆ…Ãûÿÿ Q‹Hè2FÿÿÆEü…Áûÿÿ‰…èûÿÿ‹…Ìûÿÿ‰ìûÿÿ‹0;ğ„È   FPèûÿÿèO  „À„   ‹F•¼ûÿÿQ‹ş‰…¼ûÿÿè¶şÿ‹•ÔûÿÿY‹àûÿÿ#È9tÊu494Êu&‹…Ìûÿÿ‰Êë‹A‹x‰;éÎşÿÿö‹Dğ‹@‹xëë‹F‰DÊë
94Êu‹‰Ê‹G‹7‰0‹‹G‰AO‰¼ûÿÿÆEüè şÿjZ‹ÏèZşÿÿĞûÿÿë‹6;µÌûÿÿ…>ÿÿÿ‹½¸ûÿÿ€½Ãûÿÿ …ÈûÿÿP…Â   ûÿÿÆ…Âûÿÿ èoıÿÿƒ½˜ûÿÿ …®   ÆEüÈûÿÿèEÿÿèC¿şÿ‹Èè¿şÿ€½Âûÿÿ ‹@…ı   ƒ½˜ûÿÿ „ù   …Äûÿÿ‰…¼ûÿÿ…ûÿÿQPÄûÿÿè·  ÆEü	Š…°ûÿÿˆ…äûÿÿÆEü
…lûÿÿPÄûÿÿèåüÿÿƒ½Ìûÿÿ t[…ÄûÿÿP…èûÿÿPè  ÆEü‹ ‰ëYlûÿÿè´üÿÿÆEüÈûÿÿèàDÿÿ‹µ´ûÿÿGƒÆ‰½¸ûÿÿ‰µ´ûÿÿ;{‚Äıÿÿé.ÿÿÿ…ûÿÿP…èûÿÿPè3  ÆEü‹ ‰ÆEü
èûÿÿèºşıÿÆEü…Äûÿÿ‰…¼ûÿÿÆEü‹ÈèwDÿÿë7ƒ½tûÿÿ u‰ë*…lûÿÿP…èûÿÿPèß  ÆEü‹ ‰ÆEüèûÿÿèfşıÿÆEü…lûÿÿ‰…¼ûÿÿÆEü‹Èè#DÿÿƒMüÿ…ûÿÿ‰…¼ûÿÿƒMüÿ‹ÈèDÿÿ‹;‹‹pD‹ÎÿtÒ‹ÏÿÖ‹;…Àt‹‹pH‹ÎÿtÒ‹ÏÿÖ9CwEèö’  Ã‹Ïèhşÿ‹ø‹‹q‹ÎÿtÒ‹ÏÿÖPh(U …ğûÿÿh   PèÀşÿƒÄğûÿÿè»íÿÿ‹;‹‹pH‹ÎÿtÒ‹ÏÿÖPÿs…ğûÿÿhˆU h   Pè…şÿƒÄ…ğûÿÿĞûÿÿPè=şÿÇEü   ºW €ĞûÿÿèÌşÿÌj¸¸èr’  ‰Mìƒeğ Mäè/ ÿÿ‹ğƒeü Eè‹]‹ËPÇEğ   è¤ÿÿÇEü   ‹ j_‰}ğ;u‹Eì‹ €8 t	‹Š@„Àt2Ûë³ƒeü ‰}ğƒçı‰}ğƒeü MèèçüıÿƒMüÿƒçş‰}ğƒMüÿMäèÑüıÿ„Ûu%‹}‹?‹‹pH‹ÎÿtÒ‹ÏÿÖ‹Mì‹I9Aw2Àë°è†‘  Â j ¸u¸èâ‘  ‹]Mä‹u‰]Øƒeà ‰uÜèbÿşÿÇEü   MèQ‹ÈèPÿÿÆEü‹Î‹~PEÔPèzÿÿ‹0ÆEüMèèGüıÿƒeü Mäè;üıÿ;÷t,MäèÿşÿÇEü   ‹ÈSèÿÿÇEà   ƒeü Mäèüıÿë‹EÜ‹Ë‹@‹ ƒÀPèÀÿÿƒeü ÇEà   ‹Ãèà  Â U‹ìjÿhª¸d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿ‰MğƒMüÿè…Aÿÿ‹Môd‰    YÉÃh  ¸Ğ¸èá  ‹ñ‹F…ÀtL‹~3Û…ÀtCƒÇS‹ÎèØşÿ„Àu+ƒü u‹x   @u‹@‹@ëƒüu‹‹@‹@;uCƒÇ;^rÀè1  Ã€~ ¸(V u¸ÈV P…ğûÿÿh   Pè
şÿƒÄ…ğûÿÿØûÿÿPèÂşÿƒeü ºW €ØûÿÿèTşÿÌV‹1…öt‹ÎèTûıÿjVè}  YY^ÃU‹ìjÿh¹d¡    PQV¡ 3ÅPEôd£    ‹1…ötƒMüÿ‹ÎèûıÿjVèL}  YY‹Môd‰    Y^ÉÃj¸3¹è“  ‹ñ‰uì‹E3Ò‹}Q8Eğ_”ÂÁëPJS‰Uğè{tşÿƒeü ƒf 3ÒB‰Uüÿÿÿÿw5‹N‹+ÈÁù;Ùs˜‰F‰~ƒçv‹‹ÏÓâJ!T˜üƒMüÿ‹Æèí  Â è=   ÌU‹ìjÿhV¹d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèHúıÿ‹Môd‰    YÉÃhĞe ÿÑÌj¸‡¹èÇ  ‹Ù‰]è‹}3öjY‹‰‰s‰sè—ÿıÿ‰ ‰@‰C‰uüUğ‹CK‰Eğ‹G+GÁøRP‰1‰q‰qè´‘ÿÿÆEü‹G‰C‹G‰C‹‹7ëF‹ËPEìPè    ‹6;÷uëƒMüÿ‹Ãè  Â j¸ª¹è6  ‹Ù‹}UğQG‰Eì‹ ‰Eğè%şÿ‹SY‹K#È9|Êu9<Êu‹C‰Êë‹G‰DÊë
9<Êu‹‰Ê‹}‹G‹7‹Mì‰0‹‹G‰BƒMüÿè´øıÿjZ‹Ïèğşıÿ‹EÿK‰0è‚  Â j¸Õ¹èª  ‹ñƒeì F‰Eèƒeü ‹UR‹‰EğEèPRQUğè‹şÿYPEà‹ÎPè-Àÿÿ‹u‹Eà‰ŠEäˆFƒMüÿ‹Mì…ÉtƒÁƒMüÿè5øıÿ‹MìjZèpşıÿ‹Æè  Â ÌÌÌÌÌÌÌÌU‹ìVW‹}W‹‹p‹ÎÿtÒÿÖ‹W‹p‹ÎÿtÒÿÖH÷Ø_ÀşÀ^]Â ÌÌÌÌÌÌÌÌÌÌÌŠAÃÌÌÌÌÌÌÌÌÌÌÌÌƒy •ÀÃÌÌÌÌÌÌÌÌŠAÃÌÌÌÌÌÌÌÌÌÌÌÌŠAÃÌÌÌÌÌÌÌÌÌÌÌÌŠAÃÌÌÌÌÌÌÌÌÌÌÌÌ3Ày °  •ÀHƒàÈƒÀ@ÃÌÌÌÌÌÌÌÌÌÌÌÌŠALÃÌÌÌÌÌÌÌÌÌÌÌÌŠAÃÌÌÌÌÌÌÌÌÌÌÌÌŠAÃ‹AP‹ÿ‘œ   ÃU‹ì‹EVqşÇDˆü   …öxH+Ğ±W‹9‹
Iü¯Çƒî‰‹øyî_^]ÃIƒétƒétƒét	Iƒét3ÀÃjXÃjXÃjXÃÇÔ` Ãj¸ı¹èä‹  ‹ò‹ùjPè„y  Y‰Eğƒeü ÿuQQVW‹Èè)  ‹øƒMüÿ‹‹°˜   ‹ÎÿtÒ‹ÏÿÖ„Àu‹j‹0‹ÎÿtÒ‹ÏÿÖ3ÿ‹ÇèS‹  Ãj¸%ºè}‹  ‹ò‰Mğ‹]3ÿû °  tû ±  u?jPèy  Y‰Eìƒeü ÿuQQVÿuğ‹Èèª  ‹øƒMüÿ…ÿt‹‹°˜   ‹ÎÿtÒ‹ÏÿÖë2À…ÿt„Àt;_t‹j‹0‹ÎÿtÒ‹ÏÿÖ3ÿ‹ÇèÃŠ  Ãj¸MºèíŠ  ‹Ú‹1Eğƒeğ 3ÿPhXf Q‹ÿtÒÿ…ÀxT9}ğtOjPèjx  Y‰Eì!}ü‹ÈSÿuğè[  ‹øƒMüÿ…ÿt,‹‹°˜   ‹ÎÿtÒ‹ÏÿÖ„Àu‹j‹0‹ÎÿtÒ‹ÏÿÖ3ÿ‹Çè9Š  ÃU‹ìì  ¡ 3Å‰Eø‹ES‹Ù‰…tşÿÿV‰…xşÿÿ3ÉW‹C‰|şÿÿ‰€şÿÿ€şÿÿj‹0QjP‹¶„   ‹ÎÿtÒÿÖ…Àxƒ½€şÿÿ”Á3Àë3ÀŠÈ‹{j8PE°ˆKPfÇC  è©ˆ  ‹7E°ƒÄ‹¶„   ‹Îj8PjWÿtÒÿÖ…Àxƒ}à”Àƒ}ÜˆC”ÀˆCƒ=`Ê ‹Ku2Àë7‹1}è3À«j‹¶„   «««EèPj
Q‹ÎÿtÒÿÖ…Àx
ƒ}ôu°ë2À‹KˆCC‹1Ph8f Q‹ÿtÒÿƒ¥€şÿÿ ƒ=`Ê ‹Ct(‹0€şÿÿQhf P‹ÿtÒÿ…Ày€şÿÿèÎşıÿ‹…€şÿÿ‰C ‹…tşÿÿ…Àu‹Kè¢+  ‰…xşÿÿÆ…|şÿÿ‹•„şÿÿRP‹q ‹ÎÿtÒÿÖ…„şÿÿhTW PÿÑYY…ÀtÆCM€½|şÿÿ txşÿÿè_şıÿ‹Mø_^3Í[è*v  ÉÂ j¸|ºèˆ  ‹ñ‰uìÇÔ` 3Û‰]üN$Ç` ‰^‰^‰^f‰^‰^‰^ ÿĞÆEü‹E‰^D‰^HfÇFL ‰F…Àujëƒøuj[ë3Û9]”Ã‹ûF÷ßÿ3ÉQPQjQQQQ÷×#}  vpor    %xmm11,%xmm8,%xmm8
        leaq    -64(%rbp),%rbp
        vmovdqu %xmm8,(%r15,%r13,1)
        leaq    16(%r13),%r13
        cmpq    %rsp,%rbp
        jae     .Lower_avx2

        movq    552(%rsp),%r15
        leaq    64(%r13),%r13
        movq    560(%rsp),%rsi
        addl    %r14d,%eax
        leaq    448(%rsp),%rsp

        addl    0(%r15),%eax
        addl    4(%r15),%ebx
        addl    8(%r15),%ecx
        addl    12(%r15),%edx
        addl    16(%r15),%r8d
        addl    20(%r15),%r9d
        addl    24(%r15),%r10d
        leaq    (%rsi,%r13,1),%r12
        addl    28(%r15),%r11d

        cmpq    64+16(%rsp),%r13

        movl    %eax,0(%r15)
        cmoveq  %rsp,%r12
        movl    %ebx,4(%r15)
        movl    %ecx,8(%r15)
        movl    %edx,12(%r15)
        movl    %r8d,16(%r15)
        movl    %r9d,20(%r15)
        movl    %r10d,24(%r15)
        movl    %r11d,28(%r15)

        jbe     .Loop_avx2
        leaq    (%rsp),%rbp


.cfi_escape     0x0f,0x06,0x76,0xf8,0x00,0x06,0x23,0x08

.Ldone_avx2:
        movq    64+32(%rbp),%r8
        movq    64+56(%rbp),%rsi
.cfi_def_cfa    %rsi,8
        vmovdqu %xmm8,(%r8)
        vzeroall
        movq    -48(%rsi),%r15
.cfi_restore    %r15
        movq    -40(%rsi),%r14
.cfi_restore    %r14
        movq    -32(%rsi),%r13
.cfi_restore    %r13
        movq    -24(%rsi),%r12
.cfi_restore    %r12
        movq    -16(%rsi),%rbp
.cfi_restore    %rbp
        movq    -8(%rsi),%rbx
.cfi_restore    %rbx
        leaq    (%rsi),%rsp
.cfi_def_cfa_register   %rsp
.Lepilogue_avx2:
        .byte   0xf3,0xc3
.cfi_endproc
.size   aesni_cbc_sha256_enc_avx2,.-aesni_cbc_sha256_enc_avx2
.type   aesni_cbc_sha256_enc_shaext,@function
.align  32
aesni_cbc_sha256_enc_shaext:
.cfi_startproc
        movq    8(%rsp),%r10
        leaq    K256+128(%rip),%rax
        movdqu  (%r9),%xmm1
        movdqu  16(%r9),%xmm2
        movdqa  512-128(%rax),%xmm3

        movl    240(%rcx),%r11d
        subq    %rdi,%rsi
        movups  (%rcx),%xmm15
        movups  (%r8),%xmm6
        movups  16(%rcx),%xmm4
        leaq    112(%rcx),%rcx

        pshufd  $0x1b,%xmm1,%xmm0
        pshufd  $0xb1,%xmm1,%xmm1
        pshufd  $0x1b,%xmm2,%xmm2
        movdqa  %xmm3,%xmm7
.byte   102,15,58,15,202,8
        punpcklqdq      %xmm0,%xmm2

        jmp     .Loop_shaext

.align  16
.Loop_shaext:
        movdqu  (%r10),%xmm10
        movdqu  16(%r10),%xmm11
        movdqu  32(%r10),%xmm12
.byte   102,68,15,56,0,211
        movdqu  48(%r10),%xmm13

        movdqa  0-128(%rax),%xmm0
        paddd   %xmm10,%xmm0
.byte   102,68,15,56,0,219
        movdqa  %xmm2,%xmm9
        movdqa  %xmm1,%xmm8
        movups  0(%rdi),%xmm14
        xorps   %xmm15,%xmm14
        xorps   %xmm14,%xmm6
        movups  -80(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movups  -64(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,202

        movdqa  32-128(%rax),%xmm0
        paddd   %xmm11,%xmm0
.byte   102,68,15,56,0,227
        leaq    64(%r10),%r10
        movups  -48(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movups  -32(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,202

        movdqa  64-128(%rax),%xmm0
        paddd   %xmm12,%xmm0
.byte   102,68,15,56,0,235
.byte   69,15,56,204,211
        movups  -16(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movdqa  %xmm13,%xmm3
.byte   102,65,15,58,15,220,4
        paddd   %xmm3,%xmm10
        movups  0(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,202

        movdqa  96-128(%rax),%xmm0
        paddd   %xmm13,%xmm0
.byte   69,15,56,205,213
.byte   69,15,56,204,220
        movups  16(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movups  32(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
    Â U‹ìƒì4¡ 3Å‰Eü‹ESVW‹}‹Ù‹M‰MÌ3É‰MĞ‰‰O‹0‰MÔMĞQhøe ‹PÿtÒÿ…Àˆ€   ‹MĞ…Éty‹UØRQ‹p(‹ÎÿtÒÿÖMĞèVíıÿ‹CMÔQj MØ‹0QP‹NÿtÒÿV‰= zˆu‹Ëèëÿÿ‰G‹…Àu19EÔuÇ €ë&3Àƒ}ìu8CMtÿuÔ‹ËèOñÿÿ‹ë¸W €‰…ÀyMÔèæìıÿ‹EÌ‹MÔ‰‹Ç‹Mü_^3Í[è§d  ÉÂ ÌÌÌU‹ìQQ‹EV‹uƒ& ƒf ƒèt8ƒètƒèuGÿuEøÿuPèÒşÿÿëÿuEøÿuPèÇıÿÿ‹È‹‰‹A‰FëÿuEøÿuPè°üÿÿ‹‰‹H‰N‹Æ^ÉÂ U‹ì‹Eƒètƒètƒèt3Àë¸   ë¸ @  ]Â ÌÌÌÌÌÌÌU‹ìƒì S‹]3ÀV‰Mø‰Eüƒ# ƒc 9E„°   9E$„§   ‹U‹u 29EsÇW €é™   W3À}àjYó«‹E‰Eà‹EƒètƒètƒèuÇEä   ëÇEä   ëÇEä   ‰Uè‰uì‹}øMüQMàQ‹GÿuP‹0‹NÿtÒÿV‹È‰ù zˆu‹ÏèZéÿÿ‹‰C‹Eü_…Éu…ÀuÇ €ë¹W €‰…Éy
MüèBëıÿ3À‹M$^‰‹Ã[ÉÂ  ÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìS‹] ‹ÑV3ö‰UøW‹}‹Æ‰Eü‰7‰w9E„®   …Û„¦   ‹MA9EsÇW €é›   ‹E‰Eä‹E‰uè‰uì‰uğ‰uôƒèt#ƒètƒèu#ƒMôÿÇEè   ‰uğëÇEè   ëÇEè   ‰Mì‹BMüQMäQ‹0ÿuP‹N ÿtÒÿV ‹È‰ù zˆu‹MøèUèÿÿ‹‰G‹Eü…Éu…ÀuÇ €ë¹W €‰…Éy
Müè>êıÿ3À‰‹Ç_^[ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìD¡ 3Å‰Eü‹ES‹]VW‹}‰M¼3É‰MÄ‰MÀ‰‰O…Ûty‹0MÀQhHf P‹ÿtÒÿ…Àx_‹MÀ…ÉtX‹UÈRQ‹p‹ÎÿtÒÿÖ‹M¼‹AMÄQMÈQ‹0P‹N\ÿtÒÿV\‰= zˆu‹M¼èqçÿÿ‰G‹…Àu9EÄuÇ €ëÇW €MÀèaéıÿƒ? }MÄèTéıÿ‹MÄ‹Ç‰‹Mü_^3Í[èa  ÉÂ ÌÌÌÌU‹ìƒì@¡ 3Å‰EüS‹]3Ò‰MÀ‰UÄW‹}‰‰W…ÛuÇW €é˜   ‹EÙîÙ]Ø‰EÈ‹E‰EÌ‰EĞ‰EÔ‹EV‰UÜÇEà   Ù Ù]äÙ@Ù]èÙ@Ù]ìÙ@‹AMÄÙ]ğÙ¨g Ù]ôÙ¤g QÙ]ø‹0MÈQP‹N\ÿtÒÿV\‰^= zˆu‹MÀèvæÿÿ‰G‹‹MÄ…Àu…ÉuÇ €ë3À…ÀyMÄèdèıÿ‹MÄ‰‹Ç‹Mü_3Í[è)`  ÉÂ ÌÌÌÌÌU‹ìV‹uƒ& ƒf ƒ} tMè,èıÿ‹Æ^]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒì$¡ 3Å‰EüS‹]‹Ñ‹MV3ö‰UÜ‹Æ‰EàW‹}‰7‰w…Ét}…Ûty‹Á‰uø$ÇEè   ¶À÷ØÇEì   ÇEğ   À‰uôƒáğƒàÁMà‰Eä‹BQj Mä‹0QP‹NÿtÒÿV‹Ğ‰ú zˆu‹MÜènåÿÿ‹‰G‹Eà…Òu…ÀuÇ €ëºW €‰…Òy
MàèWçıÿ3À‹Mü‰3Í‹Ç_^[è_  ÉÂ ÌÌÌÌÌÌÌÌj,¸+»èxq  ‹ñ‰uğ‹}‹]ƒ' ƒg …Û„Ø   ƒ} „Î   ƒ} „Ä   NL2À†F$PMÈÿĞ3Ò‰UüMä‹FQRj‹0Rÿu‹N8PÿtÒÿV8‹uğ‰= zˆu‹Îè¡äÿÿ‰G‹…ÀtƒMüÿMÈÿĞëiƒMüÿMÈÿĞ‹Mä‹Ã$¶Ğ÷ÚSÿuÒƒãğƒâÓèè  YY2ÀNL†F$PMÈÿĞÇEü   ‹Fj ÿu‹P‹q<‹ÎÿtÒÿÖëÇW €‹ÇèBp  Â ÌÌjP¸O»èœp  ‰MÌ‹}‹u‹M‹Uƒ' ƒg ‹]‹E$‰}À‰uÈ‰MÄ…ö„µ   …É„­   …Ò„¥   …Û„   …À„•   ‹H‹p‹ ‰EÔ¯Á‰MĞ¯Æ…Àt}‹‹J‹R‰EØEÔ‰Eä‹EĞÁ‰MÜ‰Eè2‹uÌ‰Eì2À‰UàNL†F$PM¤ÿĞƒeü MØ‹FQÿuÿuÈ‹0ÿsÿs‹¶¸   ‹Îÿ3ÿu ÿuÄPÿtÒÿÖƒMüÿM¤ÿĞëÇW €‹ÇèWo  Â  ÌÌh„   ¸˜»èeo  ‹ñ‰uğ‹]ƒ# ƒc ƒ} „  ƒ}  „  ‹}$…ÿ„ö   ƒ}, „ì   ƒ}0 „â   ƒ}4 „Ø   ƒ} „Î   NL2À†F$PM¸ÿĞƒeü pÿÿÿÿu4ÿu0ÿu,ÿu(ÿu ÿuÿuÿuè8ÎıÿÆEüƒì(‹F‹N‰EÜ‹E‰Eä‹E‰Eè‹Ä‰EÔ‰Mà‰}ìƒ`$ ‰eØÆEüxjYuÜÇ ü_ ó¥‰@$ÆEü…pÿÿÿjPÆEüè´çşÿƒÄ0‰= zˆu‹Mğèâÿÿ‰C‹ÆEü pÿÿÿèÕßıÿƒMüÿM¸ÿĞëÇW €‹Ãèım  Â0 U‹ììô  ¡ 3Å‰Eüƒ¥$şÿÿ EğSV‹uW‰ şÿÿP‹‹Ë‹Vè¨áÿÿ‹F$MØQ‹Ğ‰…(şÿÿ‹Ëè’áÿÿ‹~<EäP‹×‰½şÿÿ‹Ëè|áÿÿ3ÉƒÄA3Ò‰şÿÿ…Ût¯—B;Ór÷‰şÿÿ‹ù‹Áçÿ  ÷ßÿÁè	÷ßø¸PÃ  ‰½şÿÿ;øv‹ø‰…şÿÿh€  …,şÿÿj Pè-l  ‹Ç‰]¬Áà	ƒÄ‰E°‹…şÿÿƒ¥şÿÿ ‰E´‹F‰E¸‹F ‰E¼…Û„–   ‹F0Mğ‹½şÿÿ•\şÿÿ‰…şÿÿ‹F‹v+Á+ñ‰…şÿÿ)(şÿÿMğ¹‹‰BĞ‹‰R‹1‰B ‹…(şÿÿ‹‰BP‹D½Ø‰‚€   ‹…şÿÿ‹¸‰‚°   ‹…şÿÿ‹¸‰‚à   ‹D½äG‰‚  ‹…şÿÿ;ûr‹½şÿÿ‹ şÿÿ$şÿÿƒeÔ ƒeĞ Q‹MÀÇEÀ   ÇEÄ   ÇEÈ   ÇEÌ   ‹0j QP‹NÿtÒÿV‹ğ…öˆ  ƒ½$şÿÿ „  ‹[EäPj j‹3j ÿµ$şÿÿ‹N8SÿtÒÿV8‹ğ‰µşÿÿ…öˆ^  ‹UÀ…,şÿÿ‹Mäh”  Pè*  ‹YYj ÿµ$şÿÿ‹p<‹ÎSÿtÒÿÖ‹… şÿÿHƒ9 ‰şÿÿt!‹3Qjj ‹¶  ‹ÎSÿtÒÿÖ‹… şÿÿ‹Xƒşÿÿÿşÿÿ‹3ƒÀQPj‹¶  ‹Îj SÿtÒÿÖ‹… şÿÿ‹X…$şÿÿPjj ‹3S‹¶  ‹ÎÿtÒÿÖ‹… şÿÿ‹3j j ÿp‹¶  ‹ÎSÿtÒÿÖ‹3jjW‹¶¤   ‹ÎSÿtÒÿÖ‹…şÿÿ3ÿ‰½(şÿÿ98t‹3…(şÿÿPjW‹¶  ‹ÎSÿtÒÿÖ‹3…(şÿÿWPj‹¶  ‹ÎWSÿtÒÿÖ‹3…(şÿÿPjW‹¶  ‹ÎSÿtÒÿÖ‹µşÿÿ$şÿÿèaàıÿ‹Mü‹Æ_^3Í[è*X  ÉÂ ÌÌÌÌÌÌj0¸J|èˆj  ‹Ñ‰Uì‹]3öƒ# ƒc 9u„  9u„  ‹EjYƒèt%+Át+ÁtÇW €éğ   ÇEğ   ëÇEğ   ë‰MğŠE¶ø2À3ùJLÁç†B$PMÄÿĞƒeü Mà‹EìQWÿuğ‹@j ÿu‹0P‹N8ÿtÒÿV8€} ‹È‹uàuù
 zˆu3É3ö‹U…Òt‹Eä‰‹U …Òt‹Eè‰‹}ì‰ù zˆu‹ÏèJİÿÿ‹‰C…ÉtƒMüÿMÄÿĞë6ƒMüÿMÄÿĞ€} t#‹Ïèİÿÿ…Ày‹ÏÇ zˆèİÿÿ‰CëÇW €ƒ; }3ö‹E‰0‹Ãèi  Â ÌÌj¸K<è8i  ‹ñ‹}3Û‰‰_9]uÇW €ë;NL2À†F$PMØÿĞ‰]ü‹FSÿu‹P‹q<‹ÎÿtÒÿÖƒMüÿMØÿĞ‹Çè¦h  Â ÌÌÌÌÌÌU‹ìƒìSV‹u3ÀW‹ù‰Eø‹Ø‰‰F‰]ô9G t`EøPEğPè±  ‹È‹‰‹A‰F‹= zˆu‹Ïè)Üÿÿ‰F‹…À…   jEÿ‹ÏPÿuøEğPè”  ‹È‹‰> zˆ‹A‰Fugë[EôPEèPè±   ‹È‹‰‹A‰F‹= zˆu‹ÏèÉÛÿÿ‰F‹‹]ô…ÀuSjEÿ‹ÏPS     paddd   %xmm3,%xmm10
        movups  -16(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,202
        movdqa  352-128(%rax),%xmm0
        paddd   %xmm13,%xmm0
.byte   69,15,56,205,213
.byte   69,15,56,204,220
        movups  0(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movdqa  %xmm10,%xmm3
.byte   102,65,15,58,15,221,4
        paddd   %xmm3,%xmm11
        movups  16(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,202
        movdqa  384-128(%rax),%xmm0
        paddd   %xmm10,%xmm0
.byte   69,15,56,205,218
.byte   69,15,56,204,229
        movups  32(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movdqa  %xmm11,%xmm3
.byte   102,65,15,58,15,218,4
        paddd   %xmm3,%xmm12
        movups  48(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,202
        movdqa  416-128(%rax),%xmm0
        paddd   %xmm11,%xmm0
.byte   69,15,56,205,227
.byte   69,15,56,204,234
        cmpl    $11,%r11d
        jb      .Laesenclast3
        movups  64(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
        movups  80(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
        je      .Laesenclast3
        movups  96(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
        movups  112(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.Laesenclast3:
        aesenclast      %xmm5,%xmm6
        movups  16-112(%rcx),%xmm4
        nop
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movdqa  %xmm12,%xmm3
.byte   102,65,15,58,15,219,4
        paddd   %xmm3,%xmm13
        movups  48(%rdi),%xmm14
        xorps   %xmm15,%xmm14
        movups  %xmm6,32(%rsi,%rdi,1)
        xorps   %xmm14,%xmm6
        movups  -80(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
        movups  -64(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,202

        movdqa  448-128(%rax),%xmm0
        paddd   %xmm12,%xmm0
.byte   69,15,56,205,236
        movdqa  %xmm7,%xmm3
        movups  -48(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movups  -32(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,202

        movdqa  480-128(%rax),%xmm0
        paddd   %xmm13,%xmm0
        movups  -16(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
        movups  0(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
.byte   15,56,203,209
        pshufd  $0x0e,%xmm0,%xmm0
        movups  16(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.byte   15,56,203,202

        movups  32(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
        movups  48(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
        cmpl    $11,%r11d
        jb      .Laesenclast4
        movups  64(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
        movups  80(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
        je      .Laesenclast4
        movups  96(%rcx),%xmm4
        aesenc  %xmm5,%xmm6
        movups  112(%rcx),%xmm5
        aesenc  %xmm4,%xmm6
.Laesenclast4:
        aesenclast      %xmm5,%xmm6
        movups  16-112(%rcx),%xmm4
        nop

        paddd   %xmm9,%xmm2
        paddd   %xmm8,%xmm1

        decq    %rdx
        movups  %xmm6,48(%rsi,%rdi,1)
        leaq    64(%rdi),%rdi
        jnz     .Loop_shaext

        pshufd  $0xb1,%xmm2,%xmm2
        pshufd  $0x1b,%xmm1,%xmm3
        pshufd  $0xb1,%xmm1,%xmm1
        punpckhqdq      %xmm2,%xmm1
.byte   102,15,58,15,211,8

        movups  %xmm6,(%r8)
        movdqu  %xmm1,(%r9)
        movdqu  %xmm2,16(%r9)
        .byte   0xf3,0xc3
.cfi_endproc
.size   aesni_cbc_sha256_enc_shaext,.-aesni_cbc_sha256_enc_shaext
        .section ".note.gnu.property", "a"
        .p2align 3
        .long 1f - 0f
        .long 4f - 1f
        .long 5
0:
        # "GNU" encoded with .byte, since .asciz isn't supported
        # on Solaris.
        .byte 0x47
        .byte 0x4e
        .byte 0x55
        .byte 0
1:
        .p2align 3
        .long 0xc0000002
        .long 3f - 2f
2:
        .long 3
3:
        .p2align 3
4:
