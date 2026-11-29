default rel
%define XMMWORD
%define YMMWORD
%define ZMMWORD
section .text code align=64


EXTERN  OPENSSL_ia32cap_P

global  bn_mul_mont_gather5

ALIGN   64
bn_mul_mont_gather5:
        mov     QWORD[8+rsp],rdi        ;WIN64 prologue
        mov     QWORD[16+rsp],rsi
        mov     rax,rsp
$L$SEH_begin_bn_mul_mont_gather5:
        mov     rdi,rcx
        mov     rsi,rdx
        mov     rdx,r8
        mov     rcx,r9
        mov     r8,QWORD[40+rsp]
        mov     r9,QWORD[48+rsp]



        mov     r9d,r9d
        mov     rax,rsp

        test    r9d,7
        jnz     NEAR $L$mul_enter
        mov     r11d,DWORD[((OPENSSL_ia32cap_P+8))]
        jmp     NEAR $L$mul4x_enter

ALIGN   16
$L$mul_enter:
        movd    xmm5,DWORD[56+rsp]
        push    rbx

        push    rbp

        push    r12

        push    r13

        push    r14

        push    r15


        neg     r9
        mov     r11,rsp
        lea     r10,[((-280))+r9*8+rsp]
        neg     r9
        and     r10,-1024









        sub     r11,r10
        and     r11,-4096
        lea     rsp,[r11*1+r10]
        mov     r11,QWORD[rsp]
        cmp     rsp,r10
        ja      NEAR $L$mul_page_walk
        jmp     NEAR $L$mul_page_walk_done

$L$mul_page_walk:
        lea     rsp,[((-4096))+rsp]
        mov     r11,QWORD[rsp]
        cmp     rsp,r10
        ja      NEAR $L$mul_page_walk
$L$mul_page_walk_done:

        lea     r10,[$L$inc]
        mov     QWORD[8+r9*8+rsp],rax

