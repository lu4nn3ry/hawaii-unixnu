default rel
%define XMMWORD
%define YMMWORD
%define ZMMWORD
section .text code align=64


EXTERN  asm_AES_encrypt
EXTERN  asm_AES_decrypt


ALIGN   64
_bsaes_encrypt8:

        lea     r11,[$L$BS0]

        movdqa  xmm8,XMMWORD[rax]
        lea     rax,[16+rax]
        movdqa  xmm7,XMMWORD[80+r11]
        pxor    xmm15,xmm8
        pxor    xmm0,xmm8
        pxor    xmm1,xmm8
        pxor    xmm2,xmm8
DB      102,68,15,56,0,255
DB      102,15,56,0,199
        pxor    xmm3,xmm8
        pxor    xmm4,xmm8
DB      102,15,56,0,207
DB      102,15,56,0,215
        pxor    xmm5,xmm8
        pxor    xmm6,xmm8
DB      102,15,56,0,223
DB      102,15,56,0,231
DB      102,15,56,0,239
DB      102,15,56,0,247
_bsaes_encrypt8_bitslice:
        movdqa  xmm7,XMMWORD[r11]
        movdqa  xmm8,XMMWORD[16+r11]
        movdqa  xmm9,xmm5
        psrlq   xmm5,1
        movdqa  xmm10,xmm3
        psrlq   xmm3,1
        pxor    xmm5,xmm6
        pxor    xmm3,xmm4
        pand    xmm5,xmm7
        pand    xmm3,xmm7
        pxor    xmm6,xmm5
        psllq   xmm5,1
        pxor    xmm4,xmm3
        psllq   xmm3,1
        pxor    xmm5,xmm9
        pxor    xmm3,xmm10
        movdqa  xmm9,xmm1
        psrlq   xmm1,1
        movdqa  xmm10,xmm15
        psrlq   xmm15,1
        pxor    xmm1,xmm2
        pxor    xmm15,xmm0
        pand    xmm1,xmm7
        pand    xmm15,xmm7
        pxor    xmm2,xmm1
        psllq   xmm1,1
        pxor    xmm0,xmm15
        psllq   xmm15,1
        pxor    xmm1,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm7,XMMWORD[32+r11]
        movdqa  xmm9,xmm4
        psrlq   xmm4,2
        movdqa  xmm10,xmm3
        psrlq   xmm3,2
        pxor    xmm4,xmm6
        pxor    xmm3,xmm5
        pand    xmm4,xmm8
        pand    xmm3,xmm8
        pxor    xmm6,xmm4
        psllq   xmm4,2
        pxor    xmm5,xmm3
        psllq   xmm3,2
        pxor    xmm4,xmm9
        pxor    xmm3,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,2
        movdqa  xmm10,xmm15
        psrlq   xmm15,2
        pxor    xmm0,xmm2
        pxor    xmm15,xmm1
        pand    xmm0,xmm8
        pand    xmm15,xmm8
        pxor    xmm2,xmm0
        psllq   xmm0,2
        pxor    xmm1,xmm15
        psllq   xmm15,2
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm9,xmm2
        psrlq   xmm2,4
        movdqa  xmm10,xmm1
        psrlq   xmm1,4
        pxor    xmm2,xmm6
        pxor    xmm1,xmm5
        pand    xmm2,xmm7
        pand    xmm1,xmm7
        pxor    xmm6,xmm2
        psllq   xmm2,4
        pxor    xmm5,xmm1
        psllq   xmm1,4
        pxor    xmm2,xmm9
        pxor    xmm1,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,4
        movdqa  xmm10,xmm15
        psrlq   xmm15,4
        pxor    xmm0,xmm4
        pxor    xmm15,xmm3
        pand    xmm0,xmm7
        pand    xmm15,xmm7
        pxor    xmm4,xmm0
        psllq   xmm0,4
        pxor    xmm3,xmm15
        psllq   xmm15,4
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        dec     r10d
        jmp     NEAR $L$enc_sbox
ALIGN   16
$L$enc_loop:
        pxor    xmm15,XMMWORD[rax]
        pxor    xmm0,XMMWORD[16+rax]
        pxor    xmm1,XMMWORD[32+rax]
        pxor    xmm2,XMMWORD[48+rax]
DB      102,68,15,56,0,255
DB      102,15,56,0,199
        pxor    xmm3,XMMWORD[64+rax]
        pxor    xmm4,XMMWORD[80+rax]
DB      102,15,56,0,207
DB      102,15,56,0,215
        pxor    xmm5,XMMWORD[96+rax]
        pxor    xmm6,XMMWORD[112+rax]
DB      102,15,56,0,223
DB      102,15,56,0,231
DB      102,15,56,0,239
DB      102,15,56,0,247
        lea     rax,[128+rax]
$L$enc_sbox:
        pxor    xmm4,xmm5
        pxor    xmm1,xmm0
        pxor    xmm2,xmm15
        pxor    xmm5,xmm1
        pxor    xmm4,xmm15

        pxor    xmm5,xmm2
        pxor    xmm2,xmm6
        pxor    xmm6,xmm4
        pxor    xmm2,xmm3
        pxor    xmm3,xmm4
        pxor    xmm2,xmm0

        pxor    xmm1,xmm6
        pxor    xmm0,xmm4
        movdqa  xmm10,xmm6
        movdqa  xmm9,xmm0
        movdqa  xmm8,xmm4
        movdqa  xmm12,xmm1
        movdqa  xmm11,xmm5

        pxor    xmm10,xmm3
        pxor    xmm9,xmm1
        pxor    xmm8,xmm2
        movdqa  xmm13,xmm10
        pxor    xmm12,xmm3
        movdqa  xmm7,xmm9
        pxor    xmm11,xmm15
        movdqa  xmm14,xmm10

        por     xmm9,xmm8
        por     xmm10,xmm11
        pxor    xmm14,xmm7
        pand    xmm13,xmm11
        pxor    xmm11,xmm8
        pand    xmm7,xmm8
        pand    xmm14,xmm11
        movdqa  xmm11,xmm2
        pxor    xmm11,xmm15
        pand    xmm12,xmm11
        pxor    xmm10,xmm12
        pxor    xmm9,xmm12
        movdqa  xmm12,xmm6
        movdqa  xmm11,xmm4
        pxor    xmm12,xmm0
        pxor    xmm11,xmm5
        movdqa  xmm8,xmm12
        pand    xmm12,xmm11
        por     xmm8,xmm11
        pxor    xmm7,xmm12
        pxor    xmm10,xmm14
        pxor    xmm9,xmm13
        pxor    xmm8,xmm14
        movdqa  xmm11,xmm1
        pxor    xmm7,xmm13
        movdqa  xmm12,xmm3
        pxor    xmm8,xmm13
        movdqa  xmm13,xmm0
        pand    xmm11,xmm2
        movdqa  xmm14,xmm6
        pand    xmm12,xmm15
        pand    xmm13,xmm4
        por     xmm14,xmm5
        pxor    xmm10,xmm11
        pxor    xmm9,xmm12
        pxor    xmm8,xmm13
        pxor    xmm7,xmm14





        movdqa  xmm11,xmm10
        pand    xmm10,xmm8
        pxor    xmm11,xmm9

        movdqa  xmm13,xmm7
        movdqa  xmm14,xmm11
        pxor    xmm13,xmm10
        pand    xmm14,xmm13

        movdqa  xmm12,xmm8
        pxor    xmm14,xmm9
        pxor    xmm12,xmm7

        pxor    xmm10,xmm9

        pand    xmm12,xmm10

        movdqa  xmm9,xmm13
        pxor    xmm12,xmm7

        pxor    xmm9,xmm12
        pxor    xmm8,xmm12

        pand    xmm9,xmm7

        pxor    xmm13,xmm9
        pxor    xmm8,xmm9

        pand    xmm13,xmm14

        pxor    xmm13,xmm11
        movdqa  xmm11,xmm5
        movdqa  xmm7,xmm4
        movdqa  xmm9,xmm14
        pxor    xmm9,xmm13
        pand    xmm9,xmm5
        pxor    xmm5,xmm4
        pand    xmm4,xmm14
        pand    xmm5,xmm13
        pxor    xmm5,xmm4
        pxor    xmm4,xmm9
        pxor    xmm11,xmm15
        pxor    xmm7,xmm2
        pxor    xmm14,xmm12
        pxor    xmm13,xmm8
        movdqa  xmm10,xmm14
        movdqa  xmm9,xmm12
        pxor    xmm10,xmm13
        pxor    xmm9,xmm8
        pand    xmm10,xmm11
        pand    xmm9,xmm15
        pxor    xmm11,xmm7
        pxor    xmm15,xmm2
        pand    xmm7,xmm14
        pand    xmm2,xmm12
        pand    xmm11,xmm13
        pand    xmm15,xmm8
        pxor    xmm7,xmm11
        pxor    xmm15,xmm2
        pxor    xmm11,xmm10
        pxor    xmm2,xmm9
        pxor    xmm5,xmm11
        pxor    xmm15,xmm11
        pxor    xmm4,xmm7
        pxor    xmm2,xmm7

        movdqa  xmm11,xmm6
        movdqa  xmm7,xmm0
        pxor    xmm11,xmm3
        pxor    xmm7,xmm1
        movdqa  xmm10,xmm14
        movdqa  xmm9,xmm12
        pxor    xmm10,xmm13
        pxor    xmm9,xmm8
        pand    xmm10,xmm11
        pand    xmm9,xmm3
        pxor    xmm11,xmm7
        pxor    xmm3,xmm1
        pand    xmm7,xmm14
        pand    xmm1,xmm12
        pand    xmm11,xmm13
        pand    xmm3,xmm8
        pxor    xmm7,xmm11
        pxor    xmm3,xmm1
        pxor    xmm11,xmm10
        pxor    xmm1,xmm9
        pxor    xmm14,xmm12
        pxor    xmm13,xmm8
        movdqa  xmm10,xmm14
        pxor    xmm10,xmm13
        pand    xmm10,xmm6
        pxor    xmm6,xmm0
        pand    xmm0,xmm14
        pand    xmm6,xmm13
        pxor    xmm6,xmm0
        pxor    xmm0,xmm10
        pxor    xmm6,xmm11
        pxor    xmm3,xmm11
        pxor    xmm0,xmm7
        pxor    xmm1,xmm7
        pxor    xmm6,xmm15
        pxor    xmm0,xmm5
        pxor    xmm3,xmm6
        pxor    xmm5,xmm15
        pxor    xmm15,xmm0

        pxor    xmm0,xmm4
        pxor    xmm4,xmm1
        pxor    xmm1,xmm2
        pxor    xmm2,xmm4
        pxor    xmm3,xmm4

        pxor    xmm5,xmm2
        dec     r10d
        jl      NEAR $L$enc_done
        pshufd  xmm7,xmm15,0x93
        pshufd  xmm8,xmm0,0x93
        pxor    xmm15,xmm7
        pshufd  xmm9,xmm3,0x93
        pxor    xmm0,xmm8
        pshufd  xmm10,xmm5,0x93
        pxor    xmm3,xmm9
        pshufd  xmm11,xmm2,0x93
        pxor    xmm5,xmm10
        pshufd  xmm12,xmm6,0x93
        pxor    xmm2,xmm11
        pshufd  xmm13,xmm1,0x93
        pxor    xmm6,xmm12
        pshufd  xmm14,xmm4,0x93
        pxor    xmm1,xmm13
        pxor    xmm4,xmm14

        pxor    xmm8,xmm15
        pxor    xmm7,xmm4
        pxor    xmm8,xmm4
        pshufd  xmm15,xmm15,0x4E
        pxor    xmm9,xmm0
        pshufd  xmm0,xmm0,0x4E
        pxor    xmm12,xmm2
        pxor    xmm15,xmm7
        pxor    xmm13,xmm6
        pxor    xmm0,xmm8
        pxor    xmm11,xmm5
        pshufd  xmm7,xmm2,0x4E
        pxor    xmm14,xmm1
        pshufd  xmm8,xmm6,0x4E
        pxor    xmm10,xmm3
        pshufd  xmm2,xmm5,0x4E
        pxor    xmm10,xmm4
        pshufd  xmm6,xmm4,0x4E
        pxor    xmm11,xmm4
        pshufd  xmm5,xmm1,0x4E
        pxor    xmm7,xmm11
        pshufd  xmm1,xmm3,0x4E
        pxor    xmm8,xmm12
        pxor    xmm2,xmm10
        pxor    xmm6,xmm14
        pxor    xmm5,xmm13
        movdqa  xmm3,xmm7
        pxor    xmm1,xmm9
        movdqa  xmm4,xmm8
        movdqa  xmm7,XMMWORD[48+r11]
        jnz     NEAR $L$enc_loop
        movdqa  xmm7,XMMWORD[64+r11]
        jmp     NEAR $L$enc_loop
ALIGN   16
$L$enc_done:
        movdqa  xmm7,XMMWORD[r11]
        movdqa  xmm8,XMMWORD[16+r11]
        movdqa  xmm9,xmm1
        psrlq   xmm1,1
        movdqa  xmm10,xmm2
        psrlq   xmm2,1
        pxor    xmm1,xmm4
        pxor    xmm2,xmm6
        pand    xmm1,xmm7
        pand    xmm2,xmm7
        pxor    xmm4,xmm1
        psllq   xmm1,1
        pxor    xmm6,xmm2
        psllq   xmm2,1
        pxor    xmm1,xmm9
        pxor    xmm2,xmm10
        movdqa  xmm9,xmm3
        psrlq   xmm3,1
        movdqa  xmm10,xmm15
        psrlq   xmm15,1
        pxor    xmm3,xmm5
        pxor    xmm15,xmm0
        pand    xmm3,xmm7
        pand    xmm15,xmm7
        pxor    xmm5,xmm3
        psllq   xmm3,1
        pxor    xmm0,xmm15
        psllq   xmm15,1
        pxor    xmm3,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm7,XMMWORD[32+r11]
        movdqa  xmm9,xmm6
        psrlq   xmm6,2
        movdqa  xmm10,xmm2
        psrlq   xmm2,2
        pxor    xmm6,xmm4
        pxor    xmm2,xmm1
        pand    xmm6,xmm8
        pand    xmm2,xmm8
        pxor    xmm4,xmm6
        psllq   xmm6,2
        pxor    xmm1,xmm2
        psllq   xmm2,2
        pxor    xmm6,xmm9
        pxor    xmm2,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,2
        movdqa  xmm10,xmm15
        psrlq   xmm15,2
        pxor    xmm0,xmm5
        pxor    xmm15,xmm3
        pand    xmm0,xmm8
        pand    xmm15,xmm8
        pxor    xmm5,xmm0
        psllq   xmm0,2
        pxor    xmm3,xmm15
        psllq   xmm15,2
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm9,xmm5
        psrlq   xmm5,4
        movdqa  xmm10,xmm3
        psrlq   xmm3,4
        pxor    xmm5,xmm4
        pxor    xmm3,xmm1
        pand    xmm5,xmm7
        pand    xmm3,xmm7
        pxor    xmm4,xmm5
        psllq   xmm5,4
        pxor    xmm1,xmm3
        psllq   xmm3,4
        pxor    xmm5,xmm9
        pxor    xmm3,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,4
        movdqa  xmm10,xmm15
        psrlq   xmm15,4
        pxor    xmm0,xmm6
        pxor    xmm15,xmm2
        pand    xmm0,xmm7
        pand    xmm15,xmm7
        pxor    xmm6,xmm0
        psllq   xmm0,4
        pxor    xmm2,xmm15
        psllq   xmm15,4
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm7,XMMWORD[rax]
        pxor    xmm3,xmm7
        pxor    xmm5,xmm7
        pxor    xmm2,xmm7
        pxor    xmm6,xmm7
        pxor    xmm1,xmm7
        pxor    xmm4,xmm7
        pxor    xmm15,xmm7
        pxor    xmm0,xmm7
        DB      0F3h,0C3h               ;repret




ALIGN   64
_bsaes_decrypt8:

        lea     r11,[$L$BS0]

        movdqa  xmm8,XMMWORD[rax]
        lea     rax,[16+rax]
        movdqa  xmm7,XMMWORD[((-48))+r11]
        pxor    xmm15,xmm8
        pxor    xmm0,xmm8
        pxor    xmm1,xmm8
        pxor    xmm2,xmm8
DB      102,68,15,56,0,255
DB      102,15,56,0,199
        pxor    xmm3,xmm8
        pxor    xmm4,xmm8
DB      102,15,56,0,207
DB      102,15,56,0,215
        pxor    xmm5,xmm8
        pxor    xmm6,xmm8
DB      102,15,56,0,223
DB      102,15,56,0,231
DB      102,15,56,0,239
DB      102,15,56,0,247
        movdqa  xmm7,XMMWORD[r11]
        movdqa  xmm8,XMMWORD[16+r11]
        movdqa  xmm9,xmm5
        psrlq   xmm5,1
        movdqa  xmm10,xmm3
        psrlq   xmm3,1
        pxor    xmm5,xmm6
        pxor    xmm3,xmm4
        pand    xmm5,xmm7
        pand    xmm3,xmm7
        pxor    xmm6,xmm5
        psllq   xmm5,1
        pxor    xmm4,xmm3
        psllq   xmm3,1
        pxor    xmm5,xmm9
        pxor    xmm3,xmm10
        movdqa  xmm9,xmm1
        psrlq   xmm1,1
        movdqa  xmm10,xmm15
        psrlq   xmm15,1
        pxor    xmm1,xmm2
        pxor    xmm15,xmm0
        pand    xmm1,xmm7
        pand    xmm15,xmm7
        pxor    xmm2,xmm1
        psllq   xmm1,1
        pxor    xmm0,xmm15
        psllq   xmm15,1
        pxor    xmm1,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm7,XMMWORD[32+r11]
        movdqa  xmm9,xmm4
        psrlq   xmm4,2
        movdqa  xmm10,xmm3
        psrlq   xmm3,2
        pxor    xmm4,xmm6
        pxor    xmm3,xmm5
        pand    xmm4,xmm8
        pand    xmm3,xmm8
        pxor    xmm6,xmm4
        psllq   xmm4,2
        pxor    xmm5,xmm3
        psllq   xmm3,2
        pxor    xmm4,xmm9
        pxor    xmm3,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,2
        movdqa  xmm10,xmm15
        psrlq   xmm15,2
        pxor    xmm0,xmm2
        pxor    xmm15,xmm1
        pand    xmm0,xmm8
        pand    xmm15,xmm8
        pxor    xmm2,xmm0
        psllq   xmm0,2
        pxor    xmm1,xmm15
        psllq   xmm15,2
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm9,xmm2
        psrlq   xmm2,4
        movdqa  xmm10,xmm1
        psrlq   xmm1,4
        pxor    xmm2,xmm6
        pxor    xmm1,xmm5
        pand    xmm2,xmm7
        pand    xmm1,xmm7
        pxor    xmm6,xmm2
        psllq   xmm2,4
        pxor    xmm5,xmm1
        psllq   xmm1,4
        pxor    xmm2,xmm9
        pxor    xmm1,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,4
        movdqa  xmm10,xmm15
        psrlq   xmm15,4
        pxor    xmm0,xmm4
        pxor    xmm15,xmm3
        pand    xmm0,xmm7
        pand    xmm15,xmm7
        pxor    xmm4,xmm0
        psllq   xmm0,4
        pxor    xmm3,xmm15
        psllq   xmm15,4
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        dec     r10d
        jmp     NEAR $L$dec_sbox
ALIGN   16
$L$dec_loop:
        pxor    xmm15,XMMWORD[rax]
        pxor    xmm0,XMMWORD[16+rax]
        pxor    xmm1,XMMWORD[32+rax]
        pxor    xmm2,XMMWORD[48+rax]
DB      102,68,15,56,0,255
DB      102,15,56,0,199
        pxor    xmm3,XMMWORD[64+rax]
        pxor    xmm4,XMMWORD[80+rax]
DB      102,15,56,0,207
DB      102,15,56,0,215
        pxor    xmm5,XMMWORD[96+rax]
        pxor    xmm6,XMMWORD[112+rax]
DB      102,15,56,0,223
DB      102,15,56,0,231
DB      102,15,56,0,239
DB      102,15,56,0,247
        lea     rax,[128+rax]
$L$dec_sbox:
        pxor    xmm2,xmm3

        pxor    xmm3,xmm6
        pxor    xmm1,xmm6
        pxor    xmm5,xmm3
        pxor    xmm6,xmm5
        pxor    xmm0,xmm6

        pxor    xmm15,xmm0
        pxor    xmm1,xmm4
        pxor    xmm2,xmm15
        pxor    xmm4,xmm15
        pxor    xmm0,xmm2
        movdqa  xmm10,xmm2
        movdqa  xmm9,xmm6
        movdqa  xmm8,xmm0
        movdqa  xmm12,xmm3
        movdqa  xmm11,xmm4

        pxor    xmm10,xmm15
        pxor    xmm9,xmm3
        pxor    xmm8,xmm5
        movdqa  xmm13,xmm10
        pxor    xmm12,xmm15
        movdqa  xmm7,xmm9
        pxor    xmm11,xmm1
        movdqa  xmm14,xmm10

        por     xmm9,xmm8
        por     xmm10,xmm11
        pxor    xmm14,xmm7
        pand    xmm13,xmm11
        pxor    xmm11,xmm8
        pand    xmm7,xmm8
        pand    xmm14,xmm11
        movdqa  xmm11,xmm5
        pxor    xmm11,xmm1
        pand    xmm12,xmm11
        pxor    xmm10,xmm12
        pxor    xmm9,xmm12
        movdqa  xmm12,xmm2
        movdqa  xmm11,xmm0
        pxor    xmm12,xmm6
        pxor    xmm11,xmm4
        movdqa  xmm8,xmm12
        pand    xmm12,xmm11
        por     xmm8,xmm11
        pxor    xmm7,xmm12
        pxor    xmm10,xmm14
        pxor    xmm9,xmm13
        pxor    xmm8,xmm14
        movdqa  xmm11,xmm3
        pxor    xmm7,xmm13
        movdqa  xmm12,xmm15
        pxor    xmm8,xmm13
        movdqa  xmm13,xmm6
        pand    xmm11,xmm5
        movdqa  xmm14,xmm2
        pand    xmm12,xmm1
        pand    xmm13,xmm0
        por     xmm14,xmm4
        pxor    xmm10,xmm11
        pxor    xmm9,xmm12
        pxor    xmm8,xmm13
        pxor    xmm7,xmm14





        movdqa  xmm11,xmm10
        pand    xmm10,xmm8
        pxor    xmm11,xmm9

        movdqa  xmm13,xmm7
        movdqa  xmm14,xmm11
        pxor    xmm13,xmm10
        pand    xmm14,xmm13

        movdqa  xmm12,xmm8
        pxor    xmm14,xmm9
        pxor    xmm12,xmm7

        pxor    xmm10,xmm9

        pand    xmm12,xmm10

        movdqa  xmm9,xmm13
        pxor    xmm12,xmm7

        pxor    xmm9,xmm12
        pxor    xmm8,xmm12

        pand    xmm9,xmm7

        pxor    xmm13,xmm9
        pxor    xmm8,xmm9

        pand    xmm13,xmm14

        pxor    xmm13,xmm11
        movdqa  xmm11,xmm4
        movdqa  xmm7,xmm0
        movdqa  xmm9,xmm14
        pxor    xmm9,xmm13
        pand    xmm9,xmm4
        pxor    xmm4,xmm0
        pand    xmm0,xmm14
        pand    xmm4,xmm13
        pxor    xmm4,xmm0
        pxor    xmm0,xmm9
        pxor    xmm11,xmm1
        pxor    xmm7,xmm5
        pxor    xmm14,xmm12
        pxor    xmm13,xmm8
        movdqa  xmm10,xmm14
        movdqa  xmm9,xmm12
        pxor    xmm10,xmm13
        pxor    xmm9,xmm8
        pand    xmm10,xmm11
        pand    xmm9,xmm1
        pxor    xmm11,xmm7
        pxor    xmm1,xmm5
        pand    xmm7,xmm14
        pand    xmm5,xmm12
        pand    xmm11,xmm13
        pand    xmm1,xmm8
        pxor    xmm7,xmm11
        pxor    xmm1,xmm5
        pxor    xmm11,xmm10
        pxor    xmm5,xmm9
        pxor    xmm4,xmm11
        pxor    xmm1,xmm11
        pxor    xmm0,xmm7
        pxor    xmm5,xmm7

        movdqa  xmm11,xmm2
        movdqa  xmm7,xmm6
        pxor    xmm11,xmm15
        pxor    xmm7,xmm3
        movdqa  xmm10,xmm14
        movdqa  xmm9,xmm12
        pxor    xmm10,xmm13
        pxor    xmm9,xmm8
        pand    xmm10,xmm11
        pand    xmm9,xmm15
        pxor    xmm11,xmm7
        pxor    xmm15,xmm3
        pand    xmm7,xmm14
        pand    xmm3,xmm12
        pand    xmm11,xmm13
        pand    xmm15,xmm8
        pxor    xmm7,xmm11
        pxor    xmm15,xmm3
        pxor    xmm11,xmm10
        pxor    xmm3,xmm9
        pxor    xmm14,xmm12
        pxor    xmm13,xmm8
        movdqa  xmm10,xmm14
        pxor    xmm10,xmm13
        pand    xmm10,xmm2
        pxor    xmm2,xmm6
        pand    xmm6,xmm14
        pand    xmm2,xmm13
        pxor    xmm2,xmm6
        pxor    xmm6,xmm10
        pxor    xmm2,xmm11
        pxor    xmm15,xmm11
        pxor    xmm6,xmm7
        pxor    xmm3,xmm7
        pxor    xmm0,xmm6
        pxor    xmm5,xmm4

        pxor    xmm3,xmm0
        pxor    xmm1,xmm6
        pxor    xmm4,xmm6
        pxor    xmm3,xmm1
        pxor    xmm6,xmm15
        pxor    xmm3,xmm4
        pxor    xmm2,xmm5
        pxor    xmm5,xmm0
        pxor    xmm2,xmm3

        pxor    xmm3,xmm15
        pxor    xmm6,xmm2
        dec     r10d
        jl      NEAR $L$dec_done

        pshufd  xmm7,xmm15,0x4E
        pshufd  xmm13,xmm2,0x4E
        pxor    xmm7,xmm15
        pshufd  xmm14,xmm4,0x4E
        pxor    xmm13,xmm2
        pshufd  xmm8,xmm0,0x4E
        pxor    xmm14,xmm4
        pshufd  xmm9,xmm5,0x4E
        pxor    xmm8,xmm0
        pshufd  xmm10,xmm3,0x4E
        pxor    xmm9,xmm5
        pxor    xmm15,xmm13
        pxor    xmm0,xmm13
        pshufd  xmm11,xmm1,0x4E
        pxor    xmm10,xmm3
        pxor    xmm5,xmm7
        pxor    xmm3,xmm8
        pshufd  xmm12,xmm6,0x4E
        pxor    xmm11,xmm1
        pxor    xmm0,xmm14
        pxor    xmm1,xmm9
        pxor    xmm12,xmm6

        pxor    xmm5,xmm14
        pxor    xmm3,xmm13
        pxor    xmm1,xmm13
        pxor    xmm6,xmm10
        pxor    xmm2,xmm11
        pxor    xmm1,xmm14
        pxor    xmm6,xmm14
        pxor    xmm4,xmm12
        pshufd  xmm7,xmm15,0x93
        pshufd  xmm8,xmm0,0x93
        pxor    xmm15,xmm7
        pshufd  xmm9,xmm5,0x93
        pxor    xmm0,xmm8
        pshufd  xmm10,xmm3,0x93
        pxor    xmm5,xmm9
        pshufd  xmm11,xmm1,0x93
        pxor    xmm3,xmm10
        pshufd  xmm12,xmm6,0x93
        pxor    xmm1,xmm11
        pshufd  xmm13,xmm2,0x93
        pxor    xmm6,xmm12
        pshufd  xmm14,xmm4,0x93
        pxor    xmm2,xmm13
        pxor    xmm4,xmm14

        pxor    xmm8,xmm15
        pxor    xmm7,xmm4
        pxor    xmm8,xmm4
        pshufd  xmm15,xmm15,0x4E
        pxor    xmm9,xmm0
        pshufd  xmm0,xmm0,0x4E
        pxor    xmm12,xmm1
        pxor    xmm15,xmm7
        pxor    xmm13,xmm6
        pxor    xmm0,xmm8
        pxor    xmm11,xmm3
        pshufd  xmm7,xmm1,0x4E
        pxor    xmm14,xmm2
        pshufd  xmm8,xmm6,0x4E
        pxor    xmm10,xmm5
        pshufd  xmm1,xmm3,0x4E
        pxor    xmm10,xmm4
        pshufd  xmm6,xmm4,0x4E
        pxor    xmm11,xmm4
        pshufd  xmm3,xmm2,0x4E
        pxor    xmm7,xmm11
        pshufd  xmm2,xmm5,0x4E
        pxor    xmm8,xmm12
        pxor    xmm10,xmm1
        pxor    xmm6,xmm14
        pxor    xmm13,xmm3
        movdqa  xmm3,xmm7
        pxor    xmm2,xmm9
        movdqa  xmm5,xmm13
        movdqa  xmm4,xmm8
        movdqa  xmm1,xmm2
        movdqa  xmm2,xmm10
        movdqa  xmm7,XMMWORD[((-16))+r11]
        jnz     NEAR $L$dec_loop
        movdqa  xmm7,XMMWORD[((-32))+r11]
        jmp     NEAR $L$dec_loop