$L$mul_body:

        lea     r12,[128+rdx]
        movdqa  xmm0,XMMWORD[r10]
        movdqa  xmm1,XMMWORD[16+r10]
        lea     r10,[((24-112))+r9*8+rsp]
        and     r10,-16

        pshufd  xmm5,xmm5,0
        movdqa  xmm4,xmm1
        movdqa  xmm2,xmm1
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
DB      0x67
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[112+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[128+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[144+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[160+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[176+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[192+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[208+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[224+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[240+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[256+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[272+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[288+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[304+r10],xmm0

        paddd   xmm3,xmm2
DB      0x67
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[320+r10],xmm1

        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[336+r10],xmm2
        pand    xmm0,XMMWORD[64+r12]

        pand    xmm1,XMMWORD[80+r12]
        pand    xmm2,XMMWORD[96+r12]
        movdqa  XMMWORD[352+r10],xmm3
        pand    xmm3,XMMWORD[112+r12]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[((-128))+r12]
        movdqa  xmm5,XMMWORD[((-112))+r12]
        movdqa  xmm2,XMMWORD[((-96))+r12]
        pand    xmm4,XMMWORD[112+r10]
        movdqa  xmm3,XMMWORD[((-80))+r12]
        pand    xmm5,XMMWORD[128+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[144+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[160+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[((-64))+r12]
        movdqa  xmm5,XMMWORD[((-48))+r12]
        movdqa  xmm2,XMMWORD[((-32))+r12]
        pand    xmm4,XMMWORD[176+r10]
        movdqa  xmm3,XMMWORD[((-16))+r12]
        pand    xmm5,XMMWORD[192+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[208+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[224+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[r12]
        movdqa  xmm5,XMMWORD[16+r12]
        movdqa  xmm2,XMMWORD[32+r12]
        pand    xmm4,XMMWORD[240+r10]
        movdqa  xmm3,XMMWORD[48+r12]
        pand    xmm5,XMMWORD[256+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[272+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[288+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        por     xmm0,xmm1
        pshufd  xmm1,xmm0,0x4e
        por     xmm0,xmm1
        lea     r12,[256+r12]
DB      102,72,15,126,195

        mov     r8,QWORD[r8]
        mov     rax,QWORD[rsi]

        xor     r14,r14
        xor     r15,r15

        mov     rbp,r8
        mul     rbx
        mov     r10,rax
        mov     rax,QWORD[rcx]

        imul    rbp,r10
        mov     r11,rdx

        mul     rbp
        add     r10,rax
        mov     rax,QWORD[8+rsi]
        adc     rdx,0
        mov     r13,rdx

        lea     r15,[1+r15]
        jmp     NEAR $L$1st_enter

ALIGN   16
$L$1st:
        add     r13,rax
        mov     rax,QWORD[r15*8+rsi]
        adc     rdx,0
        add     r13,r11
        mov     r11,r10
        adc     rdx,0
        mov     QWORD[((-16))+r15*8+rsp],r13
        mov     r13,rdx

$L$1st_enter:
        mul     rbx
        add     r11,rax
        mov     rax,QWORD[r15*8+rcx]
        adc     rdx,0
        lea     r15,[1+r15]
        mov     r10,rdx

        mul     rbp
        cmp     r15,r9
        jne     NEAR $L$1st


        add     r13,rax
        adc     rdx,0
        add     r13,r11
        adc     rdx,0
        mov     QWORD[((-16))+r9*8+rsp],r13
        mov     r13,rdx
        mov     r11,r10

        xor     rdx,rdx
        add     r13,r11
        adc     rdx,0
        mov     QWORD[((-8))+r9*8+rsp],r13
        mov     QWORD[r9*8+rsp],rdx

        lea     r14,[1+r14]
        jmp     NEAR $L$outer
ALIGN   16
$L$outer:
        lea     rdx,[((24+128))+r9*8+rsp]
        and     rdx,-16
        pxor    xmm4,xmm4
        pxor    xmm5,xmm5
        movdqa  xmm0,XMMWORD[((-128))+r12]
        movdqa  xmm1,XMMWORD[((-112))+r12]
        movdqa  xmm2,XMMWORD[((-96))+r12]
        movdqa  xmm3,XMMWORD[((-80))+r12]
        pand    xmm0,XMMWORD[((-128))+rdx]
        pand    xmm1,XMMWORD[((-112))+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[((-96))+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[((-80))+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[((-64))+r12]
        movdqa  xmm1,XMMWORD[((-48))+r12]
        movdqa  xmm2,XMMWORD[((-32))+r12]
        movdqa  xmm3,XMMWORD[((-16))+r12]
        pand    xmm0,XMMWORD[((-64))+rdx]
        pand    xmm1,XMMWORD[((-48))+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[((-32))+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[((-16))+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[r12]
        movdqa  xmm1,XMMWORD[16+r12]
        movdqa  xmm2,XMMWORD[32+r12]
        movdqa  xmm3,XMMWORD[48+r12]
        pand    xmm0,XMMWORD[rdx]
        pand    xmm1,XMMWORD[16+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[32+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[48+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[64+r12]
        movdqa  xmm1,XMMWORD[80+r12]
        movdqa  xmm2,XMMWORD[96+r12]
        movdqa  xmm3,XMMWORD[112+r12]
        pand    xmm0,XMMWORD[64+rdx]
        pand    xmm1,XMMWORD[80+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[96+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[112+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        por     xmm4,xmm5
        pshufd  xmm0,xmm4,0x4e
        por     xmm0,xmm4
        lea     r12,[256+r12]

        mov     rax,QWORD[rsi]
DB      102,72,15,126,195

        xor     r15,r15
        mov     rbp,r8
        mov     r10,QWORD[rsp]

        mul     rbx
        add     r10,rax
        mov     rax,QWORD[rcx]
        adc     rdx,0

        imul    rbp,r10
        mov     r11,rdx

        mul     rbp
        add     r10,rax
        mov     rax,QWORD[8+rsi]
        adc     rdx,0
        mov     r10,QWORD[8+rsp]
        mov     r13,rdx

        lea     r15,[1+r15]
        jmp     NEAR $L$inner_enter

ALIGN   16
$L$inner:
        add     r13,rax
        mov     rax,QWORD[r15*8+rsi]
        adc     rdx,0
        add     r13,r10
        mov     r10,QWORD[r15*8+rsp]
        adc     rdx,0
        mov     QWORD[((-16))+r15*8+rsp],r13
        mov     r13,rdx

$L$inner_enter:
        mul     rbx
        add     r11,rax
        mov     rax,QWORD[r15*8+rcx]
        adc     rdx,0
        add     r10,r11
        mov     r11,rdx
        adc     r11,0
        lea     r15,[1+r15]

        mul     rbp
        cmp     r15,r9
        jne     NEAR $L$inner

        add     r13,rax
        adc     rdx,0
        add     r13,r10
        mov     r10,QWORD[r9*8+rsp]
        adc     rdx,0
        mov     QWORD[((-16))+r9*8+rsp],r13
        mov     r13,rdx

        xor     rdx,rdx
        add     r13,r11
        adc     rdx,0
        add     r13,r10
        adc     rdx,0
        mov     QWORD[((-8))+r9*8+rsp],r13
        mov     QWORD[r9*8+rsp],rdx

        lea     r14,[1+r14]
        cmp     r14,r9
        jb      NEAR $L$outer

        xor     r14,r14
        mov     rax,QWORD[rsp]
        lea     rsi,[rsp]
        mov     r15,r9
        jmp     NEAR $L$sub
ALIGN   16
$L$sub: sbb     rax,QWORD[r14*8+rcx]
        mov     QWORD[r14*8+rdi],rax
        mov     rax,QWORD[8+r14*8+rsi]
        lea     r14,[1+r14]
        dec     r15
        jnz     NEAR $L$sub

        sbb     rax,0
        mov     rbx,-1
        xor     rbx,rax
        xor     r14,r14
        mov     r15,r9

$L$copy:
        mov     rcx,QWORD[r14*8+rdi]
        mov     rdx,QWORD[r14*8+rsp]
        and     rcx,rbx
        and     rdx,rax
        mov     QWORD[r14*8+rsp],r14
        or      rdx,rcx
        mov     QWORD[r14*8+rdi],rdx
        lea     r14,[1+r14]
        sub     r15,1
        jnz     NEAR $L$copy

        mov     rsi,QWORD[8+r9*8+rsp]

        mov     rax,1

        mov     r15,QWORD[((-48))+rsi]

        mov     r14,QWORD[((-40))+rsi]

        mov     r13,QWORD[((-32))+rsi]

        mov     r12,QWORD[((-24))+rsi]

        mov     rbp,QWORD[((-16))+rsi]

        mov     rbx,QWORD[((-8))+rsi]

        lea     rsp,[rsi]

$L$mul_epilogue:
        mov     rdi,QWORD[8+rsp]        ;WIN64 epilogue
        mov     rsi,QWORD[16+rsp]
        DB      0F3h,0C3h               ;repret

$L$SEH_end_bn_mul_mont_gather5:

ALIGN   32
bn_mul4x_mont_gather5:
        mov     QWORD[8+rsp],rdi        ;WIN64 prologue
        mov     QWORD[16+rsp],rsi
        mov     rax,rsp
$L$SEH_begin_bn_mul4x_mont_gather5:
        mov     rdi,rcx
        mov     rsi,rdx
        mov     rdx,r8
        mov     rcx,r9
        mov     r8,QWORD[40+rsp]
        mov     r9,QWORD[48+rsp]



DB      0x67
        mov     rax,rsp

$L$mul4x_enter:
        and     r11d,0x80108
        cmp     r11d,0x80108
        je      NEAR $L$mulx4x_enter
        push    rbx

        push    rbp

        push    r12

        push    r13

        push    r14

        push    r15

$L$mul4x_prologue:

DB      0x67
        shl     r9d,3
        lea     r10,[r9*2+r9]
        neg     r9










        lea     r11,[((-320))+r9*2+rsp]
        mov     rbp,rsp
        sub     r11,rdi
        and     r11,4095
        cmp     r10,r11
        jb      NEAR $L$mul4xsp_alt
        sub     rbp,r11
        lea     rbp,[((-320))+r9*2+rbp]
        jmp     NEAR $L$mul4xsp_done

ALIGN   32
$L$mul4xsp_alt:
        lea     r10,[((4096-320))+r9*2]
        lea     rbp,[((-320))+r9*2+rbp]
        sub     r11,r10
        mov     r10,0
        cmovc   r11,r10
        sub     rbp,r11
$L$mul4xsp_done:
        and     rbp,-64
        mov     r11,rsp
        sub     r11,rbp
        and     r11,-4096
        lea     rsp,[rbp*1+r11]
        mov     r10,QWORD[rsp]
        cmp     rsp,rbp
        ja      NEAR $L$mul4x_page_walk
        jmp     NEAR $L$mul4x_page_walk_done

$L$mul4x_page_walk:
        lea     rsp,[((-4096))+rsp]
        mov     r10,QWORD[rsp]
        cmp     rsp,rbp
        ja      NEAR $L$mul4x_page_walk
$L$mul4x_page_walk_done:

        neg     r9

        mov     QWORD[40+rsp],rax

$L$mul4x_body:

        call    mul4x_internal

        mov     rsi,QWORD[40+rsp]

        mov     rax,1

        mov     r15,QWORD[((-48))+rsi]

        mov     r14,QWORD[((-40))+rsi]

        mov     r13,QWORD[((-32))+rsi]

        mov     r12,QWORD[((-24))+rsi]

        mov     rbp,QWORD[((-16))+rsi]

        mov     rbx,QWORD[((-8))+rsi]

        lea     rsp,[rsi]

$L$mul4x_epilogue:
        mov     rdi,QWORD[8+rsp]        ;WIN64 epilogue
        mov     rsi,QWORD[16+rsp]
        DB      0F3h,0C3h               ;repret

$L$SEH_end_bn_mul4x_mont_gather5:


ALIGN   32
mul4x_internal:

        shl     r9,5
        movd    xmm5,DWORD[56+rax]
        lea     rax,[$L$inc]
        lea     r13,[128+r9*1+rdx]
        shr     r9,5
        movdqa  xmm0,XMMWORD[rax]
        movdqa  xmm1,XMMWORD[16+rax]
        lea     r10,[((88-112))+r9*1+rsp]
        lea     r12,[128+rdx]

        pshufd  xmm5,xmm5,0
        movdqa  xmm4,xmm1
DB      0x67,0x67
        movdqa  xmm2,xmm1
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
DB      0x67
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[112+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[128+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[144+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[160+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[176+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[192+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[208+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[224+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[240+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[256+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[272+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[288+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[304+r10],xmm0

        paddd   xmm3,xmm2
DB      0x67
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[320+r10],xmm1

        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[336+r10],xmm2
        pand    xmm0,XMMWORD[64+r12]

        pand    xmm1,XMMWORD[80+r12]
        pand    xmm2,XMMWORD[96+r12]
        movdqa  XMMWORD[352+r10],xmm3
        pand    xmm3,XMMWORD[112+r12]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[((-128))+r12]
        movdqa  xmm5,XMMWORD[((-112))+r12]
        movdqa  xmm2,XMMWORD[((-96))+r12]
        pand    xmm4,XMMWORD[112+r10]
        movdqa  xmm3,XMMWORD[((-80))+r12]
        pand    xmm5,XMMWORD[128+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[144+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[160+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[((-64))+r12]
        movdqa  xmm5,XMMWORD[((-48))+r12]
        movdqa  xmm2,XMMWORD[((-32))+r12]
        pand    xmm4,XMMWORD[176+r10]
        movdqa  xmm3,XMMWORD[((-16))+r12]
        pand    xmm5,XMMWORD[192+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[208+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[224+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[r12]
        movdqa  xmm5,XMMWORD[16+r12]
        movdqa  xmm2,XMMWORD[32+r12]
        pand    xmm4,XMMWORD[240+r10]
        movdqa  xmm3,XMMWORD[48+r12]
        pand    xmm5,XMMWORD[256+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[272+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[288+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        por     xmm0,xmm1
        pshufd  xmm1,xmm0,0x4e
        por     xmm0,xmm1
        lea     r12,[256+r12]
DB      102,72,15,126,195

        mov     QWORD[((16+8))+rsp],r13
        mov     QWORD[((56+8))+rsp],rdi

        mov     r8,QWORD[r8]
        mov     rax,QWORD[rsi]
        lea     rsi,[r9*1+rsi]
        neg     r9

        mov     rbp,r8
        mul     rbx
        mov     r10,rax
        mov     rax,QWORD[rcx]

        imul    rbp,r10
        lea     r14,[((64+8))+rsp]
        mov     r11,rdx

        mul     rbp
        add     r10,rax
        mov     rax,QWORD[8+r9*1+rsi]
        adc     rdx,0
        mov     rdi,rdx

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[8+rcx]
        adc     rdx,0
        mov     r10,rdx

        mul     rbp
        add     rdi,rax
        mov     rax,QWORD[16+r9*1+rsi]
        adc     rdx,0
        add     rdi,r11
        lea     r15,[32+r9]
        lea     rcx,[32+rcx]
        adc     rdx,0
        mov     QWORD[r14],rdi
        mov     r13,rdx
        jmp     NEAR $L$1st4x

ALIGN   32
$L$1st4x:
        mul     rbx
        add     r10,rax
        mov     rax,QWORD[((-16))+rcx]
        lea     r14,[32+r14]
        adc     rdx,0
        mov     r11,rdx

        mul     rbp
        add     r13,rax
        mov     rax,QWORD[((-8))+r15*1+rsi]
        adc     rdx,0
        add     r13,r10
        adc     rdx,0
        mov     QWORD[((-24))+r14],r13
        mov     rdi,rdx

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[((-8))+rcx]
        adc     rdx,0
        mov     r10,rdx

        mul     rbp
        add     rdi,rax
        mov     rax,QWORD[r15*1+rsi]
        adc     rdx,0
        add     rdi,r11
        adc     rdx,0
        mov     QWORD[((-16))+r14],rdi
        mov     r13,rdx

        mul     rbx
        add     r10,rax
        mov     rax,QWORD[rcx]
        adc     rdx,0
        mov     r11,rdx

        mul     rbp
        add     r13,rax
        mov     rax,QWORD[8+r15*1+rsi]
        adc     rdx,0
        add     r13,r10
        adc     rdx,0
        mov     QWORD[((-8))+r14],r13
        mov     rdi,rdx

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[8+rcx]
        adc     rdx,0
        mov     r10,rdx

        mul     rbp
        add     rdi,rax
        mov     rax,QWORD[16+r15*1+rsi]
        adc     rdx,0
        add     rdi,r11
        lea     rcx,[32+rcx]
        adc     rdx,0
        mov     QWORD[r14],rdi
        mov     r13,rdx

        add     r15,32
        jnz     NEAR $L$1st4x

        mul     rbx
        add     r10,rax
        mov     rax,QWORD[((-16))+rcx]
        lea     r14,[32+r14]
        adc     rdx,0
        mov     r11,rdx

        mul     rbp
        add     r13,rax
        mov     rax,QWORD[((-8))+rsi]
        adc     rdx,0
        add     r13,r10
        adc     rdx,0
        mov     QWORD[((-24))+r14],r13
        mov     rdi,rdx

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[((-8))+rcx]
        adc     rdx,0
        mov     r10,rdx

        mul     rbp
        add     rdi,rax
        mov     rax,QWORD[r9*1+rsi]
        adc     rdx,0
        add     rdi,r11
        adc     rdx,0
        mov     QWORD[((-16))+r14],rdi
        mov     r13,rdx

        lea     rcx,[r9*1+rcx]

        xor     rdi,rdi
        add     r13,r10
        adc     rdi,0
        mov     QWORD[((-8))+r14],r13

        jmp     NEAR $L$outer4x

ALIGN   32
$L$outer4x:
        lea     rdx,[((16+128))+r14]
        pxor    xmm4,xmm4
        pxor    xmm5,xmm5
        movdqa  xmm0,XMMWORD[((-128))+r12]
        movdqa  xmm1,XMMWORD[((-112))+r12]
        movdqa  xmm2,XMMWORD[((-96))+r12]
        movdqa  xmm3,XMMWORD[((-80))+r12]
        pand    xmm0,XMMWORD[((-128))+rdx]
        pand    xmm1,XMMWORD[((-112))+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[((-96))+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[((-80))+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[((-64))+r12]
        movdqa  xmm1,XMMWORD[((-48))+r12]
        movdqa  xmm2,XMMWORD[((-32))+r12]
        movdqa  xmm3,XMMWORD[((-16))+r12]
        pand    xmm0,XMMWORD[((-64))+rdx]
        pand    xmm1,XMMWORD[((-48))+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[((-32))+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[((-16))+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[r12]
        movdqa  xmm1,XMMWORD[16+r12]
        movdqa  xmm2,XMMWORD[32+r12]
        movdqa  xmm3,XMMWORD[48+r12]
        pand    xmm0,XMMWORD[rdx]
        pand    xmm1,XMMWORD[16+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[32+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[48+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[64+r12]
        movdqa  xmm1,XMMWORD[80+r12]
        movdqa  xmm2,XMMWORD[96+r12]
        movdqa  xmm3,XMMWORD[112+r12]
        pand    xmm0,XMMWORD[64+rdx]
        pand    xmm1,XMMWORD[80+rdx]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[96+rdx]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[112+rdx]
        por     xmm4,xmm2
        por     xmm5,xmm3
        por     xmm4,xmm5
        pshufd  xmm0,xmm4,0x4e
        por     xmm0,xmm4
        lea     r12,[256+r12]
DB      102,72,15,126,195

        mov     r10,QWORD[r9*1+r14]
        mov     rbp,r8
        mul     rbx
        add     r10,rax
        mov     rax,QWORD[rcx]
        adc     rdx,0

        imul    rbp,r10
        mov     r11,rdx
        mov     QWORD[r14],rdi

        lea     r14,[r9*1+r14]

        mul     rbp
        add     r10,rax
        mov     rax,QWORD[8+r9*1+rsi]
        adc     rdx,0
        mov     rdi,rdx

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[8+rcx]
        adc     rdx,0
        add     r11,QWORD[8+r14]
        adc     rdx,0
        mov     r10,rdx

        mul     rbp
        add     rdi,rax
        mov     rax,QWORD[16+r9*1+rsi]
        adc     rdx,0
        add     rdi,r11
        lea     r15,[32+r9]
        lea     rcx,[32+rcx]
        adc     rdx,0
        mov     r13,rdx
        jmp     NEAR $L$inner4x

ALIGN   32
$L$inner4x:
        mul     rbx
        add     r10,rax
        mov     rax,QWORD[((-16))+rcx]
        adc     rdx,0
        add     r10,QWORD[16+r14]
        lea     r14,[32+r14]
        adc     rdx,0
        mov     r11,rdx

        mul     rbp
ÿM”ιοRύÿ‹M€ιηRύÿ‹M€ƒΑιάRύÿ‹M€ƒΑιΡRύÿ‹M€ƒΑιΖRύÿMΰι®ύÿM°ι)ΜύÿM°ιk®ύÿM°ιΜύÿ‹M”ιiύÿ‹T$B‹8ÿÿÿ3Θθ2Υÿÿ‹Jό3Θθ(ΥÿÿΈHάι)ζÿÿMΠιrSύÿMΜι^VώÿMθιVVώÿMΜιVRύÿ‹MΜιFVώÿMΐιFRύÿ‹MΌι6VώÿMΜι6Rύÿ‹MΌι.Rύÿ‹M΄ι&Rύÿ‹EΔƒΰ„   ƒeΔώ‹MΈιVªÿÿΓMθιRύÿ‹T$B‹J°3ΘθΤÿÿ‹Jό3Θθ’ΤÿÿΈhήι“εÿÿ‹MπιΨQύÿ‹MπƒΑιΝQύÿ‹MπƒΑιΒQύÿ‹MπƒΑι·Qύÿ‹T$B‹Jτ3ΘθNΤÿÿΈ ίιOεÿÿ‹MπιΛύÿ‹T$B‹Jψ3Θθ+ΤÿÿΈDίι,εÿÿjHÿuμθ(ΤÿÿYYΓ‹MθιdQύÿ‹Eπƒΰ„   ƒeπώ‹Mι”©ÿÿΓ‹T$B‹Jδ3ΘθβΣÿÿΈpίιγδÿÿMΠι QύÿMΈιQύÿMΔιQύÿMΈιPpύÿ‹Eθƒΰ„   ƒeθώ‹Mι8pύÿΓ‹MιgQύÿ‹MƒΑι\Qύÿ‹T$B‹J΄3Θθ{ΣÿÿΈ¬ίι|δÿÿ‹…Πϋÿÿƒΰ„   ƒ¥Πϋÿÿύ‹°ϋÿÿιΐΙύÿΓjÿµΜϋÿÿθSΣÿÿYYΓ‹…Πϋÿÿƒΰ„   ƒ¥Πϋÿÿώ‹°ϋÿÿιΙύÿΓΨϋÿÿιΩfύÿ‹ΜϋÿÿιΞfύÿ‹T$B‹¬ϋÿÿ3ΘθσÒÿÿ‹Jό3ΘθιÒÿÿΈΰικγÿÿMΔιooύÿMθιYΙύÿMδιQΙύÿMΰι/ΙύÿM¨ÿ%Π‹T$B‹J¤3Θθ¥ÒÿÿΈTΰι¦γÿÿMΔιcPύÿMΠι[PύÿMΔιoύÿ‹Eπƒΰ„   ƒeπώMθιΫΘύÿΓjÿuδθqÒÿÿYYΓ‹Mθιfύÿ‹T$B‹Jΐ3ΘθDÒÿÿΈ ΰιEγÿÿ‹Mάιωeύÿ‹T$B‹JΠ3Θθ!ÒÿÿΈτΰι"γÿÿMΌιίOύÿMδι_Oύÿ‹MΨιWOύÿ‹MΤιGSώÿMΰι§ÿÿMθι?Oύÿ‹MΘι7Oύÿ‹MΜι'SώÿMΠιo§ÿÿ‹T$B‹JΈ3ΘθΎΡÿÿΈ αιΏβÿÿMπιOύÿMμιόNύÿ‹T$B‹Jθ3Θθ“ΡÿÿΈαι”βÿÿMΤιHeύÿDÿÿÿιFOύÿPÿÿÿι;Oύÿ\ÿÿÿι0Oύÿlÿÿÿι%Oύÿ‹…@ÿÿÿƒΰ„   ƒ¥@ÿÿÿώM ιΗύÿΓj$ÿuθ=ΡÿÿYYΓ‹MƒΑι¶mύÿ$ÿÿÿιZώÿ‹M”ιÒdύÿM¤ιΚdύÿMΌιΒdύÿ‹M”ιΊdύÿMΌι²dύÿM¤ιªdύÿ‹M”ιΆdύÿMΌιdύÿM¤ι’dύÿÿÿÿι°Yώÿ‹M”ιdύÿ‹M”ιwdύÿ‹T$B‹ÿÿÿ3ΘθΠÿÿ‹Jψ3Θθ’ΠÿÿΈΘαι“αÿÿMΨιGdύÿMΨι?dύÿ‹T$B‹JΤ3ΘθgΠÿÿ‹Jό3Θθ]ΠÿÿΈγι^αÿÿ‹Mμιdύÿ‹T$B‹Jΰ3Θθ:ΠÿÿΈLγι;αÿÿMΨιοcύÿ‹T$B‹Jΐ3ΘθΠÿÿ‹Jό3ΘθΠÿÿΈxγιαÿÿ‹MΠιSMύÿMΨιΊcύÿ‹T$B‹JΜ3ΘθβΟÿÿ‹Jό3ΘθΨΟÿÿΈ¤γιΩΰÿÿ‹MπιMύÿ‹T$B‹Jτ3ΘθµΟÿÿΈΨγι¶ΰÿÿ‹MπιϋLύÿ‹T$B‹Jμ3Θθ’ΟÿÿΈδι“ΰÿÿMπιΨLύÿ‹T$B‹Jμ3ΘθoΟÿÿΈ0διpΰÿÿMδιΒΟύÿMμιΥΤύÿ‹T$B‹Jΰ3ΘθDΟÿÿΈ\διEΰÿÿ‹MμƒΑιΠΓύÿMπι Tύÿ‹MμƒΑιμLύÿ‹T$B‹Jθ3ΘθΟÿÿΈδιΰÿÿ‹MμƒΑιΕΓύÿMπιΗSύÿ‹MμƒΑι³Lύÿ‹T$B‹Jθ3ΘθÒΞÿÿΈΜδιΣίÿÿ‹T$B‹Jά3Θθ·ΞÿÿΈειΈίÿÿ‹MμƒΑιγΔύÿMπιsSύÿ‹MμƒΑι_Lύÿ‹T$B‹Jθ3Θθ~ΞÿÿΈ`ειίÿÿ‹Eπƒΰ„   ƒeπώ‹Mμι#bύÿΓ‹T$B‹Jθ3ΘθJΞÿÿΈειKίÿÿθοÿÿιΊΞύÿ‹T$B‹ΰοÿÿ3Θθ!Ξÿÿ‹Jό3ΘθΞÿÿΈΘειίÿÿMΰιΦύÿ‹T$B‹Jά3ΘθτΝÿÿΈτειυήÿÿMμιΩΥύÿ‹T$B‹Jΰ3ΘθΡΝÿÿΈ ζιÒήÿÿ‹T$B‹JΤ3Θθ¶ΝÿÿΈLζι·ήÿÿ‹T$B‹JΘ3Θθ›ΝÿÿΈ¤ζιήÿÿ‹T$B‹Jά3Θθ€ΝÿÿΈόζιήÿÿMθιΤÒύÿ‹T$B‹Jδ3Θθ]ΝÿÿΈTηι^ήÿÿ‹MπƒΑιτ¥ύÿ‹T$B‹Jτ3Θθ7ΝÿÿΈ€ηι8ήÿÿ‹Eπƒΰ„   ƒeπύ‹MιµΆÿÿΓ‹Eπƒΰ„   ƒeπώ‹MιΆÿÿΓ‹T$B‹Jμ3ΘθκΜÿÿΈ¬ηιλέÿÿMπιΧύÿ‹Mθι(Jύÿ‹MθƒΑιJύÿ‹MθƒΑιJύÿ‹MθƒΑιJύÿ‹MμƒΑιP¥ύÿ‹T$B‹Jδ3Θθ“ΜÿÿΈΰηι”έÿÿ‹Eπƒΰ„   ƒeπύ‹MιΆÿÿΓ‹Eπƒΰ„   ƒeπϋ‹Mιψ΅ÿÿΓ‹Eπƒΰ„   ƒeπχ‹Mιί΅ÿÿΓ‹Eπƒΰ„   ƒeπώ‹MιΖ΅ÿÿΓ‹T$B‹Jμ3ΘθΜÿÿΈ4θιέÿÿ‹MπƒΑι®Ωύÿ‹MπιϋΩύÿ‹MπƒΑ ιBΒύÿ‹Mπι%Ϊύÿ‹T$B‹Jτ3ΘθΣΛÿÿΈxθιΤάÿÿ‹MπιΕΩύÿ‹MπƒΑ ιΒύÿ‹MπιοΩύÿ‹T$B‹Jτ3ΘθΛÿÿΈΌθιάÿÿ‹MπιΜΩύÿ‹T$B‹Jτ3ΘθzΛÿÿΈψθι{άÿÿ‹MπƒΑιΪύÿ‹MπƒΑι*Iύÿ‹T$B‹Jμ3ΘθIΛÿÿΈ$ιιJάÿÿ‹Eπƒΰ„   ƒeπύ‹MμιΗ ÿÿΓ‹Eπƒΰ„   ƒeπϋ‹Mμι® ÿÿΓ‹Mθι]Hύÿ‹MδιUHύÿ‹Eπƒΰ„   ƒeπώ‹Mμι… ÿÿΓ‹T$B‹Jΰ3ΘθΣΚÿÿΈXιιΤΫÿÿ‹MπιYgύÿ‹MπƒΑι&Αύÿ‹T$B‹Jμ3Θθ¥ΚÿÿΈ¤ιι¦ΫÿÿMάιXδύÿ‹T$B‹JΨ3Θθ‚ΚÿÿΈΨιιƒΫÿÿMΨιΖδύÿ‹T$B‹JΤ3Θθ_ΚÿÿΈκι`Ϋÿÿ‹T$B‹Jΰ3ΘθDΚÿÿΈ0κιEΫÿÿMμι9Òύÿ‹T$B‹Jθ3Θθ!ΚÿÿΈκι"ΫÿÿMμιÒύÿ‹T$B‹Jθ3ΘθώΙÿÿΈ΄κιÿΪÿÿ‹Mπι„fύÿ‹MπƒΑιQΐύÿ‹T$B‹Jτ3ΘθΠΙÿÿΈΰκιΡΪÿÿ‹MμιGύÿ‹Eπƒΰ„   ƒeπώ‹MιφJώÿΓ‹T$B‹Jθ3Θθ”ΙÿÿΈλι•ΪÿÿMιΪFύÿMΤÿ%ΠMπιΙFύÿ‹T$B‹JΠ3Θθ`ΙÿÿΈHλιaΪÿÿ‹M”ιlώÿ‹`ÿÿÿι¦σύÿ‹T$B‹Tÿÿÿ3Θθ/Ιÿÿ‹Jό3Θθ%ΙÿÿΈ„λι&Ϊÿÿ‹Mπι1ώÿ‹T$B‹Jτ3ΘθΙÿÿΈΈλιΪÿÿ‹MπιSσύÿ‹Mπιώÿ‹T$B‹Jτ3ΘθΧΘÿÿΈδλιΨΩÿÿ‹Mΰι&ώÿ‹MμιΥυύÿ‹T$B‹JΌ3Θθ¬ΘÿÿΈμι­Ωÿÿ‹Mπιϋώÿ‹T$B‹Jψ3Θθ‰ΘÿÿΈLμιΩÿÿ‹Ψύÿÿι:ώÿ‹ΨύÿÿƒΑιΎEύÿ‹ΨύÿÿƒΑι°Eύÿ‹ΨύÿÿƒΑιΆEύÿ‹ώÿÿιDώÿ‹ΨύÿÿƒΑι	ώÿ‹ΨύÿÿƒΑ$ÿ%(ΠώÿÿιΚςύÿ ώÿÿιTώÿ ώÿÿι)ώÿM”ιUFύÿxÿÿÿιJFύÿxÿÿÿι[ώÿxÿÿÿι4FύÿjHÿµώÿÿθάΗÿÿYYΓ(ώÿÿιEύÿόύÿÿι
Eύÿψύÿÿι[ώÿόύÿÿιτDύÿ@ώÿÿιιDύÿ8ώÿÿιήDύÿ4ώÿÿι/ώÿ8ώÿÿιΘDύÿ@ώÿÿι½Dύÿ8ώÿÿι²Dύÿ4ώÿÿιώÿ8ώÿÿιDύÿj8ÿµώÿÿθHΗÿÿYYΓHώÿÿιDύÿώÿÿιvDύÿώÿÿιΗώÿώÿÿι`Dύÿπύÿÿιπώÿ@ώÿÿιJDύÿ(ώÿÿι?Dύÿ,ώÿÿι4Dύÿόύÿÿι)DύÿώÿÿιDύÿώÿÿιDύÿ8ώÿÿιDύÿπύÿÿι½σύÿ‹ώÿÿιϋώÿ ώÿÿιΧώÿώÿÿιηπύÿ‹ώÿÿι—ώÿ‹T$B‹΄ύÿÿ3ΘθeΖÿÿ‹Jό3Θθ[ΖÿÿΈxμι\ΧÿÿMΘÿ%Π‹T$B‹Jΐ3Θθ7ΖÿÿΈξι8Χÿÿ‹Mπι*ώÿ‹T$B‹Jτ3ΘθΖÿÿΈ4ξιΧÿÿ‹MπιJώÿ‹T$B‹Jτ3ΘθρΕÿÿΈ`ξιςΦÿÿ‹Mπι;Dύÿ‹T$B‹Jψ3ΘθΞΕÿÿΈξιΟΦÿÿ‹MπƒΑιCύÿ‹T$B‹Jψ3Θθ¨ΕÿÿΈΈξι©Φÿÿ‹Mπι®ςύÿ‹Mπιοώÿ‹T$B‹Jψ3Θθ}ΕÿÿΈδξι~Φÿÿ‹Mμι1ώÿ‹MμƒΑιΈBύÿ‹MμƒΑι­Bύÿ‹MμƒΑιΆBύÿ‹MμƒΑιÿύÿ‹MμƒΑ$ÿ%(ΠMπιƒBύÿ‹Mπι(ώÿ‹T$B‹Jθ3ΘθΕÿÿΈοιΦÿÿMπιaaύÿjDÿuμθΕÿÿYYΓ‹T$B‹Jδ3ΘθβΔÿÿΈ€οιγΥÿÿ‹T$B‹JΨ3ΘθΗΔÿÿΈ΄οιΘΥÿÿ‹T$B‹JΨ3Θθ¬ΔÿÿΈπι­ΥÿÿMθι§	ώÿ‹T$B‹Jδ3Θθ‰ΔÿÿΈdπιΥÿÿMδι:ώÿMδιάώÿMδιΤ	ώÿMδιΜώÿMδιώÿMδιΌώÿMδι
ώÿ‹T$B‹JΘ3Θθ6ΔÿÿΈπι7ΥÿÿMθιK	ώÿMθιCώÿMθιΗώÿ‹T$B‹JΤ3ΘθΔÿÿΈμπιΥÿÿ‹MπιMBύÿ‹T$B‹Jμ3ΘθΰΓÿÿΈ(ριαΤÿÿ‹MπƒΑι#Aύÿ‹T$B‹Jμ3ΘθΊΓÿÿΈTρι»Τÿÿ‹MπιΟ
ώÿ‹MπιSώÿ‹T$B‹Jψ3ΘθΓÿÿΈ€ριΤÿÿ‹Mπικ
ώÿ‹Mπι8ώÿ‹T$B‹Jψ3ΘθdΓÿÿΈ΄ριeΤÿÿ‹Mπιώÿ‹T$B‹Jψ3ΘθAΓÿÿΈθριBΤÿÿ‹Mπις
ώÿ‹T$B‹Jψ3ΘθΓÿÿΈςιΤÿÿ‹MπιΏ
ώÿ‹Mπι+
ώÿ‹T$B‹Jμ3ΘθσΒÿÿΈ@ςιτΣÿÿMθι›ώÿMθιψώÿ‹Mπι-AύÿMθι.ώÿ‹T$B‹JΤ3ΘθΈΒÿÿΈtςιΉΣÿÿMθιψώÿMθιΕ	ώÿ‹MπƒΑιλ?ύÿMθι>
ώÿ‹T$B‹JΤ3ΘθzΒÿÿΈΈςι{Σÿÿ‹Mπι	ώÿ‹MμƒΑιµ?ύÿ‹Mπι
ώÿ‹T$B‹Jπ3ΘθDΒÿÿΈόςιEΣÿÿ‹MπιQώÿ‹Mμι†@ύÿ‹Mπι‡ώÿ‹T$B‹Jπ3ΘθΒÿÿΈ8σιΣÿÿ‹Mπιdώÿ‹T$B‹Jψ3ΘθξΑÿÿΈtσιοÒÿÿ‹MπιAώÿ‹Mπισώÿ‹Mμι(@ύÿ‹T$B‹Jθ3Θθ»ΑÿÿΈ σιΌÒÿÿ‹Mπι\	ώÿ‹MπιΘώÿ‹MμƒΑιξ>ύÿ‹T$B‹Jθ3Θθ…ΑÿÿΈάσι†Òÿÿ‹T$B‹Jπ3ΘθjΑÿÿΈHΘιkÒÿÿ‹Eπƒΰ„   ƒeπύ‹Mμι6ώÿΓ‹Eπƒΰ„   ƒeπώ‹MμιώÿΓ‹T$B‹Jθ3ΘθΑÿÿΈτιÒÿÿMιωώÿ‹T$B‹Jπ3ΘθϊΐÿÿΈLτιϋΡÿÿ‹MπιΏ0ύÿ‹T$B‹Jμ3ΘθΧΐÿÿΈxτιΨΡÿÿ‹Mπι0ύÿ‹T$B‹Jψ3Θθ΄ΐÿÿΈ¤τιµΡÿÿMιiTύÿ‹EΤƒΰ„   ƒeΤύMΨιQTύÿΓ‹EΤƒΰ„   ƒeΤώ‹MΘι8TύÿΓ‹T$B‹JΔ3Θθ_ΐÿÿ‹Jό3ΘθUΐÿÿΈΠτιVΡÿÿ‹MΔι
TύÿMΤιTύÿ‹MΘι
0ύÿ‹MΘιΛώÿ‹T$B‹Jΐ3Θθΐÿÿ‹Jό3ΘθΐÿÿΈυιΡÿÿ‹Mπιώÿ‹T$B‹Jτ3ΘθνΏÿÿΈXυιξΠÿÿ‹Mπι{ώÿ‹T$B‹Jψ3ΘθΚΏÿÿΈ„υιΛΠÿÿMΨιSύÿ‹MΠιQώÿ‹T$B‹JΜ3ΘθΏÿÿ‹Jό3Θθ•ΏÿÿΈ°υι–Πÿÿ‹Mπι$ώÿ‹Mπιώÿ‹T$B‹Jτ3ΘθjΏÿÿΈμυιkΠÿÿ‹Mπιωώÿ‹Mπιπώÿ‹T$B‹Jψ3Θθ?ΏÿÿΈ φι@Πÿÿ‹Eπƒΰ„   ƒeπώ‹MιδRύÿΓ‹T$B‹Jμ3ΘθΏÿÿΈTφιΠÿÿ‹Mπιώÿ‹T$B‹Jτ3ΘθθΎÿÿΈ€φιιΟÿÿ‹Mπιvώÿ‹T$B‹Jπ3ΘθΕΎÿÿΈ¬φιΖΟÿÿ‹Mπι.ύÿ‹T$B‹Jτ3ΘθΆΎÿÿΈΨφι£Οÿÿ‹MπιAώÿ‹T$B‹Jψ3ΘθΎÿÿΈχι€ΟÿÿMπιd·ώÿ‹T$B‹Jμ3Θθ\ΎÿÿΈ0χι]ΟÿÿjÿuπθYΎÿÿYYΓ‹T$B‹Jΰ3Θθ4ΎÿÿΈ\χι5Οÿÿ‹Mπι™ώÿ‹MπƒΑιÿώÿ‹MπƒΑ4ιώÿ‹Mμιµώÿ‹T$B‹Jπ3Θθσ½ÿÿΈχιτΞÿÿMπιI·ώÿ‹T$B‹Jμ3ΘθΠ½ÿÿΈΜχιΡΞÿÿMπι&·ώÿjÿuμθΕ½ÿÿYYΓ‹T$B‹Jθ3Θθ ½ÿÿΈψχι΅ΞÿÿMπιφ¶ώÿMμιV·ώÿ‹T$B‹Jθ3Θθu½ÿÿΈ,ψιvΞÿÿ‹Eπƒΰ„   ƒeπώ‹MμιώÿΓ‹T$B‹Jθ3ΘθA½ÿÿΈ`ψιBΞÿÿMπιS³ύÿ‹T$B‹Jμ3Θθ½ÿÿΈψιΞÿÿMμιά¶ώÿ‹T$B‹Jθ3ΘθϋΌÿÿΈΈψιόΝÿÿ‹Mπι °ώÿ‹T$B‹Jψ3ΘθΨΌÿÿΈδψιΩΝÿÿ‹Mπι}°ώÿ‹T$B‹Jτ3ΘθµΌÿÿΈωι¶Νÿÿ‹MμƒΑιp:ύÿ‹Eπƒΰ„   ƒeπώ‹MμιώÿΓ‹T$B‹Jθ3ΘθvΌÿÿΈ<ωιwΝÿÿ‹MπƒΑι1:ύÿ‹T$B‹Jψ3ΘθPΌÿÿΈpωιQΝÿÿ‹MπƒΑι:ύÿ‹T$B‹Jτ3Θθ*ΌÿÿΈωι+ΝÿÿMπιώÿ‹Mπι@ύÿ‹Mπι³@ύÿ‹T$B‹Jμ3Θθχ»ÿÿΈΘωιψΜÿÿ‹MπιT@ύÿ‹Mπι@ύÿ‹T$B‹Jτ3ΘθΜ»ÿÿΈϊιΝΜÿÿj(ÿuθθΙ»ÿÿYYΓ‹Mθι@ύÿMΰι\―ώÿ‹T$B‹Jά3Θθ”»ÿÿΈ8ϊι•Μÿÿ‹MπƒΑιmώÿ‹MπƒΑιύώÿ‹T$B‹Jμ3Θθc»ÿÿΈtϊιdΜÿÿ‹MπƒΑι<ώÿ‹MπƒΑιΜώÿ‹MμƒΑι9ύÿ‹T$B‹Jπ3Θθ'»ÿÿΈ¨ϊι(Μÿÿ‹Mπιώÿ‹T$B‹Jμ3Θθ»ÿÿΈδϊιΜÿÿ‹MπƒΑιΏ8ύÿ‹T$B‹Jμ3ΘθήΊÿÿΈϋιίΛÿÿ‹MμιΝώÿ‹Eπƒΰ„   ƒeπώ‹MμιµώÿΓ‹T$B‹Jθ3ΘθΆΊÿÿΈ<ϋι£Λÿÿ‹Mπιώÿ‹T$B‹Jψ3ΘθΊÿÿΈpϋι€ΛÿÿMάι$®ώÿMάι®ώÿ‹Mδι®ώÿ‹MμιMώÿ‹MμƒΑιώώÿ‹MμƒΑι@ώÿ‹MΰƒΑι8ύÿ‹MδƒΑι²ώÿ‹MμƒΑιΜώÿ‹T$B‹JΨ3ΘθΊÿÿΈ ϋιΛÿÿ‹Eπƒΰ„   ƒeπώ‹MιώÿΓ‹T$B‹Jμ3ΘθΩΉÿÿΈόιΪΚÿÿ‹MιBώÿ‹Eπƒΰ„   ƒeπώ‹Mι°ώÿΓ‹T$B‹Jμ3ΘθΉÿÿΈ<όιΚÿÿ‹Eπƒΰ„   ƒeπώ‹MιsώÿΓ‹T$B‹Jμ3ΘθiΉÿÿΈpόιjΚÿÿ‹MπƒΑιέώÿ‹MπƒΑι7ύÿ‹T$B‹Jψ3Θθ8ΉÿÿΈόι9Κÿÿ‹Eπƒΰ„   ƒeπώMθιΚώÿΓ‹Eπƒΰ„   ƒeπύMΌιυώÿΓ‹Eπƒΰ„   ƒeπϋMΨιάώÿΓMΘιΣώÿMΨι¬ώÿMΌι‚¬ώÿMάιΔώÿMάι6ώÿMι<ώÿM”ιYώÿMΨιs6ύÿ‹Eπƒΰ„   ƒeπχMΤιώÿΓMΌιR6ύÿ‹Eπƒΰ„   ƒeποMΈισώÿΓM¨ικώÿMΌι)6ύÿMΨι!6ύÿMΈιÒώÿMΈιΚώÿMΨι1ώÿ‹MδƒΑι&ώÿ‹MδƒΑι¬ώÿMΨιÒ«ώÿMΌιγ5ύÿ‹Eπƒΰ „   ƒeπί‹MδιQώÿΓM¬ιΒ5ύÿMιsώÿ‹MθƒΑι―5ύÿMΘι«ώÿ‹T$B‹J3ΘθΖ·ÿÿΈΠόιΗΘÿÿ‹MπƒΑι©ώÿ‹MπƒΑι/ώÿ‹MμƒΑιk5ύÿ‹MμιJ«ώÿ‹T$B‹Jπ3Θθ‚·ÿÿΈ ώιƒΘÿÿ‹Mπιeώÿ‹MπƒΑιfώÿ‹MμιΨώÿ‹T$B‹Jπ3ΘθL·ÿÿΈDώιMΘÿÿMι2ώÿ‹MπƒΑιζªώÿ‹MμιΨώÿ‹MπƒΑιώÿMάιώÿMάιώÿ‹Mμιμώÿ‹Mθι­ώÿ‹MμƒΑ(ιrώÿ‹MμƒΑXιήώÿMάι•ªώÿ‹MπƒΑPι&ώÿ‹MθƒΑι4ύÿ‹MπΑΈ   ιCώÿMιiªώÿ‹T$B‹JΨ3Θθ΅¶ÿÿΈ€ώιΆΗÿÿ‹MπƒΑιCªώÿ‹MπƒΑιώÿ‹MπƒΑPι«%ώÿ‹MπΑΈ   ιρώÿ‹MμƒΑι-4ύÿ‹Mμιώÿ‹T$B‹Jπ3ΘθD¶ÿÿΈ ÿιEΗÿÿMθι ώÿ‹T$B‹Jδ3Θθ!¶ÿÿΈtÿι"ΗÿÿMΤιώÿMδιΎ©ώÿMΨιΟ3ύÿ‹T$B‹JΠ3ΘθξµÿÿΈτÿιοΖÿÿMιZ­ώÿMθιR­ώÿMθιx%ώÿjtÿuπθΣµÿÿYYΓMθι5­ώÿ‹T$B‹Jδ3Θθ¦µÿÿΈ0 ι§Ζÿÿ‹Eπƒΰ„   ƒeπώMθι;©ώÿΓ‹T$B‹Jδ3ΘθrµÿÿΈ| ιsΖÿÿ‹Eπƒΰ„   ƒeπώ‹MιΩώÿΓ‹T$B‹Jμ3Θθ>µÿÿΈ¨ ι?ΖÿÿMΰιώÿ‹T$B‹Jά3ΘθµÿÿΈΤ ιΖÿÿMμιΐ¨ώÿ‹T$B‹Jθ3Θθψ΄ÿÿΈTιωΕÿÿMΔι‘9ύÿMΔιM9ύÿMΔι9ύÿ‹T$B‹Jΐ3ΘθΕ΄ÿÿ‹Jό3Θθ»΄ÿÿΈ€ιΌΕÿÿMΤι`¨ώÿ‹Eμƒΰ„   ƒeμώMθιώÿΓ‹MΰƒΑι<¨ώÿMΘιe$ώÿ‹Mθι 9ύÿMΜι$¨ώÿM ιΤ8ύÿM ιΜ8ύÿ‹MΰιΔ8ύÿM ιψ8ύÿMάι3ώÿ‹T$B‹J3Θθ4΄ÿÿΈΐι5ΕÿÿMπι­ώÿMθιΡ§ώÿMθιΙ§ώÿMθιΑ§ώÿ‹T$B‹Jδ3Θθω³ÿÿΈpιϊΔÿÿ‹MπιΟώÿ‹MπƒΑ(ι]	ώÿ‹MπƒΑXιΙώÿ‹Mμι€§ώÿ‹Mμιrώÿ‹T$B‹Jπ3Θθ°³ÿÿΈ΄ι±Δÿÿ‹Mπι«ώÿ‹T$B‹Jψ3Θθ³ÿÿΈ ιΔÿÿ‹MπƒΑι/§ώÿ‹T$B‹Jψ3Θθg³ÿÿΈ,ιhΔÿÿMιC ώÿ‹Eμƒΰ„   ƒeμώMΠιΖώÿΓMΤι1ύÿMΰι ώÿMΰι ώÿ‹Mθι
 ώÿMΤιδ0ύÿ‹T$B‹JΜ3Θθ³ÿÿΈXιΔÿÿ‹Mμι¨¦ώÿ‹Mπιαώÿ‹T$B‹Jθ3ΘθΨ²ÿÿΈ΄ιΩΓÿÿ‹MπιΎώÿ‹MπƒΑιoώÿ‹MπƒΑι±ώÿ‹MπƒΑιSώÿ‹MμƒΑι#ώÿ‹MμƒΑι_0ύÿ‹Mμιώÿ‹Mμι6¦ώÿ‹T$B‹Jπ3Θθn²ÿÿΈθιoΓÿÿ‹MπιTώÿ‹Mπι¦ώÿ‹T$B‹Jψ3ΘθC²ÿÿΈPιDΓÿÿ‹Mμιθ¥ώÿ‹Mπι!ώÿ‹T$B‹Jτ3Θθ²ÿÿΈ„ιΓÿÿ‹Mπι.Άώÿ‹T$B‹Jψ3Θθυ±ÿÿΈΈιφΒÿÿ‹Mπι %ώÿ‹MπƒΑι#ώÿ‹Mπιψ΅ώÿ‹T$B‹Jτ3ΘθΏ±ÿÿΈδιΐΒÿÿMΰι}/ύÿ‹T$B‹Jά3Θθ±ÿÿΈ ιΒÿÿ‹MΠιΪ2ώÿMΰιΪ.ύÿ‹T$B‹JΜ3Θθq±ÿÿ‹Jό3Θθg±ÿÿΈLιhΒÿÿ‹EΤƒΰ„   ƒeΤώMΨι΅/ύÿΓ‹T$B‹JΜ3Θθ3±ÿÿ‹Jό3Θθ)±ÿÿΈ€ι*ΒÿÿMι·†ÿÿMΘι7΅ώÿMΘι$$ώÿ‹Eπƒΰ„   ƒeπύ‹Mμι¦¤ώÿΓjXÿuδθυ°ÿÿYYΓMΨιΡώÿMΨι“"ώÿM΄ιi†ÿÿMΈιƒ"ώÿM°ι^,ώÿMΰιΞ#ώÿMΠιΡ ώÿMΠιΎ#ώÿMΠιΑ ώÿMΰιΉ ώÿM΄ι)†ÿÿMΈιC"ώÿM€ι΅!ώÿ‹Mδι3"ώÿMΐι+"ώÿ‹Mδι‰!ώÿ‹Mιv#ώÿ‹Mμι¤ώÿ‹MδιAώÿ‹MƒΑι "ώÿ‹Eπƒΰ„   ƒeπώ‹MιA$ώÿΓMΨιώÿ‹MδιΜ£ώÿMΘι5 ώÿ‹T$B‹|ÿÿÿ3Θθω―ÿÿΈ°ιϊΐÿÿ‹MθιΥόύÿ‹T$B‹Jδ3ΘθΦ―ÿÿΈΘιΧΐÿÿMι†!ώÿ‹T$B‹Jΰ3Θθ³―ÿÿΈ(ι΄ΐÿÿ‹MπƒΑι>…ÿÿ‹MπƒΑιU!ώÿ‹T$B‹Jτ3Θθ‚―ÿÿΈιƒΐÿÿ‹MθιΏ.ώÿ‹MμƒΑιΨ-ώÿ‹MμƒΑ$ι²,ύÿ‹MμƒΑ(ι§,ύÿ‹MμƒΑ,ι,ύÿ‹MμƒΑ0ι‘,ύÿ‹Mθι'ώÿ‹MμƒΑ4ιΥ-ώÿ‹Mθιv,ύÿ‹MμƒΑDι³„ÿÿ‹MθιΚώÿ‹MμƒΑHιÿ-ώÿ‹T$B‹Jδ3Θθο®ÿÿΈΐιπΏÿÿ‹Eπƒΰ„   ƒeπώMμι%,ύÿΓ‹T$B‹JΨ3Θθ»®ÿÿΈHιΌΏÿÿ‹Mπιψ-ώÿ‹T$B‹Jψ3Θθ®ÿÿΈtι™Ώÿÿ‹Mπι|ώÿ‹T$B‹Jτ3Θθu®ÿÿΈ ιvΏÿÿ‹Mπι"ώÿ‹T$B‹Jτ3ΘθR®ÿÿΈΜιSΏÿÿ‹MπƒΑιLώÿ‹MπƒΑι,ύÿ‹T$B‹Jπ3Θθ!®ÿÿΈψι"ΏÿÿMΰι_/ώÿMθιW/ώÿ‹MΨιW+ύÿ‹Eδƒΰ„   ƒeδώ‹Mάι7/ώÿΓMθι6+ύÿMΰι.+ύÿ‹T$B‹JΤ3ΘθΕ­ÿÿ‹Jό3Θθ»­ÿÿΈ,	ιΌΎÿÿ‹MΠι+ύÿMΤιω*ύÿMΨι`Aύÿ‹T$B‹JΜ3Θθ­ÿÿ‹Jό3Θθ~­ÿÿΈ€	ιΎÿÿMΤιΔ*ύÿMΨι+Aύÿ‹T$B‹JΠ3ΘθS­ÿÿ‹Jό3ΘθI­ÿÿΈΌ	ιJΎÿÿ‹Mπι*ύÿ‹T$B‹Jψ3Θθ&­ÿÿΈπ	ι'ΎÿÿMιl*ύÿ‹Mπιd*ύÿ‹T$B‹Jμ3Θθϋ¬ÿÿΈ
ιό½ÿÿMθι9.ώÿMθι9*ύÿ‹T$B‹Jδ3ΘθΠ¬ÿÿ‹Jό3ΘθΖ¬ÿÿΈP
ιΗ½ÿÿMΠι*ύÿ‹MΘι*ύÿ‹EΤƒΰ„   ƒeΤώ‹MΜιδ-ώÿΓMΨιR@ύÿ‹T$B‹JΔ3Θθz¬ÿÿ‹Jό3Θθp¬ÿÿΈ„
ιq½ÿÿMπιώÿÿ‹Mθιφÿÿ‹Eμƒΰ„   ƒeμώ‹MιY ώÿΓ‹T$B‹Jδ3Θθ,¬ÿÿΈΘ
ι-½ÿÿ‹Mπι
5ώÿ‹T$B‹Jμ3Θθ	¬ÿÿΈι
½ÿÿMδιεψύÿ‹T$B‹Jΰ3Θθζ«ÿÿΈ0ιηΌÿÿMιC0ύÿM¨ιΕ/ύÿ‹Mπι30ύÿ`ÿÿÿι²/ύÿ‹Mπι 0ύÿMιT0ύÿ‹T$B‹\ÿÿÿ3Θθ•«ÿÿΈι–Όÿÿj ÿuπθ’«ÿÿYYΓ‹T$B‹Jμ3Θθm«ÿÿΈ ιnΌÿÿMάι+)ύÿj ÿuθθb«ÿÿYYΓ‹T$B‹JΨ3Θθ=«ÿÿΈ,ι>Όÿÿ‹Mπι³ύÿ‹T$B‹Jμ3Θθ«ÿÿΈ`ιΌÿÿMιX,ώÿMιP,ώÿMιP(ύÿMιH(ύÿMΤι―>ύÿ‹T$B‹JΜ3ΘθΧªÿÿ‹Jό3ΘθΝªÿÿΈιΞ»ÿÿMι,ώÿMι(ύÿMΨιr>ύÿ‹T$B‹JΤ3Θθªÿÿ‹Jό3ΘθªÿÿΈΨι‘»ÿÿMιΞ+ώÿMιΖ+ώÿMιΖ'ύÿMιΎ'ύÿMΤι%>ύÿ‹T$B‹JΠ3ΘθMªÿÿ‹Jό3ΘθCªÿÿΈιD»ÿÿMι+ώÿMι'ύÿMΨιθ=ύÿ‹T$B‹JΤ3Θθªÿÿ‹Jό3ΘθªÿÿΈ`ι»ÿÿ‹Eπƒΰ„   ƒeπώ‹Mι„ÿÿΓ‹T$B‹Jμ3ΘθÒ©ÿÿΈιΣΊÿÿ‹EΔƒΰ„   ƒeΔώ‹MΐιPÿÿΓMΨιn=ύÿ‹T$B‹JΌ3Θθ–©ÿÿ‹Jό3Θθ©ÿÿΈΘιΊÿÿMιÒ&ύÿMιΚ&ύÿ‹MΤιΒ&ύÿ‹MΐιΊ&ύÿ‹EΘƒΰ„   ƒeΘώ‹MΔικ~ÿÿΓMΨι=ύÿMΨι =ύÿ‹T$B‹JΌ3Θθ(©ÿÿ‹Jό3Θθ©ÿÿΈόιΊÿÿMΘÿ%Πj ÿuθθ©ÿÿYYΓ‹MθιE(ώÿMπι[ώÿ‹Mθι5(ώÿ‹Mθι-(ώÿ‹T$B‹JΔ3ΘθΝ¨ÿÿΈXιΞΉÿÿ‹MπιCύÿ‹MπƒΑι&ύÿ‹MπƒΑιύ%ύÿ‹MπƒΑ0ιώÿ‹MπƒΑ4ÿ%(Π‹T$B‹Jμ3Θθ}¨ÿÿΈ¬ι~ΉÿÿMι»)ώÿMι»%ύÿMΨι"<ύÿ‹T$B‹JΈ3ΘθJ¨ÿÿ‹Jό3Θθ@¨ÿÿΈψιAΉÿÿMι~)ώÿ‹EΜƒΰ„   ƒeΜώMΨιr&ύÿΓ‹EΜƒΰ„   ƒeΜύMΐιM)ώÿΓ‹EΜƒΰ„   ƒeΜϋMΠι4)ώÿΓ‹EΜƒΰ„   ƒeΜχMΔι#%ύÿΓ‹EΜƒΰ„   ƒeΜοMΘι
%ύÿΓMΠι%ύÿMΐιω$ύÿMΨι`;ύÿMιι$ύÿMΨιP;ύÿMΨιH;ύÿMΨι@;ύÿ‹T$B‹JΌ3Θθh§ÿÿ‹Jό3Θθ^§ÿÿΈ8ι_ΈÿÿMι(ώÿMι”(ώÿMΜι(ώÿMΜι$ύÿMι„$ύÿMι|$ύÿMΨιγ:ύÿ‹T$B‹JΈ3Θθ§ÿÿ‹Jό3Θθ§ÿÿΈΘιΈÿÿMι?(ώÿMΠιC%ύÿMΜι/(ώÿMθι'(ώÿMθι'$ύÿMΜι$ύÿMι$ύÿ‹T$B‹JΘ3Θθ®¦ÿÿ‹Jό3Θθ¤¦ÿÿΈ$ι¥·ÿÿMιβ'ώÿMιΪ'ώÿMιΪ#ύÿMιÒ#ύÿMΨι9:ύÿ‹T$B‹JΈ3Θθa¦ÿÿ‹Jό3ΘθW¦ÿÿΈ€ιX·ÿÿ‹MπιG?ώÿ‹T$B‹Jμ3Θθ4¦ÿÿΈΜι5·ÿÿh„   ÿuΤθ.¦ÿÿYYΓMΨιΩ9ύÿ‹T$B‹JΠ3Θθ¦ÿÿ‹Jό3Θθχ¥ÿÿΈψιψ¶ÿÿMι=#ύÿh„   ÿuπθι¥ÿÿYYΓ‹T$B‹Jμ3ΘθΔ¥ÿÿΈ,ιΕ¶ÿÿMι
#ύÿMιϊ&ώÿM¤ÿ%ΠjPÿuΤθ¨¥ÿÿYYΓMιδ"ύÿMΨιK9ύÿ‹T$B‹J 3Θθs¥ÿÿ‹Jό3Θθi¥ÿÿΈ`ιj¶ÿÿMΔÿ%Π‹T$B‹Jΐ3ΘθE¥ÿÿΈ΄ιF¶ÿÿMΘÿ%Π‹T$B‹JΔ3Θθ!¥ÿÿΈΰι"¶ÿÿ‹MπƒΑι#ώÿ‹MπƒΑ$ιY"ύÿ‹MπƒΑ(ιN"ύÿ‹MπƒΑ,ιC"ύÿ‹MπƒΑ0ι8"ύÿ‹MπƒΑ4ι„#ώÿ‹MπƒΑDιjzÿÿ‹MπƒΑHιΎ#ώÿ‹Mμιv’ώÿ‹Mμι¥’ώÿ‹Mμιφ#ώÿ‹T$B‹Jμ3Θθ–¤ÿÿΈι—µÿÿMιΤ%ώÿ‹MθιΤ!ύÿ‹Eπƒΰ„   ƒeπώ‹MμιzÿÿΓMι³!ύÿ‹T$B‹Jΰ3ΘθJ¤ÿÿΈιKµÿÿMι!ύÿΰώÿÿÿ%Π0ÿÿÿιy!ύÿM ιq!ύÿ‹όώÿÿιf!ύÿ‹Eƒΰ„   ƒeώ‹όώÿÿι“yÿÿΓ(ÿÿÿι?!ύÿM΄ι7!ύÿ,ÿÿÿι,!ύÿtÿÿÿι!!ύÿ‹Mι!ύÿ‹Mμι	%ώÿMΈιΖ|ύÿpÿÿÿιFyÿÿMΈιiύÿTÿÿÿιλ ύÿXÿÿÿιΰ ύÿdÿÿÿιΥ ύÿTÿÿÿι©Yώÿ‹Mμι΅Yώÿ ÿÿÿιYZώÿMΈι"ύÿ ÿÿÿιƒYώÿMΈιY|ύÿpÿÿÿιΩxÿÿMΈιό™ύÿM΄ι ύÿxÿÿÿι#6ύÿM΄ιn ύÿM΄ι®xÿÿDÿÿÿι£xÿÿ‹Mι›xÿÿ<ÿÿÿιxÿÿLÿÿÿι= ύÿLÿÿÿιzxÿÿ‹Mι* ύÿXÿÿÿι$ώÿMΈι™ύÿMιδ¬ύÿ‹Mι ύÿ‹MƒΑιτ#ώÿXÿÿÿιρύÿMΈι¦{ύÿMμι)xÿÿMΈιL™ύÿ‹MμƒΑιΞύÿ‹MμƒΑιΓύÿ‹Mι™Yώÿ<ÿÿÿι°ύÿ‹Mι¨ύÿ‹MƒΑιύÿ‹MƒΑι’ύÿ`ÿÿÿι΄YώÿMΈιςύÿMμιlδώÿ‹Dÿÿÿιlύÿ‹DÿÿÿƒΑι^ύÿ‹DÿÿÿƒΑιPύÿ‹MƒΑιrYώÿMΈιϊzύÿMι}wÿÿMΈι ύÿM„ι%ύÿMιewÿÿM„ιYώÿM„ιύÿMιMwÿÿ‹MιEwÿÿMμι=wÿÿ‹Mινύÿ@ÿÿÿιΪ"ώÿMΈιMύÿMμιKβώÿ‹<ÿÿÿιΗύÿ‹MƒΑι΄"ώÿ@ÿÿÿι±ύÿMΈιfzύÿMιιvÿÿMΈιύÿPÿÿÿιύÿTÿÿÿιƒύÿXÿÿÿιxύÿ\ÿÿÿιmύÿPÿÿÿι¶yύÿ‹Mι®yύÿ ÿÿÿιYώÿMΈιΊ—ύÿ ÿÿÿιyύÿMΈιρyύÿMμιtvÿÿMΈι——ύÿ‹Mιύÿ‹Eƒΰ„   ƒeύMΰιό!ώÿΓ‹Eƒΰ„   ƒeϋMθιγ!ώÿΓMθιβύÿMΰιΪύÿ‹MιÒύÿM΄ιΒ!ώÿMΈι5—ύÿMδι‰δώÿ‹Mι²ύÿ‹MƒΑι!ώÿM΄ιύÿMΈιTyύÿMμιΧuÿÿMΈιϊ–ύÿ‹T$B‹άώÿÿ3Θθ ÿÿ‹Jό3Θθ ÿÿΈΨι±ÿÿMΠÿ%ΠMπιNύÿMπιuÿÿ‹Mι>ύÿ‹Eμƒΰ„   ƒeμώ‹MιnuÿÿΓ‹T$B‹JΜ3ΘθΌÿÿΈPι½°ÿÿ‹Mπιύÿ‹MπƒΑιχύÿ‹MπƒΑιμύÿ‹T$B‹Jτ3ΘθƒÿÿΈι„°ÿÿ‹MπιΙύÿ‹MπƒΑιΎύÿ‹MπƒΑι³ύÿ‹T$B‹Jμ3ΘθJÿÿΈΨιK°ÿÿ‹MπιoUώÿ‹T$B‹Jψ3Θθ'ÿÿΈι(°ÿÿ‹MπƒΑιjύÿ‹MπƒΑι_ύÿ‹T$B‹Jτ3ΘθφÿÿΈ@ιχ―ÿÿ‹Mπι<ύÿ‹MπƒΑι1ύÿ‹MπƒΑι&ύÿ‹T$B‹Jτ3Θθ½ÿÿΈtιΎ―ÿÿ‹Mπιύÿ‹MπƒΑι@tÿÿ‹T$B‹Jτ3ΘθÿÿΈ°ι―ÿÿ‹MπιΥύÿ‹MπƒΑιΚύÿ‹MπƒΑιΏύÿ‹MπƒΑι΄ύÿ‹T$B‹Jμ3ΘθKÿÿΈδιL―ÿÿ‹Mπιεvύÿ‹T$B‹Jψ3Θθ(ÿÿΈ(ι)―ÿÿMΠÿ%Π‹T$B‹JΜ3ΘθÿÿΈTι―ÿÿ‹Eπƒΰ„   ƒeπώ‹Mι:ύÿΓ‹T$B‹Jμ3ΘθΠÿÿΈ€ιΡ®ÿÿMΠÿ%Π‹Eπƒΰ„   ƒeπώ‹MιύύÿΓ‹T$B‹JΜ3Θθ“ÿÿΈ¬ι”®ÿÿ‹Mμι	ύÿ‹MμƒΑιΞύÿ‹MμƒΑιPXώÿ‹MθιQύÿ‹MμƒΑ$ιήPύÿ‹Mθιώÿ‹MμƒΑDιΈώÿ‹MμƒΑdÿ%(Π‹T$B‹Jδ3Θθ(ÿÿΈΰι)®ÿÿ‹Mπιι‹ώÿ‹T$B‹Jτ3ΘθÿÿΈHι®ÿÿ‹MΨι{ύÿMθι;ώÿ‹MΨƒΑι8ύÿMθι0ύÿ‹MΨƒΑι²Wώÿ‹MμιξPύÿ‹MΨƒΑ$ι@Pύÿ‹Mμιώÿ‹MΨƒΑDιώÿ‹MΨƒΑdÿ%(ΠMάιλύÿMΰιγύÿMάιΐXώÿMάιΣύÿMΰιΛύÿ‹T$B‹JΤ3Θθbÿÿ‹Jό3ΘθXÿÿΈxιY­ÿÿ‹Mπιύÿ‹MπƒΑι“ύÿ‹T$B‹Jτ3Θθ*ÿÿΈ ι+­ÿÿ‹Mμι ύÿ‹MμƒΑιeύÿ‹MμƒΑιηVώÿ‹MμƒΑ$ι}Oύÿ‹MμƒΑDι_ώÿ‹MμƒΑdÿ%(ΠMπιxqÿÿ‹Mπιώÿ‹MπιρOύÿ‹T$B‹Jθ3Θθ·›ÿÿΈXιΈ¬ÿÿ‹Mιύύÿ‹Eμƒΰ„   ƒeμώ‹Mι-qÿÿΓ‹Mθιάύÿ‹MδιΤύÿMπιqÿÿ‹T$B‹Jΰ3Θθc›ÿÿΈΘιd¬ÿÿMάι©ύÿMάι΅ύÿ‹MΤι™ύÿ‹MΨι‰ώÿ‹Mθι‰ύÿ‹MΤιyώÿMΨιyύÿMδιqύÿMθιiύÿMδιFWώÿMδιYύÿMθιQύÿMδιAώÿMδιAύÿ‹T$B‹JΜ3ΘθΨÿÿ‹Jό3ΘθΞÿÿΈιΟ«ÿÿMπιύÿMμιύÿMμιLpÿÿ‹T$B‹Jδ3Θθ›ÿÿΈ°ι«ÿÿMΤÿ%Π‹Eπƒΰ„   ƒeπώ‹Mιd]ώÿΓ‹T$B‹JΠ3Θθ^ÿÿΈμι_«ÿÿ‹Mπι|]ώÿ‹T$B‹Jψ3Θθ;ÿÿΈ ι<«ÿÿ‹MπƒΑιΫ†ώÿ‹MπƒΑιλύÿ‹T$B‹Jτ3Θθ
ÿÿΈLι«ÿÿ‹EΔƒΰ„   ƒeΔώ‹M΄ιά\ώÿΓ‹MΘι7ύÿMΰι'ώÿMΰι'ύÿ‹MΘιύÿMθιώÿMθιύÿMΠιύÿMθιχώÿMθιχύÿ‹MΘιούÿMθιίώÿMθιίύÿ‹T$B‹J¨3Θθv™ÿÿ‹Jό3Θθl™ÿÿΈ€ιmªÿÿMΌιN\ώÿ‹Mάιªύÿ‹Eΰƒΰ„   ƒeΰώMθιώÿΓMθι‰ύÿMΌιY\ώÿMΌιQ\ώÿ‹T$B‹JΈ3Θθ™ÿÿ‹Jό3Θθ™ÿÿΈιªÿÿMΤιLύÿMΨιHύÿMΜι4ώÿ‹MΘι,ώÿMΠιtnÿÿMΜι$ύÿ‹T$B‹JΔ3Θθ»ÿÿ‹Jό3Θθ±ÿÿΈ€ι²©ÿÿj(ÿuπθ®ÿÿYYΓ‹Mπι	ύÿ‹T$B‹Jμ3ΘθÿÿΈΤι‚©ÿÿMπιΠ4ύÿj$ÿuμθvÿÿYYΓ‹T$B‹Jθ3ΘθQÿÿΈιR©ÿÿ‹\ÿÿÿι”ύÿ‹…pÿÿÿƒΰ„   ƒ¥pÿÿÿώ‹\ÿÿÿι»mÿÿΓMΐιbώÿMΘιZώÿMΘιZύÿMΐιRύÿM”ιJύÿM”ιmÿÿMι‚mÿÿ‹MΜιzmÿÿMιrmÿÿMιjmÿÿ‹MΜιbmÿÿMιZmÿÿMΜι
ύÿMΔιύÿ‹M€ιϊύÿ‹M€ƒΑιούÿMάιΜSώÿMιRύÿMάιΧύÿMΰιΟύÿMι„pύÿMιmÿÿMι*ύÿ‹M€ι―ύÿ‹M€ƒΑι¤ύÿMάι8jώÿMιύÿMάιύÿMδι„ύÿMι9pύÿMιΌlÿÿMιίύÿ‹M€ιdύÿ‹M€ƒΑιYύÿMάινiώÿMιΌύÿMάιAύÿMδι9ύÿMιξoύÿMιqlÿÿMι”ύÿMιύÿlÿÿÿιύÿ‹dÿÿÿιϋώÿMιϋύÿtÿÿÿι8lÿÿMΠιÒiώÿMιSύÿMι•oύÿM„ιlÿÿMι;ύÿ‹`ÿÿÿι½ύÿ‹`ÿÿÿƒΑι―ύÿMάιRώÿMιύÿMάι—ύÿMΰιύÿMιDoύÿM€ιΗkÿÿMικύÿMΨιή)ύÿ‹T$B‹Xÿÿÿ3Θθ–ÿÿ‹Jό3Θθω•ÿÿΈ@ιϊ¦ÿÿMΠιCύÿMΜι/ώÿMθι'ώÿMΜι'ύÿ‹MΜιώÿMΐιύÿ‹MΈιώÿMΜιύÿ‹EΔƒΰ„   ƒeΔ32+rdi]
        mov     r14,r11
        mul     rax
        neg     r15
        mov     r11,QWORD[40+rdi]
        adc     rbx,rax
        mov     rax,QWORD[16+rbp*1+rsi]
        mov     QWORD[16+rdi],rbx
        adc     r8,rdx
        mov     QWORD[24+rdi],r8
        sbb     r15,r15
        lea     rdi,[64+rdi]
        add     rbp,32
        jnz     NEAR $L$sqr4x_shift_n_add

        lea     r12,[r10*2+r14]
DB      0x67
        shr     r10,63
        lea     r13,[r11*2+rcx]
        shr     r11,63
        or      r13,r10
        mov     r10,QWORD[((-16))+rdi]
        mov     r14,r11
        mul     rax
        neg     r15
        mov     r11,QWORD[((-8))+rdi]
        adc     r12,rax
        mov     rax,QWORD[((-8))+rsi]
        mov     QWORD[((-32))+rdi],r12
        adc     r13,rdx

        lea     rbx,[r10*2+r14]
        mov     QWORD[((-24))+rdi],r13
        sbb     r15,r15
        shr     r10,63
        lea     r8,[r11*2+rcx]
        shr     r11,63
        or      r8,r10
        mul     rax
        neg     r15
        adc     rbx,rax
        adc     r8,rdx
        mov     QWORD[((-16))+rdi],rbx
        mov     QWORD[((-8))+rdi],r8
DB      102,72,15,126,213
__bn_sqr8x_reduction:
        xor     rax,rax
        lea     rcx,[rbp*1+r9]
        lea     rdx,[((48+8))+r9*2+rsp]
        mov     QWORD[((0+8))+rsp],rcx
        lea     rdi,[((48+8))+r9*1+rsp]
        mov     QWORD[((8+8))+rsp],rdx
        neg     r9
        jmp     NEAR $L$8x_reduction_loop

ALIGN   32
$L$8x_reduction_loop:
        lea     rdi,[r9*1+rdi]
DB      0x66
        mov     rbx,QWORD[rdi]
        mov     r9,QWORD[8+rdi]
        mov     r10,QWORD[16+rdi]
        mov     r11,QWORD[24+rdi]
        mov     r12,QWORD[32+rdi]
        mov     r13,QWORD[40+rdi]
        mov     r14,QWORD[48+rdi]
        mov     r15,QWORD[56+rdi]
        mov     QWORD[rdx],rax
        lea     rdi,[64+rdi]

DB      0x67
        mov     r8,rbx
        imul    rbx,QWORD[((32+8))+rsp]
        mov     rax,QWORD[rbp]
        mov     ecx,8
        jmp     NEAR $L$8x_reduce

ALIGN   32
$L$8x_reduce:
        mul     rbx
        mov     rax,QWORD[8+rbp]
        neg     r8
        mov     r8,rdx
        adc     r8,0

        mul     rbx
        add     r9,rax
        mov     rax,QWORD[16+rbp]
        adc     rdx,0
        add     r8,r9
        mov     QWORD[((48-8+8))+rcx*8+rsp],rbx
        mov     r9,rdx
        adc     r9,0

        mul     rbx
        add     r10,rax
        mov     rax,QWORD[24+rbp]
        adc     rdx,0
        add     r9,r10
        mov     rsi,QWORD[((32+8))+rsp]
        mov     r10,rdx
        adc     r10,0

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[32+rbp]
        adc     rdx,0
        imul    rsi,r8
        add     r10,r11
        mov     r11,rdx
        adc     r11,0

        mul     rbx
        add     r12,rax
        mov     rax,QWORD[40+rbp]
        adc     rdx,0
        add     r11,r12
        mov     r12,rdx
        adc     r12,0

        mul     rbx
        add     r13,rax
        mov     rax,QWORD[48+rbp]
        adc     rdx,0
        add     r12,r13
        mov     r13,rdx
        adc     r13,0

        mul     rbx
        add     r14,rax
        mov     rax,QWORD[56+rbp]
        adc     rdx,0
        add     r13,r14
        mov     r14,rdx
        adc     r14,0

        mul     rbx
        mov     rbx,rsi
        add     r15,rax
        mov     rax,QWORD[rbp]
        adc     rdx,0
        add     r14,r15
        mov     r15,rdx
        adc     r15,0

        dec     ecx
        jnz     NEAR $L$8x_reduce

        lea     rbp,[64+rbp]
        xor     rax,rax
        mov     rdx,QWORD[((8+8))+rsp]
        cmp     rbp,QWORD[((0+8))+rsp]
        jae     NEAR $L$8x_no_tail

DB      0x66
        add     r8,QWORD[rdi]
        adc     r9,QWORD[8+rdi]
        adc     r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        sbb     rsi,rsi

        mov     rbx,QWORD[((48+56+8))+rsp]
        mov     ecx,8
        mov     rax,QWORD[rbp]
        jmp     NEAR $L$8x_tail

ALIGN   32
$L$8x_tail:
        mul     rbx
        add     r8,rax
        mov     rax,QWORD[8+rbp]
        mov     QWORD[rdi],r8
        mov     r8,rdx
        adc     r8,0

        mul     rbx
        add     r9,rax
        mov     rax,QWORD[16+rbp]
        adc     rdx,0
        add     r8,r9
        lea     rdi,[8+rdi]
        mov     r9,rdx
        adc     r9,0

        mul     rbx
        add     r10,rax
        mov     rax,QWORD[24+rbp]
        adc     rdx,0
        add     r9,r10
        mov     r10,rdx
        adc     r10,0

        mul     rbx
        add     r11,rax
        mov     rax,QWORD[32+rbp]
        adc     rdx,0
        add     r10,r11
        mov     r11,rdx
        adc     r11,0

        mul     rbx
        add     r12,rax
        mov     rax,QWORD[40+rbp]
        adc     rdx,0
        add     r11,r12
        mov     r12,rdx
        adc     r12,0

        mul     rbx
        add     r13,rax
        mov     rax,QWORD[48+rbp]
        adc     rdx,0
        add     r12,r13
        mov     r13,rdx
        adc     r13,0

        mul     rbx
        add     r14,rax
        mov     rax,QWORD[56+rbp]
        adc     rdx,0
        add     r13,r14
        mov     r14,rdx
        adc     r14,0

        mul     rbx
        mov     rbx,QWORD[((48-16+8))+rcx*8+rsp]
        add     r15,rax
        adc     rdx,0
        add     r14,r15
        mov     rax,QWORD[rbp]
        mov     r15,rdx
        adc     r15,0

        dec     ecx
        jnz     NEAR $L$8x_tail

        lea     rbp,[64+rbp]
        mov     rdx,QWORD[((8+8))+rsp]
        cmp     rbp,QWORD[((0+8))+rsp]
        jae     NEAR $L$8x_tail_done

        mov     rbx,QWORD[((48+56+8))+rsp]
        neg     rsi
        mov     rax,QWORD[rbp]
        adc     r8,QWORD[rdi]
        adc     r9,QWORD[8+rdi]
        adc     r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        sbb     rsi,rsi

        mov     ecx,8
        jmp     NEAR $L$8x_tail

ALIGN   32
$L$8x_tail_done:
        xor     rax,rax
        add     r8,QWORD[rdx]
        adc     r9,0
        adc     r10,0
        adc     r11,0
        adc     r12,0
        adc     r13,0
        adc     r14,0
        adc     r15,0
        adc     rax,0

        neg     rsi
$L$8x_no_tail:
        adc     r8,QWORD[rdi]
        adc     r9,QWORD[8+rdi]
        adc     r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        adc     rax,0
        mov     rcx,QWORD[((-8))+rbp]
        xor     rsi,rsi

DB      102,72,15,126,213

        mov     QWORD[rdi],r8
        mov     QWORD[8+rdi],r9
DB      102,73,15,126,217
        mov     QWORD[16+rdi],r10
        mov     QWORD[24+rdi],r11
        mov     QWORD[32+rdi],r12
        mov     QWORD[40+rdi],r13
        mov     QWORD[48+rdi],r14
        mov     QWORD[56+rdi],r15
        lea     rdi,[64+rdi]

        cmp     rdi,rdx
        jb      NEAR $L$8x_reduction_loop
        DB      0F3h,0C3h               ;repret



ALIGN   32
__bn_post4x_internal:

        mov     r12,QWORD[rbp]
        lea     rbx,[r9*1+rdi]
        mov     rcx,r9
DB      102,72,15,126,207
        neg     rax
DB      102,72,15,126,206
        sar     rcx,3+2
        dec     r12
        xor     r10,r10
        mov     r13,QWORD[8+rbp]
        mov     r14,QWORD[16+rbp]
        mov     r15,QWORD[24+rbp]
        jmp     NEAR $L$sqr4x_sub_entry

ALIGN   16
$L$sqr4x_sub:
        mov     r12,QWORD[rbp]
        mov     r13,QWORD[8+rbp]
        mov     r14,QWORD[16+rbp]
        mov     r15,QWORD[24+rbp]
$L$sqr4x_sub_entry:
        lea     rbp,[32+rbp]
        not     r12
        not     r13
        not     r14
        not     r15
        and     r12,rax
        and     r13,rax
        and     r14,rax
        and     r15,rax

        neg     r10
        adc     r12,QWORD[rbx]
        adc     r13,QWORD[8+rbx]
        adc     r14,QWORD[16+rbx]
        adc     r15,QWORD[24+rbx]
        mov     QWORD[rdi],r12
        lea     rbx,[32+rbx]
        mov     QWORD[8+rdi],r13
        sbb     r10,r10
        mov     QWORD[16+rdi],r14
        mov     QWORD[24+rdi],r15
        lea     rdi,[32+rdi]

        inc     rcx
        jnz     NEAR $L$sqr4x_sub

        mov     r10,r9
        neg     r9
        DB      0F3h,0C3h               ;repret



ALIGN   32
bn_mulx4x_mont_gather5:
        mov     QWORD[8+rsp],rdi        ;WIN64 prologue
        mov     QWORD[16+rsp],rsi
        mov     rax,rsp
$L$SEH_begin_bn_mulx4x_mont_gather5:
        mov     rdi,rcx
        mov     rsi,rdx
        mov     rdx,r8
        mov     rcx,r9
        mov     r8,QWORD[40+rsp]
        mov     r9,QWORD[48+rsp]



        mov     rax,rsp

$L$mulx4x_enter:
        push    rbx

        push    rbp

        push    r12

        push    r13

        push    r14

        push    r15

$L$mulx4x_prologue:

        shl     r9d,3
        lea     r10,[r9*2+r9]
        neg     r9
        mov     r8,QWORD[r8]










        lea     r11,[((-320))+r9*2+rsp]
        mov     rbp,rsp
        sub     r11,rdi
        and     r11,4095
        cmp     r10,r11
        jb      NEAR $L$mulx4xsp_alt
        sub     rbp,r11
        lea     rbp,[((-320))+r9*2+rbp]
        jmp     NEAR $L$mulx4xsp_done

$L$mulx4xsp_alt:
        lea     r10,[((4096-320))+r9*2]
        lea     rbp,[((-320))+r9*2+rbp]
        sub     r11,r10
        mov     r10,0
        cmovc   r11,r10
        sub     rbp,r11
$L$mulx4xsp_done:
        and     rbp,-64
        mov     r11,rsp
        sub     r11,rbp
        and     r11,-4096
        lea     rsp,[rbp*1+r11]
        mov     r10,QWORD[rsp]
        cmp     rsp,rbp
        ja      NEAR $L$mulx4x_page_walk
        jmp     NEAR $L$mulx4x_page_walk_done

$L$mulx4x_page_walk:
        lea     rsp,[((-4096))+rsp]
        mov     r10,QWORD[rsp]
        cmp     rsp,rbp
        ja      NEAR $L$mulx4x_page_walk
$L$mulx4x_page_walk_done:













        mov     QWORD[32+rsp],r8
        mov     QWORD[40+rsp],rax

$L$mulx4x_body:
        call    mulx4x_internal

        mov     rsi,QWORD[40+rsp]

        mov     rax,1

        mov     r15,QWORD[((-48))+rsi]

        mov     r14,QWORD[((-40))+rsi]

        mov     r13,QWORD[((-32))+rsi]

        mov     r12,QWORD[((-24))+rsi]

        mov     rbp,QWORD[((-16))+rsi]

        mov     rbx,QWORD[((-8))+rsi]

        lea     rsp,[rsi]

$L$mulx4x_epilogue:
        mov     rdi,QWORD[8+rsp]        ;WIN64 epilogue
        mov     rsi,QWORD[16+rsp]
        DB      0F3h,0C3h               ;repret

$L$SEH_end_bn_mulx4x_mont_gather5:


ALIGN   32
mulx4x_internal:

        mov     QWORD[8+rsp],r9
        mov     r10,r9
        neg     r9
        shl     r9,5
        neg     r10
        lea     r13,[128+r9*1+rdx]
        shr     r9,5+5
        movd    xmm5,DWORD[56+rax]
        sub     r9,1
        lea     rax,[$L$inc]
        mov     QWORD[((16+8))+rsp],r13
        mov     QWORD[((24+8))+rsp],r9
        mov     QWORD[((56+8))+rsp],rdi
        movdqa  xmm0,XMMWORD[rax]
        movdqa  xmm1,XMMWORD[16+rax]
        lea     r10,[((88-112))+r10*1+rsp]
        lea     rdi,[128+rdx]

        pshufd  xmm5,xmm5,0
        movdqa  xmm4,xmm1
DB      0x67
        movdqa  xmm2,xmm1
DB      0x67
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[112+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[128+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[144+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[160+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[176+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[192+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[208+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[224+r10],xmm3
        movdqa  xmm3,xmm4
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[240+r10],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[256+r10],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[272+r10],xmm2
        movdqa  xmm2,xmm4

        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[288+r10],xmm3
        movdqa  xmm3,xmm4
DB      0x67
        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[304+r10],xmm0

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[320+r10],xmm1

        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[336+r10],xmm2

        pand    xmm0,XMMWORD[64+rdi]
        pand    xmm1,XMMWORD[80+rdi]
        pand    xmm2,XMMWORD[96+rdi]
        movdqa  XMMWORD[352+r10],xmm3
        pand    xmm3,XMMWORD[112+rdi]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[((-128))+rdi]
        movdqa  xmm5,XMMWORD[((-112))+rdi]
        movdqa  xmm2,XMMWORD[((-96))+rdi]
        pand    xmm4,XMMWORD[112+r10]
        movdqa  xmm3,XMMWORD[((-80))+rdi]
        pand    xmm5,XMMWORD[128+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[144+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[160+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[((-64))+rdi]
        movdqa  xmm5,XMMWORD[((-48))+rdi]
        movdqa  xmm2,XMMWORD[((-32))+rdi]
        pand    xmm4,XMMWORD[176+r10]
        movdqa  xmm3,XMMWORD[((-16))+rdi]
        pand    xmm5,XMMWORD[192+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[208+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[224+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        movdqa  xmm4,XMMWORD[rdi]
        movdqa  xmm5,XMMWORD[16+rdi]
        movdqa  xmm2,XMMWORD[32+rdi]
        pand    xmm4,XMMWORD[240+r10]
        movdqa  xmm3,XMMWORD[48+rdi]
        pand    xmm5,XMMWORD[256+r10]
        por     xmm0,xmm4
        pand    xmm2,XMMWORD[272+r10]
        por     xmm1,xmm5
        pand    xmm3,XMMWORD[288+r10]
        por     xmm0,xmm2
        por     xmm1,xmm3
        pxor    xmm0,xmm1
        pshufd  xmm1,xmm0,0x4e
        por     xmm0,xmm1
        lea     rdi,[256+rdi]
DB      102,72,15,126,194
        lea     rbx,[((64+32+8))+rsp]

        mov     r9,rdx
        mulx    rax,r8,QWORD[rsi]
        mulx    r12,r11,QWORD[8+rsi]
        add     r11,rax
        mulx    r13,rax,QWORD[16+rsi]
        adc     r12,rax
        adc     r13,0
        mulx    r14,rax,QWORD[24+rsi]

        mov     r15,r8
        imul    r8,QWORD[((32+8))+rsp]
        xor     rbp,rbp
        mov     rdx,r8

        mov     QWORD[((8+8))+rsp],rdi

        lea     rsi,[32+rsi]
        adcx    r13,rax
        adcx    r14,rbp

        mulx    r10,rax,QWORD[rcx]
        adcx    r15,rax
        adox    r10,r11
        mulx    r11,rax,QWORD[8+rcx]
        adcx    r10,rax
        adox    r11,r12
        mulx    r12,rax,QWORD[16+rcx]
        mov     rdi,QWORD[((24+8))+rsp]
        mov     QWORD[((-32))+rbx],r10
        adcx    "“   $Μ                        ÿÿÿÿT:    "“   XΜ                            ÿÿÿÿΈ:    w:   :   ‡:   :   —:   °:   Ρ:   Ω:   α:	   ι:
   ρ:   ω:   ;   ;   ;"“   όΜ                       ÿÿÿÿ:;    E;   P;   [;   f;"“   HΝ                       ÿÿÿÿ;"“   tΝ                        ÿÿÿÿΏ;    ―;   ·;"“   °Ν                        ÿÿÿÿύ;ÿÿÿÿ<ÿÿÿÿ<ÿÿÿÿ<"“   τΝ                        ÿÿÿÿB<    "“   (Ξ                            ÿÿÿÿf<    n<    v<    ‚<    <    <    ¦<   ²<   Ί<   Ί<	   Δ<
   Μ<	   Μ<   Φ<   ή<   ή<"“   ΜΞ                       ÿÿÿÿ="“   ψΞ                        ÿÿÿÿ)="“   $Ο                        ÿÿÿÿ^=ÿÿÿÿQ=    "“	   `Ο                            ÿÿÿÿ®=    Ο=    †=   =   –=   =   ¦=    Η=        "“   ΜΟ                        ÿÿÿÿ>    %>    ό=    >"“   Π                        ÿÿÿÿR>"“   <Π                        ÿÿÿÿ>"“   hΠ                        ÿÿÿÿΆ>"“   ”Π                        ÿÿÿÿΦ>ÿÿÿÿή>"“   ΘΠ                        ÿÿÿÿ?    ?   ?    -?"“   Ρ                        ÿÿÿÿX?    P?"“   @Ρ                        ÿÿÿÿ?    ”?    ?   ¤?   ¬?"“   Ρ                       ÿÿÿÿΩ?"“   ΈΡ                        ÿÿÿÿό?    @"“   μΡ                        ÿÿÿÿ'@"“   Ò                       ÿÿÿÿJ@    R@"“   LÒ                       ÿÿÿÿx@"“   xÒ                       ÿÿÿÿ›@    ¦@"“   ¬Ò                        ÿÿÿÿη@ÿÿÿÿο@"“   ΰÒ                        ÿÿÿÿA"“   Σ                        ÿÿÿÿ5Aÿÿÿÿ    ÿÿÿÿ        =A    JAÿÿÿÿRA"“   `Σ                        ÿÿÿÿuAÿÿÿÿ    ÿÿÿÿ    ÿÿÿÿ        }A    Aÿÿÿÿ•A"“   ΌΣ                        ÿÿÿÿΒA    ΞA"“   πΣ                       ÿÿÿÿτA"“   Τ                        ÿÿÿÿB    B"“   PΤ                        ÿÿÿÿGBÿÿÿÿ        OB   WB   `BÿÿÿÿhB"“   ¤Τ                        ÿÿÿÿ‹Bÿÿÿÿ        “B   ›B   ¤Bÿÿÿÿ¬B    "“	    Υ                            ÿÿÿÿ            ÿÿÿÿΟB   ΧB   ΰB   νB   υB   C   
C"“   lΥ                        ÿÿÿÿ            ÿÿÿÿ-C   5C   >C"“   ΈΥ                        ÿÿÿÿaC"“   δΥ                        ÿÿÿÿ„C"“   Φ                       ÿÿÿÿ§C"“   <Φ                        ÿÿÿÿΚCÿÿÿÿÒC   έC   εC   πC   όC"“   Φ                        ÿÿÿÿDÿÿÿÿ'D   2D   :D   ED   YD   QD"“   μΦ                        ÿÿÿÿ|Dÿÿÿÿ„D   D   —D   ΆD"“   8Χ                       ÿÿÿÿΙD    ΤD   ίD    λDÿÿÿÿσD"“   „Χ                        ÿÿÿÿE    E"“   ΈΧ                        ÿÿÿÿBE    KE"“   μΧ                       ÿÿÿÿnE"“   Ψ                       ÿÿÿÿ‘E"“   DΨ                       ÿÿÿÿ΄E    ΏE"“   xΨ                       ÿÿÿÿεE    πE"“   ¬Ψ                        ÿÿÿÿF    F   +F   3F   ;F"“   ψΨ                        ÿÿÿÿbF    jF   rF    ~F"“   <Ω                        ÿÿÿÿΘFÿÿÿÿ΅Fÿÿÿÿ®Fÿÿÿÿ»F"“   €Ω                        ÿÿÿÿλFÿÿÿÿψF"“   ΄Ω                        ÿÿÿÿ(G     G    AG    "“   ψΩ                            ÿÿÿÿiGÿÿÿÿqGÿÿÿÿyG   G   ‰G   ‘G   ™G   ΅G"“   `Ϊ                            ÿÿÿÿΞGÿÿÿÿΦGÿÿÿÿήG   ζG   ξG   φG   ώG   H"“   ΔΪ                        ÿÿÿÿlHÿÿÿÿwHÿÿÿÿ3HÿÿÿÿFH   YH"“   Ϋ                        ÿÿÿÿΪHÿÿÿÿªHÿÿÿÿΊH   ΚH"“   TΫ                        ÿÿÿÿύHÿÿÿÿI    "“   Ϋ                            ÿÿÿÿXI    8I   @I   HI   PI    ±I    qI    yI   I   ‰I   ‘I   ™I   ΅I   ©I"“   $ά                        ÿÿÿÿζI    J    ήI    ÿI    "“?   pά                            ÿÿÿÿEJ    *J   2J   :J   aJ   iJ   tJ   J   J   RL   •J    J   ¨J   °J   ΈJ   ΐJ   ΘJ   ΠJ   ΫJ   ζJ   ρJ   ωJ   K   	K   K   K   !K   )K   1K   9K   AK   IK   QK   YK!   aK   iK#   qK$   yK%   K$   ‰K   ‘K(   ™K   ΅K*   ©K+   ±K*   ΉK   ΑK.   ΙK/   ΡK0   ΩK.   αK   ιK3   ρK4   ωK5   L6   	L7   L8   L9   'L6   2L;   :L6   BL6   JL"“   ή                            ÿÿÿÿÒL    ‚L   L   ’L   ’L   L    ’L   ΆL   ªL   ²L   ΊL
   ΒL   ΚL    λL"“   $ί                       ÿÿÿÿM     M   +M   6M"“   hί                       ÿÿÿÿ\M"“   ”ί                        ÿÿÿÿ”M    M   M"“   Πί                        ÿÿÿÿθM    ΘM   ΠM   ΨM   ΰM    N   	N"“   ,ΰ                        ÿÿÿÿaN    /N   QN    ƒN   N"“   xΰ                        ÿÿÿÿΑN    ΙN   ΡN   ΩN   αN"“   Δΰ                        ÿÿÿÿO    OÿÿÿÿOÿÿÿÿCOÿÿÿÿO   6O"“   α                        ÿÿÿÿfO"“	   Hα                            ÿÿÿÿ‰O    ‘O   ™O   ΅O   ©Oÿÿÿÿ±O   ΉO   ΑO   ΙO"“   ΄α                        ÿÿÿÿμOÿÿÿÿτO    "“   πα   Πβ                    ÿÿÿÿP    P   *P   5P   @P                 ΥP          KP	   jP
   wP	   ΰP          ‚P                        P   •P   P   ¥P   ­P   µP   ½P   ΕP   ΝP   θP            ψβ            γ    ΌΆÿÿÿ΄    ΌΆ$ÿÿÿΌ"“   <γ                        ÿÿÿÿ QÿÿÿÿQ"“   pγ                        ÿÿÿÿMQ"“   γ                        ÿÿÿÿpQ"“   Θγ                        ÿÿÿÿQ    ¥Q"“   όγ                       ÿÿÿÿÒQ"“   (δ                        ÿÿÿÿυQ"“   Tδ                        ÿÿÿÿR"“   €δ                        ÿÿÿÿ;R    CR"“   ΄δ                        ÿÿÿÿfR    qR    yR"“   πδ                        ÿÿÿÿR    ªR    ²R"“   ,ε   <ε                ÿÿÿÿ    ÿÿÿÿ                  Pε            “"“   „ε                        ÿÿÿÿσR    ώR    S"“   ΐε                        ÿÿÿÿ,S"“   με                        ÿÿÿÿ`S"“   ζ                        ÿÿÿÿ“S"“   Dζ                        ÿÿÿÿ¶S"“   pζ   €ζ                ÿÿÿÿ    ÿÿÿÿ                  ”ζ            ±"“   Θζ   Ψζ                ÿÿÿÿ    ÿÿÿÿ                  μζ            λ "“    η   0η                ÿÿÿÿ    ÿÿÿÿ                  Dη            Ύ!"“   xη                        ÿÿÿÿ*T"“   ¤η                       ÿÿÿÿMT"“   Πη                        ÿÿÿÿT    sT"“   θ                        ÿÿÿÿΐT    ΘT   ΠT   ΫT   ζT    ρT"“   Xθ                        ÿÿÿÿbU    U   0U   IU"“   θ                       ÿÿÿÿ–Uÿÿÿÿ΅U   ©Uÿÿÿÿ΄U"“   ΰθ                       ÿÿÿÿΧU    ίUÿÿÿÿκU"“   ι                       ÿÿÿÿV"“   Hι                       ÿÿÿÿ0V    ;V"“   |ι                        ÿÿÿÿ£V    aV   zV   “V   ›V"“   Θι                       ÿÿÿÿΧV    ίV"“   όι                        ÿÿÿÿW"“   (κ                        ÿÿÿÿ(W"“   Tκ   dκ                ÿÿÿÿ    ÿÿÿÿ                  xκ            ε<"“   ¬κ                        ÿÿÿÿfW"“   Ψκ                        ÿÿÿÿ‰W"“   λ                       ÿÿÿÿ¬W    ΄W"“   8λ                        ÿÿÿÿβW    ΪW"“   lλ                        ÿÿÿÿX    X   'X"“   ¨λ                        ÿÿÿÿJXÿÿÿÿRX"“   άλ                       ÿÿÿÿ…X"“   μ                       ÿÿÿÿ¨Xÿÿÿÿ°X"“   <μ                        ÿÿÿÿΣXÿÿÿÿΫX"“   pμ                       ÿÿÿÿώX"“-    μ                            ÿÿÿÿ!Y    ,Y   :Y   HY   VY   aY   oY   ~Y   ‰Y   ”Y	   Y	   §Y	   ²Y	   ½Y	   ΘY	   ΨY   γY   ξY   ωY	   Z	   Z	   Z	   %Z	   0Z	   ;Z	   FZ	   QZ	   \Z	   lZ	   wZ	   ‚Z	   Z	   Z    £Z    ®Z    ΉZ    ΔZ    ΟZ    ΪZ    εZ	   πZ	   ϋZ   [   [   ["“   ,ξ                        ÿÿÿÿO["“   Xξ                       ÿÿÿÿs["“   „ξ                       ÿÿÿÿ–["“   °ξ                       ÿÿÿÿΉ["“   άξ                       ÿÿÿÿά["“   ο                       ÿÿÿÿ\ÿÿÿÿ
\"“   @ο                           ÿÿÿÿ-\    5\   @\   K\   V\   a\   m\   u\"“   ¤ο                        ÿÿÿÿ\     \"“   Ψο   θο                ÿÿÿÿ    ÿÿÿÿ                  όο            ε`"“   0π   @π                ÿÿÿÿ    ÿÿÿÿ                  Tπ            Ιa"“   π                        ÿÿÿÿώ\"“   ΄π                        ÿÿÿÿ!]ÿÿÿÿ)]ÿÿÿÿ1]ÿÿÿÿ9]ÿÿÿÿA]ÿÿÿÿI]ÿÿÿÿQ]"“   ρ                        ÿÿÿÿt]ÿÿÿÿ|]ÿÿÿÿ„]"“   Lρ                       ÿÿÿÿ§]"“   xρ                       ÿÿÿÿΚ]"“   ¤ρ                       ÿÿÿÿπ]ÿÿÿÿψ]"“   Ψρ                       ÿÿÿÿ^ÿÿÿÿ#^"“   ς                       ÿÿÿÿF^"“   8ς                       ÿÿÿÿi^"“   dς                        ÿÿÿÿ^ÿÿÿÿ”^"“   ς                        ÿÿÿÿ·^ÿÿÿÿΏ^   Η^ÿÿÿÿΟ^"“   άς                        ÿÿÿÿς^ÿÿÿÿϊ^   _ÿÿÿÿ_"“    σ                       ÿÿÿÿ0_    8_ÿÿÿÿC_"“   \σ                       ÿÿÿÿf_    n_ÿÿÿÿv_"“   σ                       ÿÿÿÿ™_"“   Δσ                        ÿÿÿÿΌ_ÿÿÿÿΔ_   Μ_"“    τ                        ÿÿÿÿο_ÿÿÿÿχ_   ÿ_"“   <τ                       ÿÿÿÿY`    @`"“   pτ                        ÿÿÿÿ`"“   τ                        ÿÿÿÿ°`"“   Θτ                       ÿÿÿÿΣ`"“   ττ                        ÿÿÿÿa    φ`   ώ`"“   0υ                        ÿÿÿÿUaÿÿÿÿ]a   ea   maÿÿÿÿma"“   |υ                       ÿÿÿÿa"“   ¨υ                       ÿÿÿÿ½a"“   Τυ                        ÿÿÿÿΰa    θaÿÿÿÿθa"“   φ                       ÿÿÿÿbÿÿÿÿb"“   Dφ                       ÿÿÿÿ@bÿÿÿÿHb"“   xφ                        ÿÿÿÿkb"“   ¤φ                       ÿÿÿÿb"“   Πφ                       ÿÿÿÿΒb"“   όφ                       ÿÿÿÿεb"“   (χ                       ÿÿÿÿc"“   Tχ                        ÿÿÿÿ+c"“   €χ                        ÿÿÿÿNc"“   ¬χ                       ÿÿÿÿvc    ~c   ‰c   ”c"“   πχ                        ÿÿÿÿ·c"“   ψ                        ÿÿÿÿΪc    βc"“   Pψ                        ÿÿÿÿ
dÿÿÿÿd"“   „ψ                        ÿÿÿÿ5d"“   °ψ                        ÿÿÿÿid"“   άψ                        ÿÿÿÿd"“   ω                       ÿÿÿÿ―d"“   4ω                       ÿÿÿÿÒd"“   `ω                        ÿÿÿÿ e    υd"“   ”ω                       ÿÿÿÿ4e"“   ΐω                       ÿÿÿÿZe"“   μω                        ÿÿÿÿ€eÿÿÿÿeÿÿÿÿe"“   (ϊ                       ÿÿÿÿ³eÿÿÿÿ»e"“   \ϊ                        ÿÿÿÿήe    λeÿÿÿÿσe"“   ϊ                        ÿÿÿÿf    !f"“   Μϊ                       ÿÿÿÿGf    Rf    ]f"“   ϋ                        ÿÿÿÿƒf"“   4ϋ                        ÿÿÿÿ¦f"“   `ϋ                        ÿÿÿÿΤf    Μf"“   ”ϋ                       ÿÿÿÿg    "“	   Θϋ                            ÿÿÿÿ+gÿÿÿÿ3g   ;gÿÿÿÿCg   Kg   Vg   ag   lg   wg"“   4ό                        ÿÿÿÿg"“   `ό                        ÿÿÿÿΩg    Ρg"“   ”ό                        ÿÿÿÿh"“   ΐό                       ÿÿÿÿAhÿÿÿÿLh"“!   ψό                            ÿÿÿÿi    rh    ‹h   ¤h   ½h   ½h   Εh    ½h   Νh   Υh   έh   εh   νh   υh   ύh   i   i   7i   7i   ?i   7i   Gi   Oi   Wi   _i   gi   ri   }i   …i   ¦i   ®i   ¶i    Αi"“   $ώ                       ÿÿÿÿδi    οi    ϊiÿÿÿÿj"“   hώ                       ÿÿÿÿ(j    0j    ;j"“   ¨ώ                            ÿÿÿÿ^j    fj   qj   yj   „j   j   ”j   j   ¤j   ―j   Ίj   Βj   Νj   Ψjÿÿÿÿζj"“   Dÿ                       ÿÿÿÿ	k    k   k   *k   8k    Ck"“   ÿ   °ÿ                ÿÿÿÿ    ÿÿÿÿ       fk              Δÿ   ΠΒ    Ϋ‰   8Γ                 "“                            ÿÿÿÿ‰k    ‘kÿÿÿÿ™k"“   T                         ÿÿÿÿΌk    Δk    Μk   Τk    αk"“                             ÿÿÿÿl"“   Μ                         ÿÿÿÿ8l"“   ψ                    ÿÿÿÿ    ÿÿÿÿ       ll              $	   8Γ     	   ΠΒ    ¨            °"“   x                        ÿÿÿÿl"“   ¤                        ÿÿÿÿ²lÿÿÿÿΊlÿÿÿÿΒl    "“   ψ   δ                   
         `ÿÿÿÿοl    χl           m   m   #m   +m   3m   ;m   Cm   Km           Sm            "“   ”                        ÿÿÿÿvmÿÿÿÿmÿÿÿÿ†mÿÿÿÿ~m"“   Ψ                       ÿÿÿÿ±m    Ήm   Δm   Οm    Χm"“   $                       ÿÿÿÿϊm"“   P                       ÿÿÿÿn"“   |                        ÿÿÿÿCn    Kn   dn   ln   tn   |n    „n"“   Ψ                        ÿÿÿÿ§nÿÿÿÿ―n"“                              ÿÿÿÿÒn    Ϊn   εn   πn   ϋn   o   oÿÿÿÿo"“   t                       ÿÿÿÿ<oÿÿÿÿDo"“   ¨                       ÿÿÿÿgoÿÿÿÿoo"“   ά                       ÿÿÿÿ’o"“                          ÿÿÿÿµo    ½oÿÿÿÿΘo"“   D                        ÿÿÿÿλo"“   p                        ÿÿÿÿpÿÿÿÿp"“   ¤                        ÿÿÿÿCp    "“   Ψ                            ÿÿÿÿbq    p   ‰p   ‘p   ™p   ²p   Ώp   Ηp   Οp   Χp   ίp
   ηp   οp   χp   ÿp
   q   q   q   q   'q   /q   /q   7q   ?q   Gq   Oq   Wq   {q   ƒq   ‹q"“   μ                   ÿÿÿÿ    ÿÿÿÿ       ±q                          »"“   L   d                ÿÿÿÿΤq                            x            "“   ¬                       ÿÿÿÿχq    r    "“   θ                            ÿÿÿÿ(rÿÿÿÿ0r   ;r   Fr   Qr   \r   gr   or   zr   ‚r	   r	   •r"“   l                        ÿÿÿÿ»r"“                          ÿÿÿÿοr"“   Δ                       ÿÿÿÿs"“   π                       ÿÿÿÿ5s"“   	                       ÿÿÿÿXs    cs"“   P	                        ÿÿÿÿ΅s    ‰s   ‘s   ™s   Ίs    Βs"“   ¤	                        ÿÿÿÿοs    ÿs    χs"“   ΰ	                        ÿÿÿÿ4tÿÿÿÿ,t"“   
                       ÿÿÿÿat"“   @
                        ÿÿÿÿ„t    t"“   t
                        ÿÿÿÿ―tÿÿÿÿ·t"“   ¨
                        ÿÿÿÿτt    δt   u   μt"“   μ
                        ÿÿÿÿJu    :u   Bu"“   (                        ÿÿÿÿ~u"“   T   l                ÿÿÿÿ΅uÿÿÿÿ    ÿÿÿÿ                €            5­"“	   Έ                            ÿÿÿÿΔu    Μu   Τuÿÿÿÿ    ÿÿÿÿ        άu   ηuÿÿÿÿ    ÿÿÿÿοurbx
        adcx    r15,rbx

DB      0x67
        inc     rcx
        jnz     NEAR $L$sqrx8x_loop

        lea     rbp,[64+rbp]
        mov     rcx,-8
        cmp     rbp,QWORD[((8+8))+rsp]
        je      NEAR $L$sqrx8x_break

        sub     rbx,QWORD[((16+8))+rsp]
DB      0x66
        mov     rdx,QWORD[((-64))+rsi]
        adcx    r8,QWORD[rdi]
        adcx    r9,QWORD[8+rdi]
        adc     r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        lea     rdi,[64+rdi]
DB      0x67
        sbb     rax,rax
        xor     ebx,ebx
        mov     QWORD[((16+8))+rsp],rax
        jmp     NEAR $L$sqrx8x_loop

ALIGN   32
$L$sqrx8x_break:
        xor     rbp,rbp
        sub     rbx,QWORD[((16+8))+rsp]
        adcx    r8,rbp
        mov     rcx,QWORD[((24+8))+rsp]
        adcx    r9,rbp
        mov     rdx,QWORD[rsi]
        adc     r10,0
        mov     QWORD[rdi],r8
        adc     r11,0
        adc     r12,0
        adc     r13,0
        adc     r14,0
        adc     r15,0
        cmp     rdi,rcx
        je      NEAR $L$sqrx8x_outer_loop

        mov     QWORD[8+rdi],r9
        mov     r9,QWORD[8+rcx]
        mov     QWORD[16+rdi],r10
        mov     r10,QWORD[16+rcx]
        mov     QWORD[24+rdi],r11
        mov     r11,QWORD[24+rcx]
        mov     QWORD[32+rdi],r12
        mov     r12,QWORD[32+rcx]
        mov     QWORD[40+rdi],r13
        mov     r13,QWORD[40+rcx]
        mov     QWORD[48+rdi],r14
        mov     r14,QWORD[48+rcx]
        mov     QWORD[56+rdi],r15
        mov     r15,QWORD[56+rcx]
        mov     rdi,rcx
        jmp     NEAR $L$sqrx8x_outer_loop

ALIGN   32
$L$sqrx8x_outer_break:
        mov     QWORD[72+rdi],r9
DB      102,72,15,126,217
        mov     QWORD[80+rdi],r10
        mov     QWORD[88+rdi],r11
        mov     QWORD[96+rdi],r12
        mov     QWORD[104+rdi],r13
        mov     QWORD[112+rdi],r14
        lea     rdi,[((48+8))+rsp]
        mov     rdx,QWORD[rcx*1+rsi]

        mov     r11,QWORD[8+rdi]
        xor     r10,r10
        mov     r9,QWORD[((0+8))+rsp]
        adox    r11,r11
        mov     r12,QWORD[16+rdi]
        mov     r13,QWORD[24+rdi]


ALIGN   32
$L$sqrx4x_shift_n_add:
        mulx    rbx,rax,rdx
        adox    r12,r12
        adcx    rax,r10
DB      0x48,0x8b,0x94,0x0e,0x08,0x00,0x00,0x00
DB      0x4c,0x8b,0x97,0x20,0x00,0x00,0x00
        adox    r13,r13
        adcx    rbx,r11
        mov     r11,QWORD[40+rdi]
        mov     QWORD[rdi],rax
        mov     QWORD[8+rdi],rbx

        mulx    rbx,rax,rdx
        adox    r10,r10
        adcx    rax,r12
        mov     rdx,QWORD[16+rcx*1+rsi]
        mov     r12,QWORD[48+rdi]
        adox    r11,r11
        adcx    rbx,r13
        mov     r13,QWORD[56+rdi]
        mov     QWORD[16+rdi],rax
        mov     QWORD[24+rdi],rbx

        mulx    rbx,rax,rdx
        adox    r12,r12
        adcx    rax,r10
        mov     rdx,QWORD[24+rcx*1+rsi]
        lea     rcx,[32+rcx]
        mov     r10,QWORD[64+rdi]
        adox    r13,r13
        adcx    rbx,r11
        mov     r11,QWORD[72+rdi]
        mov     QWORD[32+rdi],rax
        mov     QWORD[40+rdi],rbx

        mulx    rbx,rax,rdx
        adox    r10,r10
        adcx    rax,r12
        jrcxz   $L$sqrx4x_shift_n_add_break
DB      0x48,0x8b,0x94,0x0e,0x00,0x00,0x00,0x00
        adox    r11,r11
        adcx    rbx,r13
        mov     r12,QWORD[80+rdi]
        mov     r13,QWORD[88+rdi]
        mov     QWORD[48+rdi],rax
        mov     QWORD[56+rdi],rbx
        lea     rdi,[64+rdi]
        nop
        jmp     NEAR $L$sqrx4x_shift_n_add

ALIGN   32
$L$sqrx4x_shift_n_add_break:
        adcx    rbx,r13
        mov     QWORD[48+rdi],rax
        mov     QWORD[56+rdi],rbx
        lea     rdi,[64+rdi]
DB      102,72,15,126,213
__bn_sqrx8x_reduction:
        xor     eax,eax
        mov     rbx,QWORD[((32+8))+rsp]
        mov     rdx,QWORD[((48+8))+rsp]
        lea     rcx,[((-64))+r9*1+rbp]

        mov     QWORD[((0+8))+rsp],rcx
        mov     QWORD[((8+8))+rsp],rdi

        lea     rdi,[((48+8))+rsp]
        jmp     NEAR $L$sqrx8x_reduction_loop

ALIGN   32
$L$sqrx8x_reduction_loop:
        mov     r9,QWORD[8+rdi]
        mov     r10,QWORD[16+rdi]
        mov     r11,QWORD[24+rdi]
        mov     r12,QWORD[32+rdi]
        mov     r8,rdx
        imul    rdx,rbx
        mov     r13,QWORD[40+rdi]
        mov     r14,QWORD[48+rdi]
        mov     r15,QWORD[56+rdi]
        mov     QWORD[((24+8))+rsp],rax

        lea     rdi,[64+rdi]
        xor     rsi,rsi
        mov     rcx,-8
        jmp     NEAR $L$sqrx8x_reduce

ALIGN   32
$L$sqrx8x_reduce:
        mov     rbx,r8
        mulx    r8,rax,QWORD[rbp]
        adcx    rax,rbx
        adox    r8,r9

        mulx    r9,rbx,QWORD[8+rbp]
        adcx    r8,rbx
        adox    r9,r10

        mulx    r10,rbx,QWORD[16+rbp]
        adcx    r9,rbx
        adox    r10,r11

        mulx    r11,rbx,QWORD[24+rbp]
        adcx    r10,rbx
        adox    r11,r12

DB      0xc4,0x62,0xe3,0xf6,0xa5,0x20,0x00,0x00,0x00
        mov     rax,rdx
        mov     rdx,r8
        adcx    r11,rbx
        adox    r12,r13

        mulx    rdx,rbx,QWORD[((32+8))+rsp]
        mov     rdx,rax
        mov     QWORD[((64+48+8))+rcx*8+rsp],rax

        mulx    r13,rax,QWORD[40+rbp]
        adcx    r12,rax
        adox    r13,r14

        mulx    r14,rax,QWORD[48+rbp]
        adcx    r13,rax
        adox    r14,r15

        mulx    r15,rax,QWORD[56+rbp]
        mov     rdx,rbx
        adcx    r14,rax
        adox    r15,rsi
        adcx    r15,rsi

DB      0x67,0x67,0x67
        inc     rcx
        jnz     NEAR $L$sqrx8x_reduce

        mov     rax,rsi
        cmp     rbp,QWORD[((0+8))+rsp]
        jae     NEAR $L$sqrx8x_no_tail

        mov     rdx,QWORD[((48+8))+rsp]
        add     r8,QWORD[rdi]
        lea     rbp,[64+rbp]
        mov     rcx,-8
        adcx    r9,QWORD[8+rdi]
        adcx    r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        lea     rdi,[64+rdi]
        sbb     rax,rax

        xor     rsi,rsi
        mov     QWORD[((16+8))+rsp],rax
        jmp     NEAR $L$sqrx8x_tail

ALIGN   32
$L$sqrx8x_tail:
        mov     rbx,r8
        mulx    r8,rax,QWORD[rbp]
        adcx    rbx,rax
        adox    r8,r9

        mulx    r9,rax,QWORD[8+rbp]
        adcx    r8,rax
        adox    r9,r10

        mulx    r10,rax,QWORD[16+rbp]
        adcx    r9,rax
        adox    r10,r11

        mulx    r11,rax,QWORD[24+rbp]
        adcx    r10,rax
        adox    r11,r12

DB      0xc4,0x62,0xfb,0xf6,0xa5,0x20,0x00,0x00,0x00
        adcx    r11,rax
        adox    r12,r13

        mulx    r13,rax,QWORD[40+rbp]
        adcx    r12,rax
        adox    r13,r14

        mulx    r14,rax,QWORD[48+rbp]
        adcx    r13,rax
        adox    r14,r15

        mulx    r15,rax,QWORD[56+rbp]
        mov     rdx,QWORD[((72+48+8))+rcx*8+rsp]
        adcx    r14,rax
        adox    r15,rsi
        mov     QWORD[rcx*8+rdi],rbx
        mov     rbx,r8
        adcx    r15,rsi

        inc     rcx
        jnz     NEAR $L$sqrx8x_tail

        cmp     rbp,QWORD[((0+8))+rsp]
        jae     NEAR $L$sqrx8x_tail_done

        sub     rsi,QWORD[((16+8))+rsp]
        mov     rdx,QWORD[((48+8))+rsp]
        lea     rbp,[64+rbp]
        adc     r8,QWORD[rdi]
        adc     r9,QWORD[8+rdi]
        adc     r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        lea     rdi,[64+rdi]
        sbb     rax,rax
        sub     rcx,8

        xor     rsi,rsi
        mov     QWORD[((16+8))+rsp],rax
        jmp     NEAR $L$sqrx8x_tail

ALIGN   32
$L$sqrx8x_tail_done:
        xor     rax,rax
        add     r8,QWORD[((24+8))+rsp]
        adc     r9,0
        adc     r10,0
        adc     r11,0
        adc     r12,0
        adc     r13,0
        adc     r14,0
        adc     r15,0
        adc     rax,0

        sub     rsi,QWORD[((16+8))+rsp]
$L$sqrx8x_no_tail:
        adc     r8,QWORD[rdi]
DB      102,72,15,126,217
        adc     r9,QWORD[8+rdi]
        mov     rsi,QWORD[56+rbp]
DB      102,72,15,126,213
        adc     r10,QWORD[16+rdi]
        adc     r11,QWORD[24+rdi]
        adc     r12,QWORD[32+rdi]
        adc     r13,QWORD[40+rdi]
        adc     r14,QWORD[48+rdi]
        adc     r15,QWORD[56+rdi]
        adc     rax,0

        mov     rbx,QWORD[((32+8))+rsp]
        mov     rdx,QWORD[64+rcx*1+rdi]

        mov     QWORD[rdi],r8
        lea     r8,[64+rdi]
        mov     QWORD[8+rdi],r9
        mov     QWORD[16+rdi],r10
        mov     QWORD[24+rdi],r11
        mov     QWORD[32+rdi],r12
        mov     QWORD[40+rdi],r13
        mov     QWORD[48+rdi],r14
        mov     QWORD[56+rdi],r15

        lea     rdi,[64+rcx*1+rdi]
        cmp     r8,QWORD[((8+8))+rsp]
        jb      NEAR $L$sqrx8x_reduction_loop
        DB      0F3h,0C3h               ;repret


ALIGN   32
__bn_postx4x_internal:

        mov     r12,QWORD[rbp]
        mov     r10,rcx
        mov     r9,rcx
        neg     rax
        sar     rcx,3+2

DB      102,72,15,126,202
DB      102,72,15,126,206
        dec     r12
        mov     r13,QWORD[8+rbp]
        xor     r8,r8
        mov     r14,QWORD[16+rbp]
        mov     r15,QWORD[24+rbp]
        jmp     NEAR $L$sqrx4x_sub_entry

ALIGN   16
$L$sqrx4x_sub:
        mov     r12,QWORD[rbp]
        mov     r13,QWORD[8+rbp]
        mov     r14,QWORD[16+rbp]
        mov     r15,QWORD[24+rbp]
$L$sqrx4x_sub_entry:
        andn    r12,r12,rax
        lea     rbp,[32+rbp]
        andn    r13,r13,rax
        andn    r14,r14,rax
        andn    r15,r15,rax

        neg     r8
        adc     r12,QWORD[rdi]
        adc     r13,QWORD[8+rdi]
        adc     r14,QWORD[16+rdi]
        adc     r15,QWORD[24+rdi]
        mov     QWORD[rdx],r12
        lea     rdi,[32+rdi]
        mov     QWORD[8+rdx],r13
        sbb     r8,r8
        mov     QWORD[16+rdx],r14
        mov     QWORD[24+rdx],r15
        lea     rdx,[32+rdx]

        inc     rcx
        jnz     NEAR $L$sqrx4x_sub

        neg     r9

        DB      0F3h,0C3h               ;repret


global  bn_get_bits5

ALIGN   16
bn_get_bits5:

        lea     r10,[rcx]
        lea     r11,[1+rcx]
        mov     ecx,edx
        shr     edx,4
        and     ecx,15
        lea     eax,[((-8))+rcx]
        cmp     ecx,11
        cmova   r10,r11
        cmova   ecx,eax
        movzx   eax,WORD[rdx*2+r10]
        shr     eax,cl
        and     eax,31
        DB      0F3h,0C3h               ;repret



global  bn_scatter5

ALIGN   16
bn_scatter5:

        cmp     edx,0
        jz      NEAR $L$scatter_epilogue
        lea     r8,[r9*8+r8]
$L$scatter:
        mov     rax,QWORD[rcx]
        lea     rcx,[8+rcx]
        mov     QWORD[r8],rax
        lea     r8,[256+r8]
        sub     edx,1
        jnz     NEAR $L$scatter
$L$scatter_epilogue:
        DB      0F3h,0C3h               ;repret



global  bn_gather5

ALIGN   32
bn_gather5:
$L$SEH_begin_bn_gather5:


DB      0x4c,0x8d,0x14,0x24
DB      0x48,0x81,0xec,0x08,0x01,0x00,0x00
        lea     rax,[$L$inc]
        and     rsp,-16

        movd    xmm5,r9d
        movdqa  xmm0,XMMWORD[rax]
        movdqa  xmm1,XMMWORD[16+rax]
        lea     r11,[128+r8]
        lea     rax,[128+rsp]

        pshufd  xmm5,xmm5,0
        movdqa  xmm4,xmm1
        movdqa  xmm2,xmm1
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  xmm3,xmm4

        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[(-128)+rax],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[(-112)+rax],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[(-96)+rax],xmm2
        movdqa  xmm2,xmm4
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[(-80)+rax],xmm3
        movdqa  xmm3,xmm4

        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[(-64)+rax],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[(-48)+rax],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[(-32)+rax],xmm2
        movdqa  xmm2,xmm4
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[(-16)+rax],xmm3
        movdqa  xmm3,xmm4

        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[rax],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[16+rax],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[32+rax],xmm2
        movdqa  xmm2,xmm4
        paddd   xmm1,xmm0
        pcmpeqd xmm0,xmm5
        movdqa  XMMWORD[48+rax],xmm3
        movdqa  xmm3,xmm4

        paddd   xmm2,xmm1
        pcmpeqd xmm1,xmm5
        movdqa  XMMWORD[64+rax],xmm0
        movdqa  xmm0,xmm4

        paddd   xmm3,xmm2
        pcmpeqd xmm2,xmm5
        movdqa  XMMWORD[80+rax],xmm1
        movdqa  xmm1,xmm4

        paddd   xmm0,xmm3
        pcmpeqd xmm3,xmm5
        movdqa  XMMWORD[96+rax],xmm2
        movdqa  xmm2,xmm4
        movdqa  XMMWORD[112+rax],xmm3
        jmp     NEAR $L$gather

ALIGN   32
$L$gather:
        pxor    xmm4,xmm4
        pxor    xmm5,xmm5
        movdqa  xmm0,XMMWORD[((-128))+r11]
        movdqa  xmm1,XMMWORD[((-112))+r11]
        movdqa  xmm2,XMMWORD[((-96))+r11]
        pand    xmm0,XMMWORD[((-128))+rax]
        movdqa  xmm3,XMMWORD[((-80))+r11]
        pand    xmm1,XMMWORD[((-112))+rax]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[((-96))+rax]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[((-80))+rax]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[((-64))+r11]
        movdqa  xmm1,XMMWORD[((-48))+r11]
        movdqa  xmm2,XMMWORD[((-32))+r11]
        pand    xmm0,XMMWORD[((-64))+rax]
        movdqa  xmm3,XMMWORD[((-16))+r11]
        pand    xmm1,XMMWORD[((-48))+rax]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[((-32))+rax]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[((-16))+rax]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[r11]
        movdqa  xmm1,XMMWORD[16+r11]
        movdqa  xmm2,XMMWORD[32+r11]
        pand    xmm0,XMMWORD[rax]
        movdqa  xmm3,XMMWORD[48+r11]
        pand    xmm1,XMMWORD[16+rax]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[32+rax]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[48+rax]
        por     xmm4,xmm2
        por     xmm5,xmm3
        movdqa  xmm0,XMMWORD[64+r11]
        movdqa  xmm1,XMMWORD[80+r11]
        movdqa  xmm2,XMMWORD[96+r11]
        pand    xmm0,XMMWORD[64+rax]
        movdqa  xmm3,XMMWORD[112+r11]
        pand    xmm1,XMMWORD[80+rax]
        por     xmm4,xmm0
        pand    xmm2,XMMWORD[96+rax]
        por     xmm5,xmm1
        pand    xmm3,XMMWORD[112+rax]
        por     xmm4,xmm2
        por     xmm5,xmm3
        por     xmm4,xmm5
        lea     r11,[256+r11]
        pshufd  xmm0,xmm4,0x4e
        por     xmm0,xmm4
        movq    QWORD[rcx],xmm0
        lea     rcx,[8+rcx]
        sub     edx,1
        jnz     NEAR $L$gather

        lea     rsp,[r10]
        DB      0F3h,0C3h               ;repret
$L$SEH_end_bn_gather5:


section .rdata rdata align=64
ALIGN   64
$L$inc:
        DD      0,0,1,1
        DD      2,2,2,2
DB      77,111,110,116,103,111,109,101,114,121,32,77,117,108,116,105
DB      112,108,105,99,97,116,105,111,110,32,119,105,116,104,32,115
DB      99,97,116,116,101,114,47,103,97,116,104,101,114,32,102,111
DB      114,32,120,56,54,95,54,52,44,32,67,82,89,80,84,79
DB      71,65,77,83,32,98,121,32,60,97,112,112,114,111,64,111
DB      112,101,110,115,115,108,46,111,114,103,62,0
section .text
EXTERN  __imp_RtlVirtualUnwind

ALIGN   16
mul_handler:
        push    rsi
        push    rdi
        push    rbx
        push    rbp
        push    r12
        push    r13
        push    r14
        push    r15
        pushfq
        sub     rsp,64

        mov     rax,QWORD[120+r8]
        mov     rbx,QWORD[248+r8]

        mov     rsi,QWORD[8+r9]
        mov     r11,QWORD[56+r9]

        mov     r10d,DWORD[r11]
        lea     r10,[r10*1+rsi]
        cmp     rbx,r10
        jb      NEAR $L$common_seh_tail

        mov     r10d,DWORD[4+r11]
        lea     r10,[r10*1+rsi]
        cmp     rbx,r10
        jb      NEAR $L$common_pop_regs

        mov     rax,QWORD[152+r8]

        mov     r10d,DWORD[8+r11]
        lea     r10,[r10*1+rsi]
        cmp     rbx,r10
        jae     NEAR $L$common_seh_tail

        lea     r10,[$L$mul_epilogue]
        cmp     rbx,r10
        ja      NEAR $L$body_40

        mov     r10,QWORD[192+r8]
        mov     rax,QWORD[8+r10*8+rax]

        jmp     NEAR $L$common_pop_regs

$L$body_40:
        mov     rax,QWORD[40+rax]
$L$common_pop_regs:
        mov     rbx,QWORD[((-8))+rax]
        mov     rbp,QWORD[((-16))+rax]
        mov     r12,QWORD[((-24))+rax]
        mov     r13,QWORD[((-32))+rax]
        mov     r14,QWORD[((-40))+rax]
        mov     r15,QWORD[((-48))+rax]
        mov     QWORD[144+r8],rbx
        mov     QWORD[160+r8],rbp
        mov     QWORD[216+r8],r12
        mov     QWORD[224+r8],r13
        mov     QWORD[232+r8],r14
        mov     QWORD[240+r8],r15

$L$common_seh_tail:
        mov     rdi,QWORD[8+rax]
        mov     rsi,QWORD[16+rax]
        mov     QWORD[152+r8],rax
        mov     QWORD[168+r8],rsi
        mov     QWORD[176+r8],rdi

        mov     rdi,QWORD[40+r9]
        mov     rsi,r8
        mov     ecx,154
        DD      0xa548f3fc

        mov     rsi,r9
        xor     rcx,rcx
        mov     rdx,QWORD[8+rsi]
        mov     r8,QWORD[rsi]
        mov     r9,QWORD[16+rsi]
        mov     r10,QWORD[40+rsi]
        lea     r11,[56+rsi]
        lea     r12,[24+rsi]
        mov     QWORD[32+rsp],r10
        mov     QWORD[40+rsp],r11
        mov     QWORD[48+rsp],r12
        mov     QWORD[56+rsp],rcx
        call    QWORD[__imp_RtlVirtualUnwind]

        mov     eax,1
        add     rsp,64
        popfq
        pop     r15
        pop     r14
        pop     r13
        pop     r12
        pop     rbp
        pop     rbx
        pop     rdi
        pop     rsi
        DB      0F3h,0C3h               ;repret


section .pdata rdata align=4
ALIGN   4
        DD      $L$SEH_begin_bn_mul_mont_gather5 wrt ..imagebase
        DD      $L$SEH_end_bn_mul_mont_gather5 wrt ..imagebase
        DD      $L$SEH_info_bn_mul_mont_gather5 wrt ..imagebase

        DD      $L$SEH_begin_bn_mul4x_mont_gather5 wrt ..imagebase
        DD      $L$SEH_end_bn_mul4x_mont_gather5 wrt ..imagebase
        DD      $L$SEH_info_bn_mul4x_mont_gather5 wrt ..imagebase

        DD      $L$SEH_begin_bn_power5 wrt ..imagebase
        DD      $L$SEH_end_bn_power5 wrt ..imagebase
        DD      $L$SEH_info_bn_power5 wrt ..imagebase
        DD      $L$SEH_begin_bn_mulx4x_mont_gather5 wrt ..imagebase
        DD      $L$SEH_end_bn_mulx4x_mont_gather5 wrt ..imagebase
        DD      $L$SEH_info_bn_mulx4x_mont_gather5 wrt ..imagebase

        DD      $L$SEH_begin_bn_powerx5 wrt ..imagebase
        DD      $L$SEH_end_bn_powerx5 wrt ..imagebase
        DD      $L$SEH_info_bn_powerx5 wrt ..imagebase
        DD      $L$SEH_begin_bn_gather5 wrt ..imagebase
        DD      $L$SEH_end_bn_gather5 wrt ..imagebase
        DD      $L$SEH_info_bn_gather5 wrt ..imagebase

section .xdata rdata align=8
ALIGN   8
$L$SEH_info_bn_mul_mont_gather5:
DB      9,0,0,0
        DD      mul_handler wrt ..imagebase
        DD      $L$mul_body wrt ..imagebase,$L$mul_body wrt ..imagebase,$L$mul_epilogue wrt ..imagebase
ALIGN   8
$L$SEH_info_bn_mul4x_mont_gather5:
DB      9,0,0,0
        DD      mul_handler wrt ..imagebase
        DD      $L$mul4x_prologue wrt ..imagebase,$L$mul4x_body wrt ..imagebase,$L$mul4x_epilogue wrt ..imagebase
ALIGN   8
$L$SEH_info_bn_power5:
DB      9,0,0,0
        DD      mul_handler wrt ..imagebase
        DD      $L$power5_prologue wrt ..imagebase,$L$power5_body wrt ..imagebase,$L$power5_epilogue wrt ..imagebase
ALIGN   8
$L$SEH_info_bn_mulx4x_mont_gather5:
DB      9,0,0,0
        DD      mul_handler wrt ..imagebase
        DD      $L$mulx4x_prologue wrt ..imagebase,$L$mulx4x_body wrt ..imagebase,$L$mulx4x_epilogue wrt ..imagebase
ALIGN   8
$L$SEH_info_bn_powerx5:
DB      9,0,0,0
        DD      mul_handler wrt ..imagebase
        DD      $L$powerx5_prologue wrt ..imagebase,$L$powerx5_body wrt ..imagebase,$L$powerx5_epilogue wrt ..imagebase
ALIGN   8
$L$SEH_info_bn_gather5:
DB      0x01,0x0b,0x03,0x0a
DB      0x0b,0x01,0x21,0x00
DB      0x04,0xa3,0x00,0x00
ALIGN   8