ALIGN   16
$L$dec_done:
        movdqa  xmm7,XMMWORD[r11]
        movdqa  xmm8,XMMWORD[16+r11]
        movdqa  xmm9,xmm2
        psrlq   xmm2,1
        movdqa  xmm10,xmm1
        psrlq   xmm1,1
        pxor    xmm2,xmm4
        pxor    xmm1,xmm6
        pand    xmm2,xmm7
        pand    xmm1,xmm7
        pxor    xmm4,xmm2
        psllq   xmm2,1
        pxor    xmm6,xmm1
        psllq   xmm1,1
        pxor    xmm2,xmm9
        pxor    xmm1,xmm10
        movdqa  xmm9,xmm5
        psrlq   xmm5,1
        movdqa  xmm10,xmm15
        psrlq   xmm15,1
        pxor    xmm5,xmm3
        pxor    xmm15,xmm0
        pand    xmm5,xmm7
        pand    xmm15,xmm7
        pxor    xmm3,xmm5
        psllq   xmm5,1
        pxor    xmm0,xmm15
        psllq   xmm15,1
        pxor    xmm5,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm7,XMMWORD[32+r11]
        movdqa  xmm9,xmm6
        psrlq   xmm6,2
        movdqa  xmm10,xmm1
        psrlq   xmm1,2
        pxor    xmm6,xmm4
        pxor    xmm1,xmm2
        pand    xmm6,xmm8
        pand    xmm1,xmm8
        pxor    xmm4,xmm6
        psllq   xmm6,2
        pxor    xmm2,xmm1
        psllq   xmm1,2
        pxor    xmm6,xmm9
        pxor    xmm1,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,2
        movdqa  xmm10,xmm15
        psrlq   xmm15,2
        pxor    xmm0,xmm3
        pxor    xmm15,xmm5
        pand    xmm0,xmm8
        pand    xmm15,xmm8
        pxor    xmm3,xmm0
        psllq   xmm0,2
        pxor    xmm5,xmm15
        psllq   xmm15,2
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm9,xmm3
        psrlq   xmm3,4
        movdqa  xmm10,xmm5
        psrlq   xmm5,4
        pxor    xmm3,xmm4
        pxor    xmm5,xmm2
        pand    xmm3,xmm7
        pand    xmm5,xmm7
        pxor    xmm4,xmm3
        psllq   xmm3,4
        pxor    xmm2,xmm5
        psllq   xmm5,4
        pxor    xmm3,xmm9
        pxor    xmm5,xmm10
        movdqa  xmm9,xmm0
        psrlq   xmm0,4
        movdqa  xmm10,xmm15
        psrlq   xmm15,4
        pxor    xmm0,xmm6
        pxor    xmm15,xmm1
        pand    xmm0,xmm7
        pand    xmm15,xmm7
        pxor    xmm6,xmm0
        psllq   xmm0,4
        pxor    xmm1,xmm15
        psllq   xmm15,4
        pxor    xmm0,xmm9
        pxor    xmm15,xmm10
        movdqa  xmm7,XMMWORD[rax]
        pxor    xmm5,xmm7
        pxor    xmm3,xmm7
        pxor    xmm1,xmm7
        pxor    xmm6,xmm7
        pxor    xmm2,xmm7
        pxor    xmm4,xmm7
        pxor    xmm15,xmm7
        pxor    xmm0,xmm7
        DB      0F3h,0C3h               ;repret



ALIGN   16
_bsaes_key_convert:

        lea     r11,[$L$masks]
        movdqu  xmm7,XMMWORD[rcx]
        lea     rcx,[16+rcx]
        movdqa  xmm0,XMMWORD[r11]
        movdqa  xmm1,XMMWORD[16+r11]
        movdqa  xmm2,XMMWORD[32+r11]
        movdqa  xmm3,XMMWORD[48+r11]
        movdqa  xmm4,XMMWORD[64+r11]
        pcmpeqd xmm5,xmm5

        movdqu  xmm6,XMMWORD[rcx]
        movdqa  XMMWORD[rax],xmm7
        lea     rax,[16+rax]
        dec     r10d
        jmp     NEAR $L$key_loop
ALIGN   16
$L$key_loop:
DB      102,15,56,0,244

        movdqa  xmm8,xmm0
        movdqa  xmm9,xmm1

        pand    xmm8,xmm6
        pand    xmm9,xmm6
        movdqa  xmm10,xmm2
        pcmpeqb xmm8,xmm0
        psllq   xmm0,4
        movdqa  xmm11,xmm3
        pcmpeqb xmm9,xmm1
        psllq   xmm1,4

        pand    xmm10,xmm6
        pand    xmm11,xmm6
        movdqa  xmm12,xmm0
        pcmpeqb xmm10,xmm2
        psllq   xmm2,4
        movdqa  xmm13,xmm1
        pcmpeqb xmm11,xmm3
        psllq   xmm3,4

        movdqa  xmm14,xmm2
        movdqa  xmm15,xmm3
        pxor    xmm8,xmm5
        pxor    xmm9,xmm5

        pand    xmm12,xmm6
        pand    xmm13,xmm6
        movdqa  XMMWORD[rax],xmm8
        pcmpeqb xmm12,xmm0
        psrlq   xmm0,4
        movdqa  XMMWORD[16+rax],xmm9
        pcmpeqb xmm13,xmm1
        psrlq   xmm1,4
        lea     rcx,[16+rcx]

        pand    xmm14,xmm6
        pand    xmm15,xmm6
        movdqa  XMMWORD[32+rax],xmm10
        pcmpeqb xmm14,xmm2
        psrlq   xmm2,4
        movdqa  XMMWORD[48+rax],xmm11
        pcmpeqb xmm15,xmm3
        psrlq   xmm3,4
        movdqu  xmm6,XMMWORD[rcx]

        pxor    xmm13,xmm5
        pxor    xmm14,xmm5
        movdqa  XMMWORD[64+rax],xmm12
        movdqa  XMMWORD[80+rax],xmm13
        movdqa  XMMWORD[96+rax],xmm14
        movdqa  XMMWORD[112+rax],xmm15
        lea     rax,[128+rax]
        dec     r10d
        jnz     NEAR $L$key_loop

        movdqa  xmm7,XMMWORD[80+r11]

        DB      0F3h,0C3h               ;repret


EXTERN  asm_AES_cbc_encrypt
global  ossl_bsaes_cbc_encrypt

ALIGN   16
ossl_bsaes_cbc_encrypt:

DB      243,15,30,250
        mov     r11d,DWORD[48+rsp]
        cmp     r11d,0
        jne     NEAR asm_AES_cbc_encrypt
        cmp     r8,128
        jb      NEAR asm_AES_cbc_encrypt

        mov     rax,rsp
$L$cbc_dec_prologue:
        push    rbp

        push    rbx

        push    r12

        push    r13

        push    r14

        push    r15

        lea     rsp,[((-72))+rsp]

        mov     r10,QWORD[160+rsp]
        lea     rsp,[((-160))+rsp]
        movaps  XMMWORD[64+rsp],xmm6
        movaps  XMMWORD[80+rsp],xmm7
        movaps  XMMWORD[96+rsp],xmm8
        movaps  XMMWORD[112+rsp],xmm9
        movaps  XMMWORD[128+rsp],xmm10
        movaps  XMMWORD[144+rsp],xmm11
        movaps  XMMWORD[160+rsp],xmm12
        movaps  XMMWORD[176+rsp],xmm13
        movaps  XMMWORD[192+rsp],xmm14
        movaps  XMMWORD[208+rsp],xmm15
$L$cbc_dec_body:
        mov     rbp,rsp

        mov     eax,DWORD[240+r9]
        mov     r12,rcx
        mov     r13,rdx
        mov     r14,r8
        mov     r15,r9
        mov     rbx,r10
        shr     r14,4

        mov     edx,eax
        shl     rax,7
        sub     rax,96
        sub     rsp,rax

        mov     rax,rsp
        mov     rcx,r15
        mov     r10d,edx
        call    _bsaes_key_convert
        pxor    xmm7,XMMWORD[rsp]
        movdqa  XMMWORD[rax],xmm6
        movdqa  XMMWORD[rsp],xmm7

        movdqu  xmm14,XMMWORD[rbx]
        sub     r14,8
$L$cbc_dec_loop:
        movdqu  xmm15,XMMWORD[r12]
        movdqu  xmm0,XMMWORD[16+r12]
        movdqu  xmm1,XMMWORD[32+r12]
        movdqu  xmm2,XMMWORD[48+r12]
        movdqu  xmm3,XMMWORD[64+r12]
        movdqu  xmm4,XMMWORD[80+r12]
        mov     rax,rsp
        movdqu  xmm5,XMMWORD[96+r12]
        mov     r10d,edx
        movdqu  xmm6,XMMWORD[112+r12]
        movdqa  XMMWORD[32+rbp],xmm14

        call    _bsaes_decrypt8

        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm5,xmm8
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm3,xmm9
        movdqu  xmm11,XMMWORD[64+r12]
        pxor    xmm1,xmm10
        movdqu  xmm12,XMMWORD[80+r12]
        pxor    xmm6,xmm11
        movdqu  xmm13,XMMWORD[96+r12]
        pxor    xmm2,xmm12
        movdqu  xmm14,XMMWORD[112+r12]
        pxor    xmm4,xmm13
        movdqu  XMMWORD[r13],xmm15
        lea     r12,[128+r12]
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm5
        movdqu  XMMWORD[48+r13],xmm3
        movdqu  XMMWORD[64+r13],xmm1
        movdqu  XMMWORD[80+r13],xmm6
        movdqu  XMMWORD[96+r13],xmm2
        movdqu  XMMWORD[112+r13],xmm4
        lea     r13,[128+r13]
        sub     r14,8
        jnc     NEAR $L$cbc_dec_loop

        add     r14,8
        jz      NEAR $L$cbc_dec_done

        movdqu  xmm15,XMMWORD[r12]
        mov     rax,rsp
        mov     r10d,edx
        cmp     r14,2
        jb      NEAR $L$cbc_dec_one
        movdqu  xmm0,XMMWORD[16+r12]
        je      NEAR $L$cbc_dec_two
        movdqu  xmm1,XMMWORD[32+r12]
        cmp     r14,4
        jb      NEAR $L$cbc_dec_three
        movdqu  xmm2,XMMWORD[48+r12]
        je      NEAR $L$cbc_dec_four
        movdqu  xmm3,XMMWORD[64+r12]
        cmp     r14,6
        jb      NEAR $L$cbc_dec_five
        movdqu  xmm4,XMMWORD[80+r12]
        je      NEAR $L$cbc_dec_six
        movdqu  xmm5,XMMWORD[96+r12]
        movdqa  XMMWORD[32+rbp],xmm14
        call    _bsaes_decrypt8
        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm5,xmm8
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm3,xmm9
        movdqu  xmm11,XMMWORD[64+r12]
        pxor    xmm1,xmm10
        movdqu  xmm12,XMMWORD[80+r12]
        pxor    xmm6,xmm11
        movdqu  xmm14,XMMWORD[96+r12]
        pxor    xmm2,xmm12
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm5
        movdqu  XMMWORD[48+r13],xmm3
        movdqu  XMMWORD[64+r13],xmm1
        movdqu  XMMWORD[80+r13],xmm6
        movdqu  XMMWORD[96+r13],xmm2
        jmp     NEAR $L$cbc_dec_done
ALIGN   16
$L$cbc_dec_six:
        movdqa  XMMWORD[32+rbp],xmm14
        call    _bsaes_decrypt8
        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm5,xmm8
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm3,xmm9
        movdqu  xmm11,XMMWORD[64+r12]
        pxor    xmm1,xmm10
        movdqu  xmm14,XMMWORD[80+r12]
        pxor    xmm6,xmm11
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm5
        movdqu  XMMWORD[48+r13],xmm3
        movdqu  XMMWORD[64+r13],xmm1
        movdqu  XMMWORD[80+r13],xmm6
        jmp     NEAR $L$cbc_dec_done
ALIGN   16
$L$cbc_dec_five:
        movdqa  XMMWORD[32+rbp],xmm14
        call    _bsaes_decrypt8
        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm5,xmm8
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm3,xmm9
        movdqu  xmm14,XMMWORD[64+r12]
        pxor    xmm1,xmm10
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm5
        movdqu  XMMWORD[48+r13],xmm3
        movdqu  XMMWORD[64+r13],xmm1
        jmp     NEAR $L$cbc_dec_done
ALIGN   16
$L$cbc_dec_four:
        movdqa  XMMWORD[32+rbp],xmm14
        call    _bsaes_decrypt8
        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm5,xmm8
        movdqu  xmm14,XMMWORD[48+r12]
        pxor    xmm3,xmm9
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm5
        movdqu  XMMWORD[48+r13],xmm3
        jmp     NEAR $L$cbc_dec_done
ALIGN   16
$L$cbc_dec_three:
        movdqa  XMMWORD[32+rbp],xmm14
        call    _bsaes_decrypt8
        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  xmm14,XMMWORD[32+r12]
        pxor    xmm5,xmm8
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm5
        jmp     NEAR $L$cbc_dec_done
ALIGN   16
$L$cbc_dec_two:
        movdqa  XMMWORD[32+rbp],xmm14
        call    _bsaes_decrypt8
        pxor    xmm15,XMMWORD[32+rbp]
        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm14,XMMWORD[16+r12]
        pxor    xmm0,xmm7
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        jmp     NEAR $L$cbc_dec_done
ALIGN   16
$L$cbc_dec_one:
        lea     rcx,[r12]
        lea     rdx,[32+rbp]
        lea     r8,[r15]
        call    asm_AES_decrypt
        pxor    xmm14,XMMWORD[32+rbp]
        movdqu  XMMWORD[r13],xmm14
        movdqa  xmm14,xmm15

$L$cbc_dec_done:
        movdqu  XMMWORD[rbx],xmm14
        lea     rax,[rsp]
        pxor    xmm0,xmm0
$L$cbc_dec_bzero:
        movdqa  XMMWORD[rax],xmm0
        movdqa  XMMWORD[16+rax],xmm0
        lea     rax,[32+rax]
        cmp     rbp,rax
        ja      NEAR $L$cbc_dec_bzero

        lea     rax,[120+rbp]

        movaps  xmm6,XMMWORD[64+rbp]
        movaps  xmm7,XMMWORD[80+rbp]
        movaps  xmm8,XMMWORD[96+rbp]
        movaps  xmm9,XMMWORD[112+rbp]
        movaps  xmm10,XMMWORD[128+rbp]
        movaps  xmm11,XMMWORD[144+rbp]
        movaps  xmm12,XMMWORD[160+rbp]
        movaps  xmm13,XMMWORD[176+rbp]
        movaps  xmm14,XMMWORD[192+rbp]
        movaps  xmm15,XMMWORD[208+rbp]
        lea     rax,[160+rax]
$L$cbc_dec_tail:
        mov     r15,QWORD[((-48))+rax]

        mov     r14,QWORD[((-40))+rax]

        mov     r13,QWORD[((-32))+rax]

        mov     r12,QWORD[((-24))+rax]

        mov     rbx,QWORD[((-16))+rax]

        mov     rbp,QWORD[((-8))+rax]

        lea     rsp,[rax]

$L$cbc_dec_epilogue:
        DB      0F3h,0C3h               ;repret



global  ossl_bsaes_ctr32_encrypt_blocks

ALIGN   16
ossl_bsaes_ctr32_encrypt_blocks:

DB      243,15,30,250
        mov     rax,rsp
$L$ctr_enc_prologue:
        push    rbp

        push    rbx

        push    r12

        push    r13

        push    r14

        push    r15

        lea     rsp,[((-72))+rsp]

        mov     r10,QWORD[160+rsp]
        lea     rsp,[((-160))+rsp]
        movaps  XMMWORD[64+rsp],xmm6
        movaps  XMMWORD[80+rsp],xmm7
        movaps  XMMWORD[96+rsp],xmm8
        movaps  XMMWORD[112+rsp],xmm9
        movaps  XMMWORD[128+rsp],xmm10
        movaps  XMMWORD[144+rsp],xmm11
        movaps  XMMWORD[160+rsp],xmm12
        movaps  XMMWORD[176+rsp],xmm13
        movaps  XMMWORD[192+rsp],xmm14
        movaps  XMMWORD[208+rsp],xmm15
$L$ctr_enc_body:
        mov     rbp,rsp

        movdqu  xmm0,XMMWORD[r10]
        mov     eax,DWORD[240+r9]
        mov     r12,rcx
        mov     r13,rdx
        mov     r14,r8
        mov     r15,r9
        movdqa  XMMWORD[32+rbp],xmm0
        cmp     r8,8
        jb      NEAR $L$ctr_enc_short

        mov     ebx,eax
        shl     rax,7
        sub     rax,96
        sub     rsp,rax

        mov     rax,rsp
        mov     rcx,r15
        mov     r10d,ebx
        call    _bsaes_key_convert
        pxor    xmm7,xmm6
        movdqa  XMMWORD[rax],xmm7

        movdqa  xmm8,XMMWORD[rsp]
        lea     r11,[$L$ADD1]
        movdqa  xmm15,XMMWORD[32+rbp]
        movdqa  xmm7,XMMWORD[((-32))+r11]
DB      102,68,15,56,0,199
DB      102,68,15,56,0,255
        movdqa  XMMWORD[rsp],xmm8
        jmp     NEAR $L$ctr_enc_loop
ALIGN   16
$L$ctr_enc_loop:
        movdqa  XMMWORD[32+rbp],xmm15
        movdqa  xmm0,xmm15
        movdqa  xmm1,xmm15
        paddd   xmm0,XMMWORD[r11]
        movdqa  xmm2,xmm15
        paddd   xmm1,XMMWORD[16+r11]
        movdqa  xmm3,xmm15
        paddd   xmm2,XMMWORD[32+r11]
        movdqa  xmm4,xmm15
        paddd   xmm3,XMMWORD[48+r11]
        movdqa  xmm5,xmm15
        paddd   xmm4,XMMWORD[64+r11]
        movdqa  xmm6,xmm15
        paddd   xmm5,XMMWORD[80+r11]
        paddd   xmm6,XMMWORD[96+r11]



        movdqa  xmm8,XMMWORD[rsp]
        lea     rax,[16+rsp]
        movdqa  xmm7,XMMWORD[((-16))+r11]
        pxor    xmm15,xmm8
        pxor    xmm0,xmm8
        pxor    xmm1,xmm8
        pxor    xmm2,xmm8
DB      102,68,15,56,0,255
DB      102,15,56,0,199
        pxor    xmm3,xmm8
        pxor    xmm4,xmm8
DB      102,15,56,0,207
DB      102,15,56,0,215
        pxor    xmm5,xmm8
        pxor    xmm6,xmm8
DB      102,15,56,0,223
DB      102,15,56,0,231
DB      102,15,56,0,239
DB      102,15,56,0,247
        lea     r11,[$L$BS0]
        mov     r10d,ebx

        call    _bsaes_encrypt8_bitslice

        sub     r14,8
        jc      NEAR $L$ctr_enc_loop_done

        movdqu  xmm7,XMMWORD[r12]
        movdqu  xmm8,XMMWORD[16+r12]
        movdqu  xmm9,XMMWORD[32+r12]
        movdqu  xmm10,XMMWORD[48+r12]
        movdqu  xmm11,XMMWORD[64+r12]
        movdqu  xmm12,XMMWORD[80+r12]
        movdqu  xmm13,XMMWORD[96+r12]
        movdqu  xmm14,XMMWORD[112+r12]
        lea     r12,[128+r12]
        pxor    xmm7,xmm15
        movdqa  xmm15,XMMWORD[32+rbp]
        pxor    xmm0,xmm8
        movdqu  XMMWORD[r13],xmm7
        pxor    xmm3,xmm9
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm5,xmm10
        movdqu  XMMWORD[32+r13],xmm3
        pxor    xmm2,xmm11
        movdqu  XMMWORD[48+r13],xmm5
        pxor    xmm6,xmm12
        movdqu  XMMWORD[64+r13],xmm2
        pxor    xmm1,xmm13
        movdqu  XMMWORD[80+r13],xmm6
        pxor    xmm4,xmm14
        movdqu  XMMWORD[96+r13],xmm1
        lea     r11,[$L$ADD1]
        movdqu  XMMWORD[112+r13],xmm4
        lea     r13,[128+r13]
        paddd   xmm15,XMMWORD[112+r11]
        jnz     NEAR $L$ctr_enc_loop

        jmp     NEAR $L$ctr_enc_done
ALIGN   16
$L$ctr_enc_loop_done:
        add     r14,8
        movdqu  xmm7,XMMWORD[r12]
        pxor    xmm15,xmm7
        movdqu  XMMWORD[r13],xmm15
        cmp     r14,2
        jb      NEAR $L$ctr_enc_done
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm0,xmm8
        movdqu  XMMWORD[16+r13],xmm0
        je      NEAR $L$ctr_enc_done
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm3,xmm9
        movdqu  XMMWORD[32+r13],xmm3
        cmp     r14,4
        jb      NEAR $L$ctr_enc_done
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm5,xmm10
        movdqu  XMMWORD[48+r13],xmm5
        je      NEAR $L$ctr_enc_done
        movdqu  xmm11,XMMWORD[64+r12]
        pxor    xmm2,xmm11
        movdqu  XMMWORD[64+r13],xmm2
        cmp     r14,6
        jb      NEAR $L$ctr_enc_done
        movdqu  xmm12,XMMWORD[80+r12]
        pxor    xmm6,xmm12
        movdqu  XMMWORD[80+r13],xmm6
        je      NEAR $L$ctr_enc_done
        movdqu  xmm13,XMMWORD[96+r12]
        pxor    xmm1,xmm13
        movdqu  XMMWORD[96+r13],xmm1
        jmp     NEAR $L$ctr_enc_done

ALIGN   16
$L$ctr_enc_short:
        lea     rcx,[32+rbp]
        lea     rdx,[48+rbp]
        lea     r8,[r15]
        call    asm_AES_encrypt
        movdqu  xmm0,XMMWORD[r12]
        lea     r12,[16+r12]
        mov     eax,DWORD[44+rbp]
        bswap   eax
        pxor    xmm0,XMMWORD[48+rbp]
        inc     eax
        movdqu  XMMWORD[r13],xmm0
        bswap   eax
        lea     r13,[16+r13]
        mov     DWORD[44+rsp],eax
        dec     r14
        jnz     NEAR $L$ctr_enc_short

$L$ctr_enc_done:
        lea     rax,[rsp]
        pxor    xmm0,xmm0
$L$ctr_enc_bzero:
        movdqa  XMMWORD[rax],xmm0
        movdqa  XMMWORD[16+rax],xmm0
        lea     rax,[32+rax]
        cmp     rbp,rax
        ja      NEAR $L$ctr_enc_bzero

        lea     rax,[120+rbp]

        movaps  xmm6,XMMWORD[64+rbp]
        movaps  xmm7,XMMWORD[80+rbp]
        movaps  xmm8,XMMWORD[96+rbp]
        movaps  xmm9,XMMWORD[112+rbp]
        movaps  xmm10,XMMWORD[128+rbp]
        movaps  xmm11,XMMWORD[144+rbp]
        movaps  xmm12,XMMWORD[160+rbp]
        movaps  xmm13,XMMWORD[176+rbp]
        movaps  xmm14,XMMWORD[192+rbp]
        movaps  xmm15,XMMWORD[208+rbp]
        lea     rax,[160+rax]
$L$ctr_enc_tail:
        mov     r15,QWORD[((-48))+rax]

        mov     r14,QWORD[((-40))+rax]

        mov     r13,QWORD[((-32))+rax]

        mov     r12,QWORD[((-24))+rax]

        mov     rbx,QWORD[((-16))+rax]

        mov     rbp,QWORD[((-8))+rax]

        lea     rsp,[rax]

$L$ctr_enc_epilogue:
        DB      0F3h,0C3h               ;repret


global  ossl_bsaes_xts_encrypt

ALIGN   16
ossl_bsaes_xts_encrypt:

DB      243,15,30,250
        mov     rax,rsp
$L$xts_enc_prologue:
        push    rbp

        push    rbx

        push    r12

        push    r13

        push    r14

        push    r15

        lea     rsp,[((-72))+rsp]

        mov     r10,QWORD[160+rsp]
        mov     r11,QWORD[168+rsp]
        lea     rsp,[((-160))+rsp]
        movaps  XMMWORD[64+rsp],xmm6
        movaps  XMMWORD[80+rsp],xmm7
        movaps  XMMWORD[96+rsp],xmm8
        movaps  XMMWORD[112+rsp],xmm9
        movaps  XMMWORD[128+rsp],xmm10
        movaps  XMMWORD[144+rsp],xmm11
        movaps  XMMWORD[160+rsp],xmm12
        movaps  XMMWORD[176+rsp],xmm13
        movaps  XMMWORD[192+rsp],xmm14
        movaps  XMMWORD[208+rsp],xmm15
$L$xts_enc_body:
        mov     rbp,rsp

        mov     r12,rcx
        mov     r13,rdx
        mov     r14,r8
        mov     r15,r9

        lea     rcx,[r11]
        lea     rdx,[32+rbp]
        lea     r8,[r10]
        call    asm_AES_encrypt

        mov     eax,DWORD[240+r15]
        mov     rbx,r14

        mov     edx,eax
        shl     rax,7
        sub     rax,96
        sub     rsp,rax

        mov     rax,rsp
        mov     rcx,r15
        mov     r10d,edx
        call    _bsaes_key_convert
        pxor    xmm7,xmm6
        movdqa  XMMWORD[rax],xmm7

        and     r14,-16
        sub     rsp,0x80
        movdqa  xmm6,XMMWORD[32+rbp]

        pxor    xmm14,xmm14
        movdqa  xmm12,XMMWORD[$L$xts_magic]
        pcmpgtd xmm14,xmm6

        sub     r14,0x80
        jc      NEAR $L$xts_enc_short
        jmp     NEAR $L$xts_enc_loop

ALIGN   16
$L$xts_enc_loop:
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm15,xmm6
        movdqa  XMMWORD[rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm0,xmm6
        movdqa  XMMWORD[16+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm7,XMMWORD[r12]
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm1,xmm6
        movdqa  XMMWORD[32+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm15,xmm7
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm2,xmm6
        movdqa  XMMWORD[48+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm0,xmm8
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm3,xmm6
        movdqa  XMMWORD[64+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm1,xmm9
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm4,xmm6
        movdqa  XMMWORD[80+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm11,XMMWORD[64+r12]
        pxor    xmm2,xmm10
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm5,xmm6
        movdqa  XMMWORD[96+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm12,XMMWORD[80+r12]
        pxor    xmm3,xmm11
        movdqu  xmm13,XMMWORD[96+r12]
        pxor    xmm4,xmm12
        movdqu  xmm14,XMMWORD[112+r12]
        lea     r12,[128+r12]
        movdqa  XMMWORD[112+rsp],xmm6
        pxor    xmm5,xmm13
        lea     rax,[128+rsp]
        pxor    xmm6,xmm14
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm3,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm5,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm3
        pxor    xmm2,XMMWORD[64+rsp]
        movdqu  XMMWORD[48+r13],xmm5
        pxor    xmm6,XMMWORD[80+rsp]
        movdqu  XMMWORD[64+r13],xmm2
        pxor    xmm1,XMMWORD[96+rsp]
        movdqu  XMMWORD[80+r13],xmm6
        pxor    xmm4,XMMWORD[112+rsp]
        movdqu  XMMWORD[96+r13],xmm1
        movdqu  XMMWORD[112+r13],xmm4
        lea     r13,[128+r13]

        movdqa  xmm6,XMMWORD[112+rsp]
        pxor    xmm14,xmm14
        movdqa  xmm12,XMMWORD[$L$xts_magic]
        pcmpgtd xmm14,xmm6
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13

        sub     r14,0x80
        jnc     NEAR $L$xts_enc_loop

$L$xts_enc_short:
        add     r14,0x80
        jz      NEAR $L$xts_enc_done
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm15,xmm6
        movdqa  XMMWORD[rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm0,xmm6
        movdqa  XMMWORD[16+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm7,XMMWORD[r12]
        cmp     r14,16
        je      NEAR $L$xts_enc_1
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm1,xmm6
        movdqa  XMMWORD[32+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm8,XMMWORD[16+r12]
        cmp     r14,32
        je      NEAR $L$xts_enc_2
        pxor    xmm15,xmm7
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm2,xmm6
        movdqa  XMMWORD[48+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm9,XMMWORD[32+r12]
        cmp     r14,48
        je      NEAR $L$xts_enc_3
        pxor    xmm0,xmm8
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm3,xmm6
        movdqa  XMMWORD[64+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm10,XMMWORD[48+r12]
        cmp     r14,64
        je      NEAR $L$xts_enc_4
        pxor    xmm1,xmm9
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm4,xmm6
        movdqa  XMMWORD[80+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm11,XMMWORD[64+r12]
        cmp     r14,80
        je      NEAR $L$xts_enc_5
        pxor    xmm2,xmm10
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm5,xmm6
        movdqa  XMMWORD[96+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm12,XMMWORD[80+r12]
        cmp     r14,96
        je      NEAR $L$xts_enc_6
        pxor    xmm3,xmm11
        movdqu  xmm13,XMMWORD[96+r12]
        pxor    xmm4,xmm12
        movdqa  XMMWORD[112+rsp],xmm6
        lea     r12,[112+r12]
        pxor    xmm5,xmm13
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm3,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm5,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm3
        pxor    xmm2,XMMWORD[64+rsp]
        movdqu  XMMWORD[48+r13],xmm5
        pxor    xmm6,XMMWORD[80+rsp]
        movdqu  XMMWORD[64+r13],xmm2
        pxor    xmm1,XMMWORD[96+rsp]
        movdqu  XMMWORD[80+r13],xmm6
        movdqu  XMMWORD[96+r13],xmm1
        lea     r13,[112+r13]

        movdqa  xmm6,XMMWORD[112+rsp]
        jmp     NEAR $L$xts_enc_done
ALIGN   16
$L$xts_enc_6:
        pxor    xmm3,xmm11
        lea     r12,[96+r12]
        pxor    xmm4,xmm12
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm3,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm5,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm3
        pxor    xmm2,XMMWORD[64+rsp]
        movdqu  XMMWORD[48+r13],xmm5
        pxor    xmm6,XMMWORD[80+rsp]
        movdqu  XMMWORD[64+r13],xmm2
        movdqu  XMMWORD[80+r13],xmm6
        lea     r13,[96+r13]

        movdqa  xmm6,XMMWORD[96+rsp]
        jmp     NEAR $L$xts_enc_done
ALIGN   16
$L$xts_enc_5:
        pxor    xmm2,xmm10
        lea     r12,[80+r12]
        pxor    xmm3,xmm11
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm3,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm5,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm3
        pxor    xmm2,XMMWORD[64+rsp]
        movdqu  XMMWORD[48+r13],xmm5
        movdqu  XMMWORD[64+r13],xmm2
        lea     r13,[80+r13]

        movdqa  xmm6,XMMWORD[80+rsp]
        jmp     NEAR $L$xts_enc_done
ALIGN   16
$L$xts_enc_4:
        pxor    xmm1,xmm9
        lea     r12,[64+r12]
        pxor    xmm2,xmm10
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm3,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm5,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm3
        movdqu  XMMWORD[48+r13],xmm5
        lea     r13,[64+r13]

        movdqa  xmm6,XMMWORD[64+rsp]
        jmp     NEAR $L$xts_enc_done
ALIGN   16
$L$xts_enc_3:
        pxor    xmm0,xmm8
        lea     r12,[48+r12]
        pxor    xmm1,xmm9
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm3,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        movdqu  XMMWORD[32+r13],xmm3
        lea     r13,[48+r13]

        movdqa  xmm6,XMMWORD[48+rsp]
        jmp     NEAR $L$xts_enc_done
ALIGN   16
$L$xts_enc_2:
        pxor    xmm15,xmm7
        lea     r12,[32+r12]
        pxor    xmm0,xmm8
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_encrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        movdqu  XMMWORD[16+r13],xmm0
        lea     r13,[32+r13]

        movdqa  xmm6,XMMWORD[32+rsp]
        jmp     NEAR $L$xts_enc_done
ALIGN   16
$L$xts_enc_1:
        pxor    xmm7,xmm15
        lea     r12,[16+r12]
        movdqa  XMMWORD[32+rbp],xmm7
        lea     rcx,[32+rbp]
        lea     rdx,[32+rbp]
        lea     r8,[r15]
        call    asm_AES_encrypt
        pxor    xmm15,XMMWORD[32+rbp]





        movdqu  XMMWORD[r13],xmm15
        lea     r13,[16+r13]

        movdqa  xmm6,XMMWORD[16+rsp]

$L$xts_enc_done:
        and     ebx,15
        jz      NEAR $L$xts_enc_ret
        mov     rdx,r13

$L$xts_enc_steal:
        movzx   eax,BYTE[r12]
        movzx   ecx,BYTE[((-16))+rdx]
        lea     r12,[1+r12]
        mov     BYTE[((-16))+rdx],al
        mov     BYTE[rdx],cl
        lea     rdx,[1+rdx]
        sub     ebx,1
        jnz     NEAR $L$xts_enc_steal

        movdqu  xmm15,XMMWORD[((-16))+r13]
        lea     rcx,[32+rbp]
        pxor    xmm15,xmm6
        lea     rdx,[32+rbp]
        movdqa  XMMWORD[32+rbp],xmm15
        lea     r8,[r15]
        call    asm_AES_encrypt
        pxor    xmm6,XMMWORD[32+rbp]
        movdqu  XMMWORD[(-16)+r13],xmm6

$L$xts_enc_ret:
        lea     rax,[rsp]
        pxor    xmm0,xmm0
$L$xts_enc_bzero:
        movdqa  XMMWORD[rax],xmm0
        movdqa  XMMWORD[16+rax],xmm0
        lea     rax,[32+rax]
        cmp     rbp,rax
        ja      NEAR $L$xts_enc_bzero

        lea     rax,[120+rbp]

        movaps  xmm6,XMMWORD[64+rbp]
        movaps  xmm7,XMMWORD[80+rbp]
        movaps  xmm8,XMMWORD[96+rbp]
        movaps  xmm9,XMMWORD[112+rbp]
        movaps  xmm10,XMMWORD[128+rbp]
        movaps  xmm11,XMMWORD[144+rbp]
        movaps  xmm12,XMMWORD[160+rbp]
        movaps  xmm13,XMMWORD[176+rbp]
        movaps  xmm14,XMMWORD[192+rbp]
        movaps  xmm15,XMMWORD[208+rbp]
        lea     rax,[160+rax]
$L$xts_enc_tail:
        mov     r15,QWORD[((-48))+rax]

        mov     r14,QWORD[((-40))+rax]

        mov     r13,QWORD[((-32))+rax]

        mov     r12,QWORD[((-24))+rax]

        mov     rbx,QWORD[((-16))+rax]

        mov     rbp,QWORD[((-8))+rax]

        lea     rsp,[rax]

$L$xts_enc_epilogue:
        DB      0F3h,0C3h               ;repret



global  ossl_bsaes_xts_decrypt

ALIGN   16
ossl_bsaes_xts_decrypt:

DB      243,15,30,250
        mov     rax,rsp
$L$xts_dec_prologue:
        push    rbp

        push    rbx

        push    r12

        push    r13

        push    r14

        push    r15

        lea     rsp,[((-72))+rsp]

        mov     r10,QWORD[160+rsp]
        mov     r11,QWORD[168+rsp]
        lea     rsp,[((-160))+rsp]
        movaps  XMMWORD[64+rsp],xmm6
        movaps  XMMWORD[80+rsp],xmm7
        movaps  XMMWORD[96+rsp],xmm8
        movaps  XMMWORD[112+rsp],xmm9
        movaps  XMMWORD[128+rsp],xmm10
        movaps  XMMWORD[144+rsp],xmm11
        movaps  XMMWORD[160+rsp],xmm12
        movaps  XMMWORD[176+rsp],xmm13
        movaps  XMMWORD[192+rsp],xmm14
        movaps  XMMWORD[208+rsp],xmm15
$L$xts_dec_body:
        mov     rbp,rsp
        mov     r12,rcx
        mov     r13,rdx
        mov     r14,r8
        mov     r15,r9

        lea     rcx,[r11]
        lea     rdx,[32+rbp]
        lea     r8,[r10]
        call    asm_AES_encrypt

        mov     eax,DWORD[240+r15]
        mov     rbx,r14

        mov     edx,eax
        shl     rax,7
        sub     rax,96
        sub     rsp,rax

        mov     rax,rsp
        mov     rcx,r15
        mov     r10d,edx
        call    _bsaes_key_convert
        pxor    xmm7,XMMWORD[rsp]
        movdqa  XMMWORD[rax],xmm6
        movdqa  XMMWORD[rsp],xmm7

        xor     eax,eax
        and     r14,-16
        test    ebx,15
        setnz   al
        shl     rax,4
        sub     r14,rax

        sub     rsp,0x80
        movdqa  xmm6,XMMWORD[32+rbp]

        pxor    xmm14,xmm14
        movdqa  xmm12,XMMWORD[$L$xts_magic]
        pcmpgtd xmm14,xmm6

        sub     r14,0x80
        jc      NEAR $L$xts_dec_short
        jmp     NEAR $L$xts_dec_loop

ALIGN   16
$L$xts_dec_loop:
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm15,xmm6
        movdqa  XMMWORD[rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm0,xmm6
        movdqa  XMMWORD[16+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm7,XMMWORD[r12]
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm1,xmm6
        movdqa  XMMWORD[32+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm8,XMMWORD[16+r12]
        pxor    xmm15,xmm7
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm2,xmm6
        movdqa  XMMWORD[48+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm9,XMMWORD[32+r12]
        pxor    xmm0,xmm8
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm3,xmm6
        movdqa  XMMWORD[64+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm10,XMMWORD[48+r12]
        pxor    xmm1,xmm9
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm4,xmm6
        movdqa  XMMWORD[80+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm11,XMMWORD[64+r12]
        pxor    xmm2,xmm10
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm5,xmm6
        movdqa  XMMWORD[96+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm12,XMMWORD[80+r12]
        pxor    xmm3,xmm11
        movdqu  xmm13,XMMWORD[96+r12]
        pxor    xmm4,xmm12
        movdqu  xmm14,XMMWORD[112+r12]
        lea     r12,[128+r12]
        movdqa  XMMWORD[112+rsp],xmm6
        pxor    xmm5,xmm13
        lea     rax,[128+rsp]
        pxor    xmm6,xmm14
        mov     r10d,edx

        call    _bsaes_decrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm5,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm3,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm5
        pxor    xmm1,XMMWORD[64+rsp]
        movdqu  XMMWORD[48+r13],xmm3
        pxor    xmm6,XMMWORD[80+rsp]
        movdqu  XMMWORD[64+r13],xmm1
        pxor    xmm2,XMMWORD[96+rsp]
        movdqu  XMMWORD[80+r13],xmm6
        pxor    xmm4,XMMWORD[112+rsp]
        movdqu  XMMWORD[96+r13],xmm2
        movdqu  XMMWORD[112+r13],xmm4
        lea     r13,[128+r13]

        movdqa  xmm6,XMMWORD[112+rsp]
        pxor    xmm14,xmm14
        movdqa  xmm12,XMMWORD[$L$xts_magic]
        pcmpgtd xmm14,xmm6
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13

        sub     r14,0x80
        jnc     NEAR $L$xts_dec_loop

$L$xts_dec_short:
        add     r14,0x80
        jz      NEAR $L$xts_dec_done
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm15,xmm6
        movdqa  XMMWORD[rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm0,xmm6
        movdqa  XMMWORD[16+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm7,XMMWORD[r12]
        cmp     r14,16
        je      NEAR $L$xts_dec_1
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm1,xmm6
        movdqa  XMMWORD[32+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm8,XMMWORD[16+r12]
        cmp     r14,32
        je      NEAR $L$xts_dec_2
        pxor    xmm15,xmm7
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm2,xmm6
        movdqa  XMMWORD[48+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm9,XMMWORD[32+r12]
        cmp     r14,48
        je      NEAR $L$xts_dec_3
        pxor    xmm0,xmm8
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm3,xmm6
        movdqa  XMMWORD[64+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm10,XMMWORD[48+r12]
        cmp     r14,64
        je      NEAR $L$xts_dec_4
        pxor    xmm1,xmm9
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm4,xmm6
        movdqa  XMMWORD[80+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm11,XMMWORD[64+r12]
        cmp     r14,80
        je      NEAR $L$xts_dec_5
        pxor    xmm2,xmm10
        pshufd  xmm13,xmm14,0x13
        pxor    xmm14,xmm14
        movdqa  xmm5,xmm6
        movdqa  XMMWORD[96+rsp],xmm6
        paddq   xmm6,xmm6
        pand    xmm13,xmm12
        pcmpgtd xmm14,xmm6
        pxor    xmm6,xmm13
        movdqu  xmm12,XMMWORD[80+r12]
        cmp     r14,96
        je      NEAR $L$xts_dec_6
        pxor    xmm3,xmm11
        movdqu  xmm13,XMMWORD[96+r12]
        pxor    xmm4,xmm12
        movdqa  XMMWORD[112+rsp],xmm6
        lea     r12,[112+r12]
        pxor    xmm5,xmm13
        lea     rax,[128+rsp]
        mov     r10d,edx

        call    _bsaes_decrypt8

        pxor    xmm15,XMMWORD[rsp]
        pxor    xmm0,XMMWORD[16+rsp]
        movdqu  XMMWORD[r13],xmm15
        pxor    xmm5,XMMWORD[32+rsp]
        movdqu  XMMWORD[16+r13],xmm0
        pxor    xmm3,XMMWORD[48+rsp]
        movdqu  XMMWORD[32+r13],xmm5
        pxor    xmm1,XMMWORD[64+rsp]
        movdqu  XMMWORD[48+r13],xmm3
        pxor    ˇˇˇâÖËˇˇˇãÖ‰ˇˇˇâXãã∞»   ãŒˇx}3ãœˇ÷ã–Ö€u3…ÎãK ˇµËˇˇˇãG$QjˇRˇµ‡ˇˇˇã0ˇuPãN,ˇx}3ˇV,ãï‹ˇˇˇã»ãÖ‰ˇˇˇâPÉPt
ÉPtÉgX Ö…Qò¿àGDãã∞–   ãŒˇx}3ãœˇ÷ãç¸ˇˇˇ_^3Õ[Ë∫◊ˇ…¬ êêêêêêUãÏÉa4 ãEÖ¿tâA4x]¬ PËC- Ãêêj∏‡51ËF◊ˇã˘ãj j ˇuãphãŒˇx}3ãœˇ÷É•¸ˇˇˇ ã»âÖÏˇˇˇË6Å  Ë◊ˇ¬ ãΩÏˇˇˇÖˇtãjãpãŒˇx}3ãœˇ÷j j ËçÆ Ãêêêêêêêj∏H61Ë÷◊ˇã˘j4Ë;≤€ˇYâÖÏˇˇˇ3ˆâµ¸ˇˇˇÖ¿tã»Ë°  ãâÖÏˇˇˇÎâµÏˇˇˇˇuãœ«Ö¸ˇˇˇ   ˇuˇuVËÜ  ã∆Ë◊ˇ¬ ãΩÏˇˇˇÖˇtãjãpãŒˇx}3ãœˇ÷3ˆVVË˚≠ ÃêêêêêjH∏å61ËZ◊ˇãŸãU3ˇãEâÖ‘ˇˇˇãEâΩ¸ˇˇˇãJã3+JâÖ–ˇˇˇãB+âÖƒˇˇˇçÖƒˇˇˇPçEâç»ˇˇˇãNhPˇµ‘ˇˇˇâïÃˇˇˇâΩÿˇˇˇˇx}3ãÀˇVhãÿh®ãÀâùÿˇˇˇË=Ä‹ˇfãÑ^3ã–ÉçºˇˇˇˇÉç¿ˇˇˇˇfâç∞ˇˇˇçç∞ˇˇˇâΩ¥ˇˇˇ«Ö∏ˇˇˇ   ãQRãpãŒˇx}3ˇ÷ãuÖ¿uÉŒãÖ–ˇˇˇâΩ‹ˇˇˇâΩ‡ˇˇˇâΩ‰ˇˇˇâΩËˇˇˇÖ¿u#ãÖÃˇˇˇˇpˇ0ˇpˇ0çÖ‹ˇˇˇPˇ†w3çÖ‹ˇˇˇWPVãÀËèÁ  ãÀãËÜø‹ˇã∆ËF◊ˇ¬ ãçÿˇˇˇÖ…tËmø‹ˇ3ˇWWË©¨ ÃêêêUãÏÉ‰¯ÉÏç$SVWPãÒËŸ…ˇˇã}çD$3€ãœSP∑|^3PËüÄ  çD$ãŒPˇuˇuË}ÕˇˇSçD$ãœP∑à^3PËxÄ  WãŒËê ˇˇ9]tLçD$ãŒPËüÀˇˇÖ¿t<SçD$ãœP∑Ñ^3PËFÄ  çD$ãŒPˇuˇuË$ÕˇˇSçD$ãœP∑å^3PËÄ  _^[ãÂ]¬ êêêêêêˇ5Ä^3ˇ†u3Ö¿uwˇ5|^3ˇ†u3Ö¿ugˇ5ê^3ˇ†u3Ö¿uWˇ5î^3ˇ†u3Ö¿uGjˇ†u3Ö¿u;jˇ†u3Ö¿u/jˇ†u3Ö¿u#ˇ5t^3ˇ†u3Ö¿tˇ5p^3ˇ†u3Ö¿u3¿√3¿@√êêêêêˇ5Ñ^3ˇ†u3Ö¿u1ˇ5ê^3ˇ†u3Ö¿u!ˇ5î^3ˇ†u3Ö¿uˇ5x^3ˇ†u3Ö¿u√3¿@√êêêêêêêêêêêUãÏVãuÉ~ tËˇˇˇÎ#ãŒËı{  É> tˇ6ˇ∞{3ã»Ö…x3¿@;»u3¿^]¬ êêêêUãÏVãuÉ~ tË^ˇˇˇÎ#ãŒËµ{  É> tˇ6ˇ¨{3ã»Ö…x3¿@;»u3¿^]¬ êêêêUãÏÉÏVãuWj ã˘Ë,ßˇˇãO8ã÷Ë>7 âG4Ö¿y3¿È∑   Sç_$ãâÖˇˇˇâÖ¯ˇˇˇãG(âÖÏˇˇˇâÖÙˇˇˇãG@âÖËˇˇˇ3¿ââG(âG@ãGpâÖ¸ˇˇˇÖ€u∏@ ÄÎˇwtãO8çÖ¸ˇˇˇPS3“ËM‘ˇˇÉƒãPã±Ã   ãŒˇx}3ãœˇ÷ãÖˆtçç¯ˇˇˇËBÅﬂˇççÙˇˇˇË7ÅﬂˇÎ!ãÖˇˇˇãœâãÖÏˇˇˇâG(ãÖËˇˇˇâG@Ë ´ˇˇã∆[_^…¬ êêêêêêêUãÏQVWj ã˘ËA¶ˇˇçw$ãŒËÎÄﬂˇçO(Ë„ÄﬂˇãGpâÖ¸ˇˇˇÖˆu∏@ ÄÎˇwtãO8çÖ¸ˇˇˇPV3“Ëú”ˇˇÉƒãPã≤Ã   ãŒˇx}3ãœˇ÷_^…√êêêêêêêêêêUãÏQãUVˇuãÒãMË6 âF4Ö¿y3¿ÎAWã~ ãã∞  ãŒˇx}3ãœˇ÷âÖ¸ˇˇˇæTcÎã»ËDˇˇˇVçÖ¸ˇˇˇãœPËä  Ö¿uÊ@_^…¬ êêêêêêêêêêUãÏÉÏ É•¸ˇˇˇ çÖÙˇˇˇVWPçÖ¸ˇˇˇãÒPçÖ¯ˇˇˇPË√ˇˇÖ¿uãN$∫hË
¯ ã¯ÖˇÑ	  ÎãΩ¯ˇˇˇãuSãù¸ˇˇˇÖˆu&Ö€Ö∫   ãWãpãŒˇx}3ˇ÷3ˆVˇ¯z3È…   Ö€t+ã9u%PVSˇòr3ÉƒÖ¿uãWãpãŒˇx}3ˇ÷3ˆFÎ^ÉçÏˇˇˇˇjXj YfâÖ‡ˇˇˇçÖ¯ˇˇˇPâçˇˇˇçÖ‡ˇˇˇQâµ‰ˇˇˇ«ÖËˇˇˇ   ã7PWãNˇx}3ˇVÖ¿tãWãpãŒˇx}3ˇ÷3ˆSˇ¯z3ã∆Î4Ö€tãˇµÙˇˇˇWãpãŒˇx}3ˇ÷Sˇ¯z3ãWãqãŒˇx}3ˇ÷3¿@[_^…¬ êêêêêêêêêêêUãÏVWãÒ3ˇãMÖ…tËÓ7 ã¯WãŒËÅ˛ˇˇWãˇ¯z3_ã∆^]¬ UãÏQSãŸçç¸ˇˇˇVWQãC$ˇuã;Pã0ãN@ˇx}3ˇV@ãè–   Pˇx}3ãÀˇó–   ˇµ¸ˇˇˇãMËv‹ˇˇµ¸ˇˇˇˇ¯z3_^[…¬ êêêWã˘ˇw$ˇ®{3Ö¿u Vˇw$ˇú{3ãPã±–   ãŒˇx}3ãœˇ÷^_√êêêêêêêêêêêêêêSãŸVãC$Éc4 Pããr8ãŒˇx}3ˇ÷Ö¿t.ãC$WPããq4ãŒˇx}3ˇ÷ã{ âC4jããplãŒˇx}3ãœˇ÷_3¿9C4^î¿[√êêêêêêêêj8∏Á61Ë◊ˇãŸâùˇˇˇ3ˇWËƒ¢ˇˇãK$∫®Ëçı ãâΩ¿ˇˇˇâΩºˇˇˇ«Ö»ˇˇˇ   âΩƒˇˇˇççºˇˇˇâΩ¸ˇˇˇË»q  ãC83…âÖÏˇˇˇAãC<âÖËˇˇˇãC(âÖ‰ˇˇˇãC@WâÖ‡ˇˇˇãC,WâÖÿˇˇˇçÖºˇˇˇQâµºˇˇˇãs$âç»ˇˇˇãÀPâµ‹ˇˇˇâ{$â{8â{<â{(â{@Ë”´ˇˇÖ¿u,ãÖÏˇˇˇâC8ãÖËˇˇˇâC<ãÖ‰ˇˇˇâC(ãÖ‡ˇˇˇâs$âC@È…   ãçˇˇˇãs$ã{8ã[<ãA(âÖ‘ˇˇˇãA@âÖ–ˇˇˇãA,âÖÃˇˇˇãÖ‹ˇˇˇâA$ãÖÏˇˇˇâA8ãÖËˇˇˇâA<ãÖ‰ˇˇˇâA(ãÖ‡ˇˇˇâA@ãÖÿˇˇˇj âA,ËÃüˇˇãÖˇˇˇâx8ã¯âp$ãœãÖ‘ˇˇˇâG(ãÖ–ˇˇˇâG@ãÖÃˇˇˇâ_<âG,Ë¶ˇˇãˇwPjãptãŒˇx}3ãœˇ÷ã jããplãŒˇx}3ãœˇ÷3ˇGççºˇˇˇ«Ö¸ˇˇˇ   ËUp  ã«ËÆ◊ˇ√êêêêêêêêêêêêêUãÏQQã¡∫–SVWãH$âÖ¸ˇˇˇËπÛ ãÿçÖ¯ˇˇˇPSããrãŒˇx}3ˇ÷ãã¯SãqãŒˇx}3ˇ÷ãù¸ˇˇˇWãã±–   ãŒˇx}3ãÀˇ÷ãÖ¯ˇˇˇ_^[…√êêUãÏQã¡∫–SVWãH$âÖ¸ˇˇˇËJÛ ˇuãÿSããrãŒˇx}3ˇ÷ãã¯SãqãŒˇx}3ˇ÷ãù¸ˇˇˇWãã±–   ãŒˇx}3ãÀˇ÷_^[…¬ êêêêêêêêêêêUãÏÉ} t6VˇuˇL|3ãMãVËr®€ˇç6ã»RˇuËÏå€ˇYYã»Ëi‹ˇãMVË≤®€ˇ^]¬ êêêêêêêêêêêêêUãÏQVãÒâµ¸ˇˇˇË~ü⁄ˇÉf$ ã∆Éf( «F,‹X)^…√êê¸])\)–\)Ä])¿]) ^) _)Äa)êêêêUãÏjˇhB71d°    PÅÏ  ° Ä23≈âÖÏˇˇˇSVWPçÖÙˇˇˇd£    â•ˇˇˇã˘âΩË˚ˇˇâΩ‰˚ˇˇÉ•¸ˇˇˇ ∆Ö¸ˇˇˇË’  âÖË˚ˇˇÉΩË˚ˇˇ ÑÁ   çÖË˚ˇˇãœPË‘  Ö¿t·ãPãqãŒˇx}3ˇ÷ÎœhÏÙ2ççË˚ˇˇË~ü€ˇ∆Ö¸ˇˇˇçÖÏ˚ˇˇãΩ‡˚ˇˇ3€Sh   Pã7ãNˇx}3ãœˇVÖ¿t)çÖÏ˚ˇˇPj/hòZ)hzçÖË˚ˇˇhÏyPË˙Æ‹ˇÉƒÎ j/hòZ)hzçÖË˚ˇˇhPzPËÿÆ‹ˇÉƒãµË˚ˇˇSSVËG∑¯ˇçéˇˇˇË£€ˇãjãpãŒˇx}3ãœˇ÷∏MZ)√ãΩ‰˚ˇˇÎã_(Ö€tãjãpãŒˇx}3ãÀˇ÷ãœËäû⁄ˇãçÙˇˇˇdâ    Y_^[ãçÏˇˇˇ3ÕËÃ◊ˇ…√êêd : \ a g e n t \ _ w o r k \ 3 \ s \ s r c \ v c t o o l s \ v c 7 l i b s \ S h i p \ A T L M F C \ S r c \ M F C \ o l e c o n n . c p p   êêêêêêêêêêÉy$ tÉ»ˇ√ãA(Ö¿t
Éx t3¿@√3¿√êêUãÏãUãÉ¯ˇuÉ" ãA$Î#VWç∏ˇˇˇˇ@âãq(;F~É" ãq(WãŒËÛ‚€ˇ_^]¬ êêêêVãÒãF(Ö¿uËA   ãF(^√êêêêêêêêêêêêUãÏQ+I çÖ¸ˇˇˇÉ•¸ˇˇˇ PhËËÅv‹ˇãÖ¸ˇˇˇ…√êêêêêêêêêUãÏQVjãÒË¢£€ˇâÖ¸ˇˇˇYÖ¿t	ã»Ë`D‹ˇÎ3¿É~$ âF(tˇv$ã»ˇpËÜR‹ˇÉf$ ^…√êêêêêêêêêêêêêêêUãÏQVWã˘3ˆ9w$t3¿@Î69w(u3¿Î-Ëﬁ˛ˇˇâÖ¸ˇˇˇÖ¿tçÖ¸ˇˇˇãœPËÊ˛ˇˇÖ¿tFÉΩ¸ˇˇˇ u‰ã∆_^…√êêUãÏQãEâç¸ˇˇˇÖ¿u∏@ ÄÎ0É  SVWã}Pãããp\ãŒˇx}3ãç¸ˇˇˇˇ÷ãPWˇx}3ˇ_^[…¬ êêêêUãÏãMÉ¡‘+I Ëè±‹ˇ]¬ êêêêêêêêêêêUãÏãMÉ¡‘+I ËÔ≠‹ˇ]¬ êêêêêêêêêêêUãÏjh(œˇuˇòr3ÉƒÖ¿t$jhp])ˇuˇòr3ÉƒÖ¿tãEÉ  ∏@ ÄÎãMãEVQâããpãŒˇx}3ˇ÷3¿^]¬ êêÜ≤ñ±¥∫∂ú ™ 4UãÏVWã}ãá‘ˇˇˇãp\ãŒˇx}3çè‘ˇˇˇˇ÷ã}ã3¿••••_^]¬ êêêêêêêêêêêêêêUãÏVWã}ãá‘ˇˇˇãpXãŒˇx}3çè‘ˇˇˇˇ÷ãM_^â˜ÿ¿%˚øˇ@ Ä]¬ êêêêêêUãÏQWã}É«‘É} u
∏@ ÄÈ‡   ãVãpdãŒˇx}3ãœˇ÷ãÖˆxãœËˆ˝ˇˇ;∆u
∏ÄÈ≤   ãçç¸ˇˇˇQˇuãphãŒˇx}3ãœˇ÷Ö¿àè   S3€9_$u9_(uãÖ¸ˇˇˇCâG$ÎWãO(Ö…u
ãœËN˝ˇˇãO(ãÛ9Y~-Ö€u;VË”ﬂ€ˇÖ¿uˇµ¸ˇˇˇãO(VËé„ˇç^ãO(F;q|◊Ö€uˇµ¸ˇˇˇãqVË»O‹ˇç^ãjãp`ãŒˇx}3ãœˇ÷ãEÖ¿tâ3¿[^_…¬ UãÏSVWã}ãè¯ˇˇˇÖ…t<É}uwãQãpãŒˇx}3ˇ÷Éß¯ˇˇˇ ãá‘ˇˇˇj ãp`ãŒˇx}3çè‘ˇˇˇˇ÷3¿ÎFãè¸ˇˇˇÖ…t7ã]ÉÎx/;Y}*SËﬂ€ˇÖ¿t ãPãqãŒˇx}3ˇ÷ãè¸ˇˇˇj SËπÔ„ˇÎ†∏ Ä_^[]¬ êêêê∏®_)√êê–æÃ…UãÏQVjˇuãÒˇuâµ¸ˇˇˇjËî‚  Éf< ã∆«§∂^…¬ êêêUãÏVãÒË5   ˆEtˆEu	Vˇ(t3Î	j@VËhË‹ˇYYã∆^]¬ êêêêêêêêêêêêêêêUãÏjˇhÏ;/d°    PSVW° Ä23≈PçÖÙˇˇˇd£    ãÒ3ˇ«§∂9~$uã^(9~0vãÀËŒrﬂˇGÉ√;~0rãŒËö‚  ãçÙˇˇˇdâ    Y_^[…√êêêêêêêj∏X/Ë¯÷ˇãÒj@ËÎû€ˇYâÖˇˇˇÉ•¸ˇˇˇ Ö¿tˇv0ã»ˇv(ËÏ˛ˇˇã»Î3…Éa4 ãF,âA,ã¡ËE¯÷ˇ√êêêêUãÏVWã˘ãG0;G<uU3…É¿jZ˜‚ê¡˜Ÿ»QËäû€ˇãW<ããG0É¬âW<YÖ¿t¡‡ãŒPˇw(¡‚ËNÑ€ˇYYã»Ëe`‹ˇjˇw(ËOá YYâw(Îãw(ãUãO0ãâŒãBâDŒãPããqãŒˇx}3ˇ÷ˇG0_^]¬ êêêêêêêêêêêêj(∏™71Ëñ˘÷ˇã]çç–ˇˇˇˇ≥ˇˇˇË 1ÿˇ3ˇâΩ¸ˇˇˇj@âΩÏˇˇˇ∆Ö¸ˇˇˇË‘ù€ˇãYâµËˇˇˇ∆Ö¸ˇˇˇÖˆtjWWjãŒËÉ‡  «§∂â~<Îã˜∆Ö¸ˇˇˇãÉ¯ˇˇˇâµÏˇˇˇÖ¿tâÖÿˇˇˇãŒçÖÿˇˇˇ«Ö‹ˇˇˇ   PË¡˛ˇˇãÉ¸ˇˇˇÖ¿twã@ãﬂâÖËˇˇˇ;ÿ}hãESãà¸ˇˇˇË2‹€ˇCâÖÿˇˇˇâù‹ˇˇˇÖ¿tçÖÿˇˇˇãŒPËz˛ˇˇãÖËˇˇˇÎ∆ãΩÏˇˇˇÖˇtãjãpãŒˇx}3ãœˇ÷É•Ïˇˇˇ ∏òb)√ãµÏˇˇˇ3ˇãEÖˆtç~8˜ﬁâ8ãç‘ˇˇˇˆÅÊÚˇ¯Ö…t	ãÖ–ˇˇˇâAçÜ ÄËLˆ÷ˇ¬ êêêêêêêêê∏Ëb)√êê–æ¨…UãÏQVjˇuãÒˇuâµ¸ˇˇˇjËTﬂ  Éf< ã∆«‰µ^…¬ êêêUãÏVãÒË5   ˆEtˆEu	Vˇ(t3Î	j@VË(Â‹ˇYYã∆^]¬ êêêêêêêêêêêêêêêUãÏjˇhÏ;/d°    PSVW° Ä23≈PçÖÙˇˇˇd£    ãÒ3ˇ«‰µ9~$uã^(9~0vãÀËéoﬂˇGÉ√;~0rãŒËZﬂ  ãçÙˇˇˇdâ    Y_^[…√êêêêêêêUãÏVWã˘ãG0;G<uU3…É¿jZ˜‚ê¡˜Ÿ»QËöõ€ˇãW<ããG0É¬âW<YÖ¿t¡‡ãŒPˇw(¡‚Ë^Å€ˇYYã»Ëu]‹ˇjˇw(Ë_Ñ YYâw(Îãw(ãG0ãMQâÜããpãŒˇx}3ˇ÷ˇG0_^]¬ êêêêêêêUãÏãMçâËˇˇˇË¶‹ˇ]¬ êêêêêêêêêêêUãÏãMçâËˇˇˇËﬂ©‹ˇ]¬ êêêêêêêêêêêUãÏˇuãMˇuçâËˇˇˇËôm‹ˇ]¬ êêêêêj0∏81ËVˆ÷ˇãu3€É∆ËâùËˇˇˇj@âµÏˇˇˇâù¸ˇˇˇË£ö€ˇã¯YâΩ‰ˇˇˇ∆Ö¸ˇˇˇÖˇtjSSjãœËR›  «‰µâ_<Îã˚âΩËˇˇˇ«Ö»ˇˇˇúâùÃˇˇˇâùÿˇˇˇâù‘ˇˇˇâù–ˇˇˇ∆Ö¸ˇˇˇçç»ˇˇˇãQãpPãŒˇx}3ãçÏˇˇˇˇ÷Ö¿t!ãÛ;µ–ˇˇˇ}Vçç»ˇˇˇË˘ÿ€ˇPãœËH˛ˇˇFÎ·ãÖÏˇˇˇã ãp<ãŒˇx}3ãçÏˇˇˇˇ÷ãpâÖ‰ˇˇˇ9tãçÏˇˇˇãFÉ¡,¡ãœPË˛ˇˇÉ∆Î·ãµ‰ˇˇˇã6ÖˆuˇµÃˇˇˇ«Ö»ˇˇˇúˇ(t3YÎ>ãŒˇx}3ˇ÷ÎßãΩËˇˇˇÖˇtãjãpãŒˇx}3ãœˇ÷É•Ëˇˇˇ ∏)f)√ãΩËˇˇˇ3€ãEÖˇtç_8˜ﬂâˇÅÁ ˛˚çá ÄËŒÚ÷ˇ¬ êêêêêêêêêêêUãÏSã]VˇuãÉËˇˇˇãpTãŒˇx}3çãËˇˇˇˇ÷ãMâÖ¿tãPãqãŒˇx}3ˇ÷3¿ÎtãÉËˇˇˇWãp<ãŒˇx}3çãËˇˇˇˇ÷ã¯ãwÎjQˇuˇòr3ÉƒÖ¿tÉ∆ãÖ…u‰ã7Öˆt+ãŒˇx}3ˇ÷ÎÀãEçKNQâããpãŒˇx}3ˇ÷3¿Î∏ Ä_^[]¬ êêêêê«Axb√êêêêêêêêUãÏˆEVãÒ«§btˆEuVË‚øÚˇÎ
j$VË·‹ˇYYã∆^]¬ UãÏQQSVWËµW⁄ˇã¯3€Öˇt'ã7çÖ¯ˇˇˇPSSãNh‚  ˇx}3ãœˇVÖ¿t3¿@Î&Ë˛Ò÷ˇãxçÖ¯ˇˇˇPSSã7h‚  ãNˇx}3ãœˇV_^[…√h  ∏X81Ëã®÷ˇã˙ãŸãEãuâÖ‰˝ˇˇãEâÖ‹˝ˇˇÖˇtFVçç‡˝ˇˇËp|‹ˇˇµ‹˝ˇˇÉ•¸ˇˇˇ ãÖ‰˝ˇˇã3Pˇµ‡˝ˇˇãNTj WSˇx}3ˇVTãç‡˝ˇˇÉ¡È’   ∑3ˇã–j\[fÖ¿t:ã»f;Àt#j/Xf;»tj:Xf;»tj!Xf;»tj[X∑—f;»uÉ∆G∑ã»ã–fÖ¿u»fÖ“tJ∑ çïË˝ˇˇ+÷f;Àt:j/Xf;»t2j:Xf;»t*j!Xf;»t"j[Xf;»tÅˇ  }fâ2É∆G∑ã»fÖ¿u¡ãÖ‰˝ˇˇçç‰˝ˇˇâ8çÖË˝ˇˇPËÑ{‹ˇˇµ‹˝ˇˇˇµ‰˝ˇˇhÙMˇº{3ãç‰˝ˇˇçâˇˇˇãË0î€ˇã∆ËÔ÷ˇ√êêUãÏãEâA3¿âAâAâAâAâAã¡«\7]¬ êêêêêêêêêêUãÏãE3“âAã¡«\7âQâQâQâQâQ]¬ êêêêêêêêêêUãÏQSVWã}ã_Ö€ÑÉ   ãã∞  ãŒˇx}3ãÀˇ÷ã]âÖ¸ˇˇˇÖ€t!ãÛãOçÖ¸ˇˇˇhTcPË4s  ÉÓuÁãÖ¸ˇˇˇçsÖ¿t:ãOçÖ¸ˇˇˇhTcPËs  Ö¿t"É tÉxTtÉ tÉxTtFÉΩ¸ˇˇˇ u∆3¿_^[…¬ ã∆ÎıêêêêêêêêêêêUãÏQSãŸVW3ˇãCâÖ¸ˇˇˇÖ¿tBã ã∞  ãŒˇx}3ãç¸ˇˇˇˇ÷ãuâÖ¸ˇˇˇÖˆt ãKçÖ¸ˇˇˇhTcPËr  ã¯ÉÓtÎ„ã{ã«_^[…¬ êêêêêêêêêêj∏®81Ëv÷ˇˇuãM3ˆâµ¸ˇˇˇËqˇˇˇÖ¿t?ˇuã»Ë#ÌˇˇÎ)ãµËˇˇˇVËı âÖÏˇˇˇÖˆtãŒËD˛ˇ∏Új)√ãµÏˇˇˇã∆Ë!Ó÷ˇ¬ Ë	˛ˇÃêêêêêêêêj∏Ï81Ë÷ˇˇuãM3ˆâµ¸ˇˇˇËˇˇˇÖ¿tK3…A9HTu	ã»Ë>Ïˇˇã»ãEâÎ)ãµËˇˇˇVËy âÖÏˇˇˇÖˆtãŒË»˛ˇ∏nk)√ãµÏˇˇˇã∆Ë•Ì÷ˇ¬ Ëç˛ˇÃêêêêêêêêêêêêUãÏÅÏD  ° Ä23≈âÖ¸ˇˇˇãEãMãUSã]VãuWø  âù–˝ˇˇâÖ¿˝ˇˇ;˜É,  RËY˛ˇˇÉ•‘˝ˇˇ jˇSâÖ»˝ˇˇçÖÙ˝ˇˇWPˇDs3Éƒã»ËôU‹ˇÉ•‡˝ˇˇ çÖÙ˝ˇˇPççº˝ˇˇËXx‹ˇçÖ‡˝ˇˇPˇµº˝ˇˇˇò{3ã¯ãÖ‡˝ˇˇÖ¿Ñ≠  É•‹˝ˇˇ É} tçÖ‹˝ˇˇPj ˇî{3ã¯ãÖ‡˝ˇˇÖˇÖ∫  Ö€tSˇPs3ãÿãÖ‡˝ˇˇYãç–˝ˇˇãï¿˝ˇˇçqâçÃ˝ˇˇâ2+ﬁÑ’   É•ƒ˝ˇˇ çïÿ˝ˇˇÉ•ÿ˝ˇˇ Rçïƒ˝ˇˇRãï‹˝ˇˇQã»Ë˚ˇˇã¯ÉƒÖˇÖ4  ãç¿˝ˇˇãÖƒ˝ˇˇ+ÿãçÃ˝ˇˇçAâçÃ˝ˇˇ9Ωÿ˝ˇˇti!Ω–˝ˇˇçÖ–˝ˇˇPˇµÿ˝ˇˇˇµ‡˝ˇˇˇ∏{3ã¯Öˇà∆   ãÖÿ˝ˇˇPããqãŒˇx}3ˇ÷ãÖ‡˝ˇˇPããqãŒˇx}3ˇ÷ãÖ–˝ˇˇãçÃ˝ˇˇâÖ‡˝ˇˇÎãÖ‡˝ˇˇÖ€Ö+ˇˇˇÉ} ÑÊ   ã0çç‘˝ˇˇQhXj ˇµ‹˝ˇˇãN Pˇx}3ˇV ã¯Öˇâê   ãç»˝ˇˇ∆ADãÖ‹˝ˇˇPããqãŒˇx}3ˇ÷ãÖ‡˝ˇˇPããqãŒˇx}3ˇ÷çç‘˝ˇˇÈ¸   ãÖ‡˝ˇˇPããqãŒˇx}3ˇ÷ãÖÿ˝ˇˇÎãÖ‡˝ˇˇãPãqãŒˇx}3ˇ÷ãÖ‹˝ˇˇãPãqãŒˇx}3ˇ÷È≤   ãÖ‘˝ˇˇçï‰˝ˇˇRPããq<ãŒˇx}3ˇ÷ãç»˝ˇˇ∆AD Îãç»˝ˇˇãI$∫–Ë‰‹ ãÿçÖ‰˝ˇˇPˇµ‡˝ˇˇã3SãNˇx}3ˇVãç‘˝ˇˇã¯Ö…t&ãQãp4ãŒˇx}3ˇ÷ãÖ‘˝ˇˇPããqãŒˇx}3ˇ÷ãSãpãŒˇx}3ˇ÷çç‡˝ˇˇËWdﬂˇçç‹˝ˇˇËLdﬂˇãçº˝ˇˇçâˇˇˇËMé€ˇã«Î∏W Äãç¸ˇˇˇ_^3Õ[ËN÷ˇ…¬ êêêêêêêêêêh0  ∏091ËÔ÷ˇãE3ˇãUãMãuã]âÖÃ˚ˇˇãEâÖË˚ˇˇãE âÖ‡˚ˇˇãE$Qã âïÿ˚ˇˇâµ‰˚ˇˇâÖ»˚ˇˇâΩ¸ˇˇˇËµ˙ˇˇã»âç‹˚ˇˇÖ…ÑÒ  ãÖÃ˚ˇˇâ8Ö€tâ;ãÖË˚ˇˇÖ¿tâ8Öˆtâ>ãï‡˚ˇˇÖ“t
3¿8ADî¿âãI$∫–Ëä€ ã»çï‘˚ˇˇRâç‡˚ˇˇQããpãŒˇx}3ˇ÷Ö¿u-ãµ‰˚ˇˇÖˆtãç‘˚ˇˇËk âãÖ‘˚ˇˇPããqãŒˇx}3ˇ÷Ö€tVãÖ‹˚ˇˇçç‰˚ˇˇQâΩ‰˚ˇˇjã@$Pã0ãN@ˇx}3ˇV@ãÖ‰˚ˇˇâÖ¿u#h   çÖÏ˝ˇˇPhï  ËGW‹ˇççÏ˝ˇˇËâ€˘ˇâãùË˚ˇˇÖ€tVãÖ‹˚ˇˇççË˚ˇˇQâΩË˚ˇˇjã@$Pã0ãN@ˇx}3ˇV@ãÖË˚ˇˇâÖ¿u#h   çÖÏ˚ˇˇPhï  ËÁV‹ˇççÏ˚ˇˇË)€˘ˇâãç‡˚ˇˇçï–˚ˇˇâΩ–˚ˇˇRQããp ãŒˇx}3ˇ÷ãçÃ˚ˇˇãÿãÖ–˚ˇˇâãç‡˚ˇˇQããpãŒˇx}3ˇ÷Ö€tã√ÎMãï»˚ˇˇÖ“tAãµÿ˚ˇˇ3¿ãç‹˚ˇˇ9Nî¿âÎ)ãµƒ˚ˇˇVË{	 âÖÿ˚ˇˇÖˆtãŒË ˛ˇ∏lq)√ãΩÿ˚ˇˇã«ËŒÌ÷ˇ¬  Ëè˛ˇÃêêêêêêêêêêêêêêj∏Ä91ËÜÈ÷ˇˇuãM3ˇâΩ¸ˇˇˇËÅ¯ˇˇãÿÖ€tJãWWjˇãpdãŒˇx}3ãÀˇ÷Î)ãµËˇˇˇVË¯ âÖÏˇˇˇÖˆtãŒËG˛ˇ∏Ôq)√ãΩÏˇˇˇã«Ë$Á÷ˇ¬ Ë˛ˇÃêêêêêêêêêêêj∏ƒ91ËÈ÷ˇˇuãM3€âùÏˇˇˇâù¸ˇˇˇË˚˜ˇˇãâµÏˇˇˇÖˆtjãŒË¯‚ˇˇÖ¿tdà^DÎPãΩÏˇˇˇÖˇt∆GDãùËˇˇˇSËe âÖÏˇˇˇÖˇtãPã≤¿   ãŒˇx}3ãœˇ÷Ö€tãÀËõ˛ˇ∏õr)√ãùÏˇˇˇã√ËxÊ÷ˇ¬ Ë`˛ˇãŒËÕ  PËS Ãêêj∏:1ËVË÷ˇˇuãMËY˜ˇˇÉ•¸ˇˇˇ ã¯âΩÏˇˇˇãã±ƒ   ãŒˇx}3ãœˇ÷ã»˜Ÿ…˜—Å·@ ÄÎ/ãµ‰ˇˇˇVË∫ âÖËˇˇˇÖˆtãŒË	˛ˇ∏-s)√ãΩÏˇˇˇãçËˇˇˇÉç¸ˇˇˇˇÖ…tãQã∞¿   ãŒˇx}3ãœˇ÷3¿Ë¿Â÷ˇ¬ êêêêêêêêêêêêêUãÏˇuãMË≤ˆˇˇ3¿]¬ êêêêêêêêêêêêj∏Lˆ0ËÂ÷ˇã˘âΩˇˇˇˇuË4  É•¸ˇˇˇ ç∑∞   jpj V«@§ˇ∞r3ãEÉƒ«p   âá¥   ËÄÛˇˇÖ¿t
Åè¥      çá   «á¿   êã)âá‰   3…«áÄ   x  «áË     fâã«Ë˚‰÷ˇ¬ êêêêêêêêUãÏVãÒË5   ˆEtˆEu	Vˇ(t3Îh(  VË‘‹ˇYYã∆^]¬ êêêêêêêêêêêêVãÒãé  «@§Ë÷ «¿öãŒ^ÈÓc¸ˇêêêêêêêêêêêêêêUãÏSã]VãuWjXÉ> uãUÉ# h   âË ä€ˇYâãMã;ã;¯uLã6¡‡â3…jZ˜‚ê¡˜Ÿ»QË°ä€ˇãMãUâãã¡·Q¡‚ã»VËnp€ˇã»ËáL‹ˇVˇ(t3ã;Éƒãu¡Á>ãu••••ˇ_^[]¬ êêêêêêêêêêêhP  ∏x:1Ëõ÷ˇã˘3…É}ãŸâç§˝ˇˇãÒâù∞˝ˇˇâµ¨˝ˇˇuÅè¥    0  Èﬂ  É}Ö’  Åè¥      çÖ®˝ˇˇPh  QQh   Äˇp3Ö¿Ö™  çÖ¿˝ˇˇPjj h «ˇµ®˝ˇˇˇp3Ö¿Öz  h  çÖ‰˝ˇˇPj ˇµ¿˝ˇˇˇ$p3Ö¿ÖL  3ˆçÖ∏˝ˇˇCPh  VçÖ‰˝ˇˇPˇµ¿˝ˇˇˇp3Ö¿ÖÙ   çÖ¥˝ˇˇPh  VhÏ…ˇµ∏˝ˇˇˇp3Ö¿t&çÖ¥˝ˇˇPh  Vh@y)ˇµ∏˝ˇˇˇp3Ö¿Ö¨   ˇµ¥˝ˇˇˇ p3çÖ¥˝ˇˇPh  VhTy)ˇµ∏˝ˇˇˇp3Ö¿trçÖ‰˝ˇˇPççº˝ˇˇËƒm‹ˇçÖ‘˝ˇˇâµ¸ˇˇˇPˇµº˝ˇˇˇ{3çÖ‘˝ˇˇãœPçÖ§˝ˇˇPçÖ¨˝ˇˇPçÖ∞˝ˇˇPË∏˝ˇˇˇµ∏˝ˇˇˇ p3Éç¸ˇˇˇˇãçº˝ˇˇçâˇˇˇË:Ü€ˇˇµ¥˝ˇˇˇ p3h  çÖ‰˝ˇˇPSˇµ¿˝ˇˇˇ$p3Ö¿Ñ¬˛ˇˇãù∞˝ˇˇãµ¨˝ˇˇˇµ¿˝ˇˇˇ p3ˇµ®˝ˇˇˇ p3ãáÏ   âÖ¥˝ˇˇãá   âÖ∏˝ˇˇÖ€tâü   â∑Ï   ãã∞|  ãŒˇx}3ãœˇ÷ãâµ¿˝ˇˇÈI  ãœË#  É¯Ö_  9EÖV  ˇ∑‰   É•º˝ˇˇ çç∞˝ˇˇËôl‹ˇ3ˆçÖƒ˝ˇˇFPâµ¸ˇˇˇˇµ∞˝ˇˇˇê{3Ö¿Ö≠   hÏÙ2çç®˝ˇˇËÅ€ˇçÖƒ˝ˇˇ∆Ö¸ˇˇˇPçÖ¨˝ˇˇPËã˛ˇ∆Ö¸ˇˇˇçÖ®˝ˇˇˇµ¨˝ˇˇhhy)PË≠ê‹ˇÉƒçÖ§˝ˇˇPVãµ®˝ˇˇj Vh   Äˇp3Ö¿uˇµ§˝ˇˇˇ p3«Öº˝ˇˇ   ãç¨˝ˇˇçâˇˇˇËπÑ€ˇçéˇˇˇ∆Ö¸ˇˇˇËßÑ€ˇÉΩº˝ˇˇ uVjˇjhÑÒ  Ë
ô¯ˇÉ¯u>Éç¸ˇˇˇˇãç∞˝ˇˇçâˇˇˇËsÑ€ˇãã∞|  ãŒˇx}3ãœˇ÷ãâÖ¿˝ˇˇÉ˛u!È≠˛ˇˇj^Îãµ¿˝ˇˇãç∞˝ˇˇçâˇˇˇË1Ñ€ˇSˇ(t3ãÖ¥˝ˇˇâáÏ   ãÖ∏˝ˇˇâá   ã∆YË—ﬂ÷ˇ¬ êO l e 1 C l a s s   D o c O b j e c t   C L S I D \ % T s \ D o c O b j e c t   VWã˘Ë«e¸ˇâá∏   çá∞   Pˇ‰—3PãœË\  ãœãË„e¸ˇ_ã∆^√êêêêêêêêêêêêêêãÅ¥   ®t
®j Xï¿@√3¿√êêêêêêêêêUãÏSVWãÒË”ˇˇˇã}ãœj j jÉËt!ÉËtçÜ‘   PËBäˇˇÎçÜ   PËtâˇˇÎht√çÜ   PË°àˇˇãÿÖ€t0ˆÜ¥   t'ˇ∂  ãœËµòˇˇÖ¿u@Îãjãp\ãŒˇx}3ãœˇ÷ã√_^[]¬ êêj∏‹:1Ë$ﬁ÷ˇãŸâùËˇˇˇˇuËD  É•¸ˇˇˇ çÉ∞   hà   j P«H¢ˇ∞r3ãMÉƒÖ…tãÒçª‘   ••••ã}ç≥‘   ãEâÉ¥   3¿«É∞   à   «É¿   êã)«ÉÄ   x  ãWTÉ˙î¿âÉ  ãG0âÉ  