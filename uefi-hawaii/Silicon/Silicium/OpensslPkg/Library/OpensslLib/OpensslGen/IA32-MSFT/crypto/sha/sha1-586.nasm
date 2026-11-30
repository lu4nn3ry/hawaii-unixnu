%ifidn __OUTPUT_FORMAT__,obj
section code    use32 class=code align=64
%elifidn __OUTPUT_FORMAT__,win32
$@feat.00 equ 1
section .text   code align=64
%else
section .text   code
%endif
;extern _OPENSSL_ia32cap_P
global  _sha1_block_data_order
align   16
_sha1_block_data_order:
L$_sha1_block_data_order_begin:
        push    ebp
        push    ebx
        push    esi
        push    edi
        call    L$000pic_point
L$000pic_point:
        pop     ebp
        lea     esi,[_OPENSSL_ia32cap_P]
        lea     ebp,[(L$K_XX_XX-L$000pic_point)+ebp]
        mov     eax,DWORD [esi]
        mov     edx,DWORD [4+esi]
        test    edx,512
        jz      NEAR L$001x86
        mov     ecx,DWORD [8+esi]
        test    eax,16777216
        jz      NEAR L$001x86
        test    ecx,536870912
        jnz     NEAR L$shaext_shortcut
        and     edx,268435456
        and     eax,1073741824
        or      eax,edx
        cmp     eax,1342177280
        je      NEAR L$avx_shortcut
        jmp     NEAR L$ssse3_shortcut
align   16
L$001x86:
        mov     ebp,DWORD [20+esp]
        mov     esi,DWORD [24+esp]
        mov     eax,DWORD [28+esp]
        sub     esp,76
        shl     eax,6
        add     eax,esi
        mov     DWORD [104+esp],eax
        mov     edi,DWORD [16+ebp]
        jmp     NEAR L$002loop
align   16
L$002loop:
        mov     eax,DWORD [esi]
        mov     ebx,DWORD [4+esi]
        mov     ecx,DWORD [8+esi]
        mov     edx,DWORD [12+esi]
        bswap   eax
        bswap   ebx
        bswap   ecx
        bswap   edx
        mov     DWORD [esp],eax
        mov     DWORD [4+esp],ebx
        mov     DWORD [8+esp],ecx
        mov     DWORD [12+esp],edx
        mov     eax,DWORD [16+esi]
        mov     ebx,DWORD [20+esi]
        mov     ecx,DWORD [24+esi]
        mov     edx,DWORD [28+esi]
        bswap   eax
        bswap   ebx
        bswap   ecx
        bswap   edx
        mov     DWORD [16+esp],eax
        mov     DWORD [20+esp],ebx
        mov     DWORD [24+esp],ecx
        mov     DWORD [28+esp],edx
        mov     eax,DWORD [32+esi]
        mov     ebx,DWORD [36+esi]
        mov     ecx,DWORD [40+esi]
        mov     edx,DWORD [44+esi]
        bswap   eax
        bswap   ebx
        bswap   ecx
        bswap   edx
        mov     DWORD [32+esp],eax
        mov     DWORD [36+esp],ebx
        mov     DWORD [40+esp],ecx
        mov     DWORD [44+esp],edx
        mov     eax,DWORD [48+esi]
        mov     ebx,DWORD [52+esi]
        mov     ecx,DWORD [56+esi]
        mov     edx,DWORD [60+esi]
        bswap   eax
        bswap   ebx
        bswap   ecx
        bswap   edx
        mov     DWORD [48+esp],eax
        mov     DWORD [52+esp],ebx
        mov     DWORD [56+esp],ecx
        mov     DWORD [60+esp],edx
        mov     DWORD [100+esp],esi
        mov     eax,DWORD [ebp]
        mov     ebx,DWORD [4+ebp]
        mov     ecx,DWORD [8+ebp]
        mov     edx,DWORD [12+ebp]
        ; 00_15 0
        mov     esi,ecx
        mov     ebp,eax
        rol     ebp,5
        xor     esi,edx
        add     ebp,edi
        mov     edi,DWORD [esp]
        and     esi,ebx
        ror     ebx,2
        xor     esi,edx
        lea     ebp,[1518500249+edi*1+ebp]
        add     ebp,esi
        ; 00_15 1
        mov     edi,ebx
        mov     esi,ebp
        rol     ebp,5
        xor     edi,ecx
        add     ebp,edx
        mov     edx,DWORD [4+esp]
        and     edi,eax
        ror     eax,2
        xor     edi,ecx
        lea     ebp,[1518500249+edx*1+ebp]
        add     ebp,edi
        ; 00_15 2
        mov     edx,eax
        mov     edi,ebp
        rol     ebp,5
        xor     edx,ebx
        add     ebp,ecx
        mov     ecx,DWORD [8+esp]
        and     edx,esi
        ror     esi,2
        xor     edx,ebx
        lea     ebp,[1518500249+ecx*1+ebp]
        add     ebp,edx
        ; 00_15 3
        mov     ecx,esi
        mov     edx,ebp
        rol     ebp,5
        xor     ecx,eax
        add     ebp,ebx
        mov     ebx,DWORD [12+esp]
        and     ecx,edi
        ror     edi,2
        xor     ecx,eax
        lea     ebp,[1518500249+ebx*1+ebp]
        add     ebp,ecx
        ; 00_15 4
        mov     ebx,edi
        mov     ecx,ebp
        rol     ebp,5
        xor     ebx,esi
        add     ebp,eax
        mov     eax,DWORD [16+esp]
        and     ebx,edx
        ror     edx,2
        xor     ebx,esi
        lea     ebp,[1518500249+eax*1+ebp]
        add     ebp,ebx
        ; 00_15 5
        mov     eax,edx
        mov     ebx,ebp
        rol     ebp,5
        xor     eax,edi
        add     ebp,esi
        mov     esi,DWORD [20+esp]
        and     eax,ecx
        ror     ecx,2
        xor     eax,edi
        lea     ebp,[1518500249+esi*1+ebp]
        add     ebp,eax
        ; 00_15 6
        mov     esi,ecx
        mov     eax,ebp
        rol     ebp,5
        xor     esi,edx
        add     ebp,edi
        mov     edi,DWORD [24+esp]
        and     esi,ebx
        ror     ebx,2
        xor     esi,edx
        lea     ebp,[1518500249+edi*1+ebp]
        add     ebp,esi
        ; 00_15 7
        mov     edi,ebx
        mov     esi,ebp
        rol     ebp,5
        xor     edi,ecx
        add     ebp,edx
        mov     edx,DWORD [28+esp]
        and     edi,eax
        ror     eax,2
        xor     edi,ecx
        lea     ebp,[1518500249+edx*1+ebp]
        add     ebp,edi
        ; 00_15 8
        mov     edx,eax
        mov     edi,ebp
        rol     ebp,5
        xor     edx,ebx
        add     ebp,ecx
        mov     ecx,DWORD [32+esp]
        and     edx,esi
        ror     esi,2
        xor     edx,ebx
        lea     ebp,[1518500249+ecx*1+ebp]
        add     ebp,edx
        ; 00_15 9
        mov     ecx,esi
        mov     edx,ebp
        rol     ebp,5
        xor     ecx,eax
        add     ebp,ebx
        mov     ebx,DWORD [36+esp]
        and     ecx,edi
        ror     edi,2
        xor     ecx,eax
        lea     ebp,[1518500249+ebx*1+ebp]
        add     ebp,ecx
        ; 00_15 10
        mov     ebx,edi
        mov     ecx,ebp
        rol     ebp,5
        xor     ebx,esi
        add     ebp,eax
        mov     eax,DWORD [40+esp]
        and     ebx,edx
        ror     edx,2
        xor     ebx,esi
        lea     ebp,[1518500249+eax*1+ebp]
        add     ebp,ebx
        ; 00_15 11
        mov     eax,edx
        mov     ebx,ebp
        rol     ebp,5
        xor     eax,edi
        add     ebp,esi
        mov     esi,DWORD [44+esp]
        and     eax,ecx
        ror     ecx,2
        xor     eax,edi
        lea     ebp,[1518500249+esi*1+ebp]
        add     ebp,eax
        ; 00_15 12
        mov     esi,ecx
        mov     eax,ebp
        rol     ebp,5
        xor     esi,edx
        add     ebp,edi
        mov     edi,DWORD [48+esp]
        and     esi,ebx
        ror     ebx,2
        xor     esi,edx
        lea     ebp,[1518500249+edi*1+ebp]
        add     ebp,esi
        ; 00_15 13
        mov     edi,ebx
        mov     esi,ebp
        rol     ebp,5
        xor     edi,ecx
        add     ebp,edx
        mov     edx,DWORD [52+esp]
        and     edi,eax
        ror     eax,2
        xor     edi,ecx
        lea     ebp,[1518500249+edx*1+ebp]
        add     ebp,edi
        ; 00_15 14
        mov     edx,eax
        mov     edi,ebp
        rol     ebp,5
        xor     edx,ebx
        add     ebp,ecx
        mov     ecx,DWORD [56+esp]
        and     edx,esi
        ror     esi,2
        xor     edx,ebx
        lea     ebp,[1518500249+ecx*1+ebp]
        add     ebp,edx
        ; 00_15 15
        mov     ecx,esi
        mov     edx,ebp
        rol     ebp,5
        xor     ecx,eax
        add     ebp,ebx
        mov     ebx,DWORD [60+esp]
        and     ecx,edi
        ror     edi,2
        xor     ecx,eax
        lea     ebp,[1518500249+ebx*1+ebp]
        mov     ebx,DWORD [esp]
        add     ecx,ebp
        ; 16_19 16
        mov     ebp,edi
        xor     ebx,DWORD [8+esp]
        xor     ebp,esi
        xor     ebx,DWORD [32+esp]
        and     ebp,edx
        xor     ebx,DWORD [52+esp]
        rol     ebx,1
        xor     ebp,esi
        add     eax,ebp
        mov     ebp,ecx
        ror     edx,2
        mov     DWORD [esp],ebx
        rol     ebp,5
        lea     ebx,[1518500249+eax*1+ebx]
        mov     eax,DWORD [4+esp]
        add     ebx,ebp
        ; 16_19 17
        mov     ebp,edx
        xor     eax,DWORD [12+esp]
        xor     ebp,edi
        xor     eax,DWORD [36+esp]
        and     ebp,ecx
        xor     eax,DWORD [56+esp]
        rol     eax,1
        xor     ebp,edi
        add     esi,ebp
        mov     ebp,ebx
        ror     ecx,2
        mov     DWORD [4+esp],eax
        rol     ebp,5
        lea     eax,[1518500249+esi*1+eax]
        mov     esi,DWORD [8+esp]
        add     eax,ebp
        ; 16_19 18
        mov     ebp,ecx
        xor     esi,DWORD [16+esp]
        xor     ebp,edx
        xor     esi,DWORD [40+esp]
        and     ebp,ebx
        xor     esi,DWORD [60+esp]
        rol     esi,1
        xor     ebp,edx
        add     edi,ebp
        mov     ebp,eax
        ror     ebx,2
        mov     DWORD [8+esp],esi
        rol     ebp,5
        lea     esi,[1518500249+edi*1+esi]
        mov     edi,DWORD [12+esp]
        add     esi,ebp
        ; 16_19 19
        mov     ebp,ebx
        xor     edi,DWORD [20+esp]
        xor     ebp,ecx
        xor     edi,DWORD [44+esp]
        and     ebp,eax
        xor     edi,DWORD [esp]
        rol     edi,1
        xor     ebp,ecx
        add     edx,ebp
        mov     ebp,esi
        ror     eax,2
        mov     DWORD [12+esp],edi
        rol     ebp,5
        lea     edi,[1518500249+edx*1+edi]
        mov     edx,DWORD [16+esp]
        add     edi,ebp
        ; 20_39 20
        mov     ebp,esi
        xor     edx,DWORD [24+esp]
        xor     ebp,eax
        xor     edx,DWORD [48+esp]
        xor     ebp,ebx
        xor     edx,DWORD [4+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [16+esp],edx
        lea     edx,[1859775393+ecx*1+edx]
        mov     ecx,DWORD [20+esp]
        add     edx,ebp
        ; 20_39 21
        mov     ebp,edi
        xor     ecx,DWORD [28+esp]
        xor     ebp,esi
        xor     ecx,DWORD [52+esp]
        xor     ebp,eax
        xor     ecx,DWORD [8+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [20+esp],ecx
        lea     ecx,[1859775393+ebx*1+ecx]
        mov     ebx,DWORD [24+esp]
        add     ecx,ebp
        ; 20_39 22
        mov     ebp,edx
        xor     ebx,DWORD [32+esp]
        xor     ebp,edi
        xor     ebx,DWORD [56+esp]
        xor     ebp,esi
        xor     ebx,DWORD [12+esp]
        rol     ebx,1
        add     eax,ebp
        ror     edx,2
        mov     ebp,ecx
        rol     ebp,5
        mov     DWORD [24+esp],ebx
        lea     ebx,[1859775393+eax*1+ebx]
        mov     eax,DWORD [28+esp]
        add     ebx,ebp
        ; 20_39 23
        mov     ebp,ecx
        xor     eax,DWORD [36+esp]
        xor     ebp,edx
        xor     eax,DWORD [60+esp]
        xor     ebp,edi
        xor     eax,DWORD [16+esp]
        rol     eax,1
        add     esi,ebp
        ror     ecx,2
        mov     ebp,ebx
        rol     ebp,5
        mov     DWORD [28+esp],eax
        lea     eax,[1859775393+esi*1+eax]
        mov     esi,DWORD [32+esp]
        add     eax,ebp
        ; 20_39 24
        mov     ebp,ebx
        xor     esi,DWORD [40+esp]
        xor     ebp,ecx
        xor     esi,DWORD [esp]
        xor     ebp,edx
        xor     esi,DWORD [20+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        mov     DWORD [32+esp],esi
        lea     esi,[1859775393+edi*1+esi]
        mov     edi,DWORD [36+esp]
        add     esi,ebp
        ; 20_39 25
        mov     ebp,eax
        xor     edi,DWORD [44+esp]
        xor     ebp,ebx
        xor     edi,DWORD [4+esp]
        xor     ebp,ecx
        xor     edi,DWORD [24+esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        mov     DWORD [36+esp],edi
        lea     edi,[1859775393+edx*1+edi]
        mov     edx,DWORD [40+esp]
        add     edi,ebp
        ; 20_39 26
        mov     ebp,esi
        xor     edx,DWORD [48+esp]
        xor     ebp,eax
        xor     edx,DWORD [8+esp]
        xor     ebp,ebx
        xor     edx,DWORD [28+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [40+esp],edx
        lea     edx,[1859775393+ecx*1+edx]
        mov     ecx,DWORD [44+esp]
        add     edx,ebp
        ; 20_39 27
        mov     ebp,edi
        xor     ecx,DWORD [52+esp]
        xor     ebp,esi
        xor     ecx,DWORD [12+esp]
        xor     ebp,eax
        xor     ecx,DWORD [32+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [44+esp],ecx
        lea     ecx,[1859775393+ebx*1+ecx]
        mov     ebx,DWORD [48+esp]
        add     ecx,ebp
        ; 20_39 28
        mov     ebp,edx
        xor     ebx,DWORD [56+esp]
        xor     ebp,edi
        xor     ebx,DWORD [16+esp]
        xor     ebp,esi
        xor     ebx,DWORD [36+esp]
        rol     ebx,1
        add     eax,ebp
        ror     edx,2
        mov     ebp,ecx
        rol     ebp,5
        mov     DWORD [48+esp],ebx
        lea     ebx,[1859775393+eax*1+ebx]
        mov     eax,DWORD [52+esp]
        add     ebx,ebp
        ; 20_39 29
        mov     ebp,ecx
        xor     eax,DWORD [60+esp]
        xor     ebp,edx
        xor     eax,DWORD [20+esp]
        xor     ebp,edi
        xor     eax,DWORD [40+esp]
        rol     eax,1
        add     esi,ebp
        ror     ecx,2
        mov     ebp,ebx
        rol     ebp,5
        mov     DWORD [52+esp],eax
        lea     eax,[1859775393+esi*1+eax]
        mov     esi,DWORD [56+esp]
        add     eax,ebp
        ; 20_39 30
        mov     ebp,ebx
        xor     esi,DWORD [esp]
        xor     ebp,ecx
        xor     esi,DWORD [24+esp]
        xor     ebp,edx
        xor     esi,DWORD [44+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        mov     DWORD [56+esp],esi
        lea     esi,[1859775393+edi*1+esi]
        mov     edi,DWORD [60+esp]
        add     esi,ebp
        ; 20_39 31
        mov     ebp,eax
        xor     edi,DWORD [4+esp]
        xor     ebp,ebx
        xor     edi,DWORD [28+esp]
        xor     ebp,ecx
        xor     edi,DWORD [48+esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        mov     DWORD [60+esp],edi
        lea     edi,[1859775393+edx*1+edi]
        mov     edx,DWORD [esp]
        add     edi,ebp
        ; 20_39 32
        mov     ebp,esi
        xor     edx,DWORD [8+esp]
        xor     ebp,eax
        xor     edx,DWORD [32+esp]
        xor     ebp,ebx
        xor     edx,DWORD [52+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [esp],edx
        lea     edx,[1859775393+ecx*1+edx]
        mov     ecx,DWORD [4+esp]
        add     edx,ebp
        ; 20_39 33
        mov     ebp,edi
        xor     ecx,DWORD [12+esp]
        xor     ebp,esi
        xor     ecx,DWORD [36+esp]
        xor     ebp,eax
        xor     ecx,DWORD [56+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [4+esp],ecx
        lea     ecx,[1859775393+ebx*1+ecx]
        mov     ebx,DWORD [8+esp]
        add     ecx,ebp
        ; 20_39 34
        mov     ebp,edx
        xor     ebx,DWORD [16+esp]
        xor     ebp,edi
        xor     ebx,DWORD [40+esp]
        xor     ebp,esi
        xor     ebx,DWORD [60+esp]
        rol     ebx,1
        add     eax,ebp
        ror     edx,2
        mov     ebp,ecx
        rol     ebp,5
        mov     DWORD [8+esp],ebx
        lea     ebx,[1859775393+eax*1+ebx]
        mov     eax,DWORD [12+esp]
        add     ebx,ebp
        ; 20_39 35
        mov     ebp,ecx
        xor     eax,DWORD [20+esp]
        xor     ebp,edx
        xor     eax,DWORD [44+esp]
        xor     ebp,edi
        xor     eax,DWORD [esp]
        rol     eax,1
        add     esi,ebp
        ror     ecx,2
        mov     ebp,ebx
        rol     ebp,5
        mov     DWORD [12+esp],eax
        lea     eax,[1859775393+esi*1+eax]
        mov     esi,DWORD [16+esp]
        add     eax,ebp
        ; 20_39 36
        mov     ebp,ebx
        xor     esi,DWORD [24+esp]
        xor     ebp,ecx
        xor     esi,DWORD [48+esp]
        xor     ebp,edx
        xor     esi,DWORD [4+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        mov     DWORD [16+esp],esi
        lea     esi,[1859775393+edi*1+esi]
        mov     edi,DWORD [20+esp]
        add     esi,ebp
        ; 20_39 37
        mov     ebp,eax
        xor     edi,DWORD [28+esp]
        xor     ebp,ebx
        xor     edi,DWORD [52+esp]
        xor     ebp,ecx
        xor     edi,DWORD [8+esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        mov     DWORD [20+esp],edi
        lea     edi,[1859775393+edx*1+edi]
        mov     edx,DWORD [24+esp]
        add     edi,ebp
        ; 20_39 38
        mov     ebp,esi
        xor     edx,DWORD [32+esp]
        xor     ebp,eax
        xor     edx,DWORD [56+esp]
        xor     ebp,ebx
        xor     edx,DWORD [12+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [24+esp],edx
        lea     edx,[1859775393+ecx*1+edx]
        mov     ecx,DWORD [28+esp]
        add     edx,ebp
        ; 20_39 39
        mov     ebp,edi
        xor     ecx,DWORD [36+esp]
        xor     ebp,esi
        xor     ecx,DWORD [60+esp]
        xor     ebp,eax
        xor     ecx,DWORD [16+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [28+esp],ecx
        lea     ecx,[1859775393+ebx*1+ecx]
        mov     ebx,DWORD [32+esp]
        add     ecx,ebp
        ; 40_59 40
        mov     ebp,edi
        xor     ebx,DWORD [40+esp]
        xor     ebp,esi
        xor     ebx,DWORD [esp]
        and     ebp,edx
        xor     ebx,DWORD [20+esp]
        rol     ebx,1
        add     ebp,eax
        ror     edx,2
        mov     eax,ecx
        rol     eax,5
        mov     DWORD [32+esp],ebx
        lea     ebx,[2400959708+ebp*1+ebx]
        mov     ebp,edi
        add     ebx,eax
        and     ebp,esi
        mov     eax,DWORD [36+esp]
        add     ebx,ebp
        ; 40_59 41
        mov     ebp,edx
        xor     eax,DWORD [44+esp]
        xor     ebp,edi
        xor     eax,DWORD [4+esp]
        and     ebp,ecx
        xor     eax,DWORD [24+esp]
        rol     eax,1
        add     ebp,esi
        ror     ecx,2
        mov     esi,ebx
        rol     esi,5
        mov     DWORD [36+esp],eax
        lea     eax,[2400959708+ebp*1+eax]
        mov     ebp,edx
        add     eax,esi
        and     ebp,edi
        mov     esi,DWORD [40+esp]
        add     eax,ebp
        ; 40_59 42
        mov     ebp,ecx
        xor     esi,DWORD [48+esp]
        xor     ebp,edx
        xor     esi,DWORD [8+esp]
        and     ebp,ebx
        xor     esi,DWORD [28+esp]
        rol     esi,1
        add     ebp,edi
        ror     ebx,2
        mov     edi,eax
        rol     edi,5
        mov     DWORD [40+esp],esi
        lea     esi,[2400959708+ebp*1+esi]
        mov     ebp,ecx
        add     esi,edi
        and     ebp,edx
        mov     edi,DWORD [44+esp]
        add     esi,ebp
        ; 40_59 43
        mov     ebp,ebx
        xor     edi,DWORD [52+esp]
        xor     ebp,ecx
        xor     edi,DWORD [12+esp]
        and     ebp,eax
        xor     edi,DWORD [32+esp]
        rol     edi,1
        add     ebp,edx
        ror     eax,2
        mov     edx,esi
        rol     edx,5
        mov     DWORD [44+esp],edi
        lea     edi,[2400959708+ebp*1+edi]
        mov     ebp,ebx
        add     edi,edx
        and     ebp,ecx
        mov     edx,DWORD [48+esp]
        add     edi,ebp
        ; 40_59 44
        mov     ebp,eax
        xor     edx,DWORD [56+esp]
        xor     ebp,ebx
        xor     edx,DWORD [16+esp]
        and     ebp,esi
        xor     edx,DWORD [36+esp]
        rol     edx,1
        add     ebp,ecx
        ror     esi,2
        mov     ecx,edi
        rol     ecx,5
        mov     DWORD [48+esp],edx
        lea     edx,[2400959708+ebp*1+edx]
        mov     ebp,eax
        add     edx,ecx
        and     ebp,ebx
        mov     ecx,DWORD [52+esp]
        add     edx,ebp
        ; 40_59 45
        mov     ebp,esi
        xor     ecx,DWORD [60+esp]
        xor     ebp,eax
        xor     ecx,DWORD [20+esp]
        and     ebp,edi
        xor     ecx,DWORD [40+esp]
        rol     ecx,1
        add     ebp,ebx
        ror     edi,2
        mov     ebx,edx
        rol     ebx,5
        mov     DWORD [52+esp],ecx
        lea     ecx,[2400959708+ebp*1+ecx]
        mov     ebp,esi
        add     ecx,ebx
        and     ebp,eax
        mov     ebx,DWORD [56+esp]
        add     ecx,ebp
        ; 40_59 46
        mov     ebp,edi
        xor     ebx,DWORD [esp]
        xor     ebp,esi
        xor     ebx,DWORD [24+esp]
        and     ebp,edx
        xor     ebx,DWORD [44+esp]
        rol     ebx,1
        add     ebp,eax
        ror     edx,2
        mov     eax,ecx
        rol     eax,5
        mov     DWORD [56+esp],ebx
        lea     ebx,[2400959708+ebp*1+ebx]
        mov     ebp,edi
        add     ebx,eax
        and     ebp,esi
        mov     eax,DWORD [60+esp]
        add     ebx,ebp
        ; 40_59 47
        mov     ebp,edx
        xor     eax,DWORD [4+esp]
        xor     ebp,edi
        xor     eax,DWORD [28+esp]
        and     ebp,ecx
        xor     eax,DWORD [48+esp]
        rol     eax,1
        add     ebp,esi
        ror     ecx,2
        mov     esi,ebx
        rol     esi,5
        mov     DWORD [60+esp],eax
        lea     eax,[2400959708+ebp*1+eax]
        mov     ebp,edx
        add     eax,esi
        and     ebp,edi
        mov     esi,DWORD [esp]
        add     eax,ebp
        ; 40_59 48
        mov     ebp,ecx
        xor     esi,DWORD [8+esp]
        xor     ebp,edx
        xor     esi,DWORD [32+esp]
        and     ebp,ebx
        xor     esi,DWORD [52+esp]
        rol     esi,1
        add     ebp,edi
        ror     ebx,2
        mov     edi,eax
        rol     edi,5
        mov     DWORD [esp],esi
        lea     esi,[2400959708+ebp*1+esi]
        mov     ebp,ecx
        add     esi,edi
        and     ebp,edx
        mov     edi,DWORD [4+esp]
        add     esi,ebp
        ; 40_59 49
        mov     ebp,ebx
        xor     edi,DWORD [12+esp]
        xor     ebp,ecx
        xor     edi,DWORD [36+esp]
        and     ebp,eax
        xor     edi,DWORD [56+esp]
        rol     edi,1
        add     ebp,edx
        ror     eax,2
        mov     edx,esi
        rol     edx,5
        mov     DWORD [4+esp],edi
        lea     edi,[2400959708+ebp*1+edi]
        mov     ebp,ebx
        add     edi,edx
        and     ebp,ecx
        mov     edx,DWORD [8+esp]
        add     edi,ebp
        ; 40_59 50
        mov     ebp,eax
        xor     edx,DWORD [16+esp]
        xor     ebp,ebx
        xor     edx,DWORD [40+esp]
        and     ebp,esi
        xor     edx,DWORD [60+esp]
        rol     edx,1
        add     ebp,ecx
        ror     esi,2
        mov     ecx,edi
        rol     ecx,5
        mov     DWORD [8+esp],edx
        lea     edx,[2400959708+ebp*1+edx]
        mov     ebp,eax
        add     edx,ecx
        and     ebp,ebx
        mov     ecx,DWORD [12+esp]
        add     edx,ebp
        ; 40_59 51
        mov     ebp,esi
        xor     ecx,DWORD [20+esp]
        xor     ebp,eax
        xor     ecx,DWORD [44+esp]
        and     ebp,edi
        xor     ecx,DWORD [esp]
        rol     ecx,1
        add     ebp,ebx
        ror     edi,2
        mov     ebx,edx
        rol     ebx,5
        mov     DWORD [12+esp],ecx
        lea     ecx,[2400959708+ebp*1+ecx]
        mov     ebp,esi
        add     ecx,ebx
        and     ebp,eax
        mov     ebx,DWORD [16+esp]
        add     ecx,ebp
        ; 40_59 52
        mov     ebp,edi
        xor     ebx,DWORD [24+esp]
        xor     ebp,esi
        xor     ebx,DWORD [48+esp]
        and     ebp,edx
        xor     ebx,DWORD [4+esp]
        rol     ebx,1
        add     ebp,eax
        ror     edx,2
        mov     eax,ecx
        rol     eax,5
        mov     DWORD [16+esp],ebx
        lea     ebx,[2400959708+ebp*1+ebx]
        mov     ebp,edi
        add     ebx,eax
        and     ebp,esi
        mov     eax,DWORD [20+esp]
        add     ebx,ebp
        ; 40_59 53
        mov     ebp,edx
        xor     eax,DWORD [28+esp]
        xor     ebp,edi
        xor     eax,DWORD [52+esp]
        and     ebp,ecx
        xor     eax,DWORD [8+esp]
        rol     eax,1
        add     ebp,esi
        ror     ecx,2
        mov     esi,ebx
        rol     esi,5
        mov     DWORD [20+esp],eax
        lea     eax,[2400959708+ebp*1+eax]
        mov     ebp,edx
        add     eax,esi
        and     ebp,edi
        mov     esi,DWORD [24+esp]
        add     eax,ebp
        ; 40_59 54
        mov     ebp,ecx
        xor     esi,DWORD [32+esp]
        xor     ebp,edx
        xor     esi,DWORD [56+esp]
        and     ebp,ebx
        xor     esi,DWORD [12+esp]
        rol     esi,1
        add     ebp,edi
        ror     ebx,2
        mov     edi,eax
        rol     edi,5
        mov     DWORD [24+esp],esi
        lea     esi,[2400959708+ebp*1+esi]
        mov     ebp,ecx
        add     esi,edi
        and     ebp,edx
        mov     edi,DWORD [28+esp]
        add     esi,ebp
        ; 40_59 55
        mov     ebp,ebx
        xor     edi,DWORD [36+esp]
        xor     ebp,ecx
        xor     edi,DWORD [60+esp]
        and     ebp,eax
        xor     edi,DWORD [16+esp]
        rol     edi,1
        add     ebp,edx
        ror     eax,2
        mov     edx,esi
        rol     edx,5
        mov     DWORD [28+esp],edi
        lea     edi,[2400959708+ebp*1+edi]
        mov     ebp,ebx
        add     edi,edx
        and     ebp,ecx
        mov     edx,DWORD [32+esp]
        add     edi,ebp
        ; 40_59 56
        mov     ebp,eax
        xor     edx,DWORD [40+esp]
        xor     ebp,ebx
        xor     edx,DWORD [esp]
        and     ebp,esi
        xor     edx,DWORD [20+esp]
        rol     edx,1
        add     ebp,ecx
        ror     esi,2
        mov     ecx,edi
        rol     ecx,5
        mov     DWORD [32+esp],edx
        lea     edx,[2400959708+ebp*1+edx]
        mov     ebp,eax
        add     edx,ecx
        and     ebp,ebx
        mov     ecx,DWORD [36+esp]
        add     edx,ebp
        ; 40_59 57
        mov     ebp,esi
        xor     ecx,DWORD [44+esp]
        xor     ebp,eax
        xor     ecx,DWORD [4+esp]
        and     ebp,edi
        xor     ecx,DWORD [24+esp]
        rol     ecx,1
        add     ebp,ebx
        ror     edi,2
        mov     ebx,edx
        rol     ebx,5
        mov     DWORD [36+esp],ecx
        lea     ecx,[2400959708+ebp*1+ecx]
        mov     ebp,esi
        add     ecx,ebx
        and     ebp,eax
        mov     ebx,DWORD [40+esp]
        add     ecx,ebp
        ; 40_59 58
        mov     ebp,edi
        xor     ebx,DWORD [48+esp]
        xor     ebp,esi
        xor     ebx,DWORD [8+esp]
        and     ebp,edx
        xor     ebx,DWORD [28+esp]
        rol     ebx,1
        add     ebp,eax
        ror     edx,2
        mov     eax,ecx
        rol     eax,5
        mov     DWORD [40+esp],ebx
        lea     ebx,[2400959708+ebp*1+ebx]
        mov     ebp,edi
        add     ebx,eax
        and     ebp,esi
        mov     eax,DWORD [44+esp]
        add     ebx,ebp
        ; 40_59 59
        mov     ebp,edx
        xor     eax,DWORD [52+esp]
        xor     ebp,edi
        xor     eax,DWORD [12+esp]
        and     ebp,ecx
        xor     eax,DWORD [32+esp]
        rol     eax,1
        add     ebp,esi
        ror     ecx,2
        mov     esi,ebx
        rol     esi,5
        mov     DWORD [44+esp],eax
        lea     eax,[2400959708+ebp*1+eax]
        mov     ebp,edx
        add     eax,esi
        and     ebp,edi
        mov     esi,DWORD [48+esp]
        add     eax,ebp
        ; 20_39 60
        mov     ebp,ebx
        xor     esi,DWORD [56+esp]
        xor     ebp,ecx
        xor     esi,DWORD [16+esp]
        xor     ebp,edx
        xor     esi,DWORD [36+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        mov     DWORD [48+esp],esi
        lea     esi,[3395469782+edi*1+esi]
        mov     edi,DWORD [52+esp]
        add     esi,ebp
        ; 20_39 61
        mov     ebp,eax
        xor     edi,DWORD [60+esp]
        xor     ebp,ebx
        xor     edi,DWORD [20+esp]
        xor     ebp,ecx
        xor     edi,DWORD [40+esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        mov     DWORD [52+esp],edi
        lea     edi,[3395469782+edx*1+edi]
        mov     edx,DWORD [56+esp]
        add     edi,ebp
        ; 20_39 62
        mov     ebp,esi
        xor     edx,DWORD [esp]
        xor     ebp,eax
        xor     edx,DWORD [24+esp]
        xor     ebp,ebx
        xor     edx,DWORD [44+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [56+esp],edx
        lea     edx,[3395469782+ecx*1+edx]
        mov     ecx,DWORD [60+esp]
        add     edx,ebp
        ; 20_39 63
        mov     ebp,edi
        xor     ecx,DWORD [4+esp]
        xor     ebp,esi
        xor     ecx,DWORD [28+esp]
        xor     ebp,eax
        xor     ecx,DWORD [48+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [60+esp],ecx
        lea     ecx,[3395469782+ebx*1+ecx]
        mov     ebx,DWORD [esp]
        add     ecx,ebp
        ; 20_39 64
        mov     ebp,edx
        xor     ebx,DWORD [8+esp]
        xor     ebp,edi
        xor     ebx,DWORD [32+esp]
        xor     ebp,esi
        xor     ebx,DWORD [52+esp]
        rol     ebx,1
        add     eax,ebp
        ror     edx,2
        mov     ebp,ecx
        rol     ebp,5
        mov     DWORD [esp],ebx
        lea     ebx,[3395469782+eax*1+ebx]
        mov     eax,DWORD [4+esp]
        add     ebx,ebp
        ; 20_39 65
        mov     ebp,ecx
        xor     eax,DWORD [12+esp]
        xor     ebp,edx
        xor     eax,DWORD [36+esp]
        xor     ebp,edi
        xor     eax,DWORD [56+esp]
        rol     eax,1
        add     esi,ebp
        ror     ecx,2
        mov     ebp,ebx
        rol     ebp,5
        mov     DWORD [4+esp],eax
        lea     eax,[3395469782+esi*1+eax]
        mov     esi,DWORD [8+esp]
        add     eax,ebp
        ; 20_39 66
        mov     ebp,ebx
        xor     esi,DWORD [16+esp]
        xor     ebp,ecx
        xor     esi,DWORD [40+esp]
        xor     ebp,edx
        xor     esi,DWORD [60+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        mov     DWORD [8+esp],esi
        lea     esi,[3395469782+edi*1+esi]
        mov     edi,DWORD [12+esp]
        add     esi,ebp
        ; 20_39 67
        mov     ebp,eax
        xor     edi,DWORD [20+esp]
        xor     ebp,ebx
        xor     edi,DWORD [44+esp]
        xor     ebp,ecx
        xor     edi,DWORD [esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        mov     DWORD [12+esp],edi
        lea     edi,[3395469782+edx*1+edi]
        mov     edx,DWORD [16+esp]
        add     edi,ebp
        ; 20_39 68
        mov     ebp,esi
        xor     edx,DWORD [24+esp]
        xor     ebp,eax
        xor     edx,DWORD [48+esp]
        xor     ebp,ebx
        xor     edx,DWORD [4+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [16+esp],edx
        lea     edx,[3395469782+ecx*1+edx]
        mov     ecx,DWORD [20+esp]
        add     edx,ebp
        ; 20_39 69
        mov     ebp,edi
        xor     ecx,DWORD [28+esp]
        xor     ebp,esi
        xor     ecx,DWORD [52+esp]
        xor     ebp,eax
        xor     ecx,DWORD [8+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [20+esp],ecx
        lea     ecx,[3395469782+ebx*1+ecx]
        mov     ebx,DWORD [24+esp]
        add     ecx,ebp
        ; 20_39 70
        mov     ebp,edx
        xor     ebx,DWORD [32+esp]
        xor     ebp,edi
        xor     ebx,DWORD [56+esp]
        xor     ebp,esi
        xor     ebx,DWORD [12+esp]
        rol     ebx,1
        add     eax,ebp
        ror     edx,2
        mov     ebp,ecx
        rol     ebp,5
        mov     DWORD [24+esp],ebx
        lea     ebx,[3395469782+eax*1+ebx]
        mov     eax,DWORD [28+esp]
        add     ebx,ebp
        ; 20_39 71
        mov     ebp,ecx
        xor     eax,DWORD [36+esp]
        xor     ebp,edx
        xor     eax,DWORD [60+esp]
        xor     ebp,edi
        xor     eax,DWORD [16+esp]
        rol     eax,1
        add     esi,ebp
        ror     ecx,2
        mov     ebp,ebx
        rol     ebp,5
        mov     DWORD [28+esp],eax
        lea     eax,[3395469782+esi*1+eax]
        mov     esi,DWORD [32+esp]
        add     eax,ebp
        ; 20_39 72
        mov     ebp,ebx
        xor     esi,DWORD [40+esp]
        xor     ebp,ecx
        xor     esi,DWORD [esp]
        xor     ebp,edx
        xor     esi,DWORD [20+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        mov     DWORD [32+esp],esi
        lea     esi,[3395469782+edi*1+esi]
        mov     edi,DWORD [36+esp]
        add     esi,ebp
        ; 20_39 73
        mov     ebp,eax
        xor     edi,DWORD [44+esp]
        xor     ebp,ebx
        xor     edi,DWORD [4+esp]
        xor     ebp,ecx
        xor     edi,DWORD [24+esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        mov     DWORD [36+esp],edi
        lea     edi,[3395469782+edx*1+edi]
        mov     edx,DWORD [40+esp]
        add     edi,ebp
        ; 20_39 74
        mov     ebp,esi
        xor     edx,DWORD [48+esp]
        xor     ebp,eax
        xor     edx,DWORD [8+esp]
        xor     ebp,ebx
        xor     edx,DWORD [28+esp]
        rol     edx,1
        add     ecx,ebp
        ror     esi,2
        mov     ebp,edi
        rol     ebp,5
        mov     DWORD [40+esp],edx
        lea     edx,[3395469782+ecx*1+edx]
        mov     ecx,DWORD [44+esp]
        add     edx,ebp
        ; 20_39 75
        mov     ebp,edi
        xor     ecx,DWORD [52+esp]
        xor     ebp,esi
        xor     ecx,DWORD [12+esp]
        xor     ebp,eax
        xor     ecx,DWORD [32+esp]
        rol     ecx,1
        add     ebx,ebp
        ror     edi,2
        mov     ebp,edx
        rol     ebp,5
        mov     DWORD [44+esp],ecx
        lea     ecx,[3395469782+ebx*1+ecx]
        mov     ebx,DWORD [48+esp]
        add     ecx,ebp
        ; 20_39 76
        mov     ebp,edx
        xor     ebx,DWORD [56+esp]
        xor     ebp,edi
        xor     ebx,DWORD [16+esp]
        xor     ebp,esi
        xor     ebx,DWORD [36+esp]
        rol     ebx,1
        add     eax,ebp
        ror     edx,2
        mov     ebp,ecx
        rol     ebp,5
        mov     DWORD [48+esp],ebx
        lea     ebx,[3395469782+eax*1+ebx]
        mov     eax,DWORD [52+esp]
        add     ebx,ebp
        ; 20_39 77
        mov     ebp,ecx
        xor     eax,DWORD [60+esp]
        xor     ebp,edx
        xor     eax,DWORD [20+esp]
        xor     ebp,edi
        xor     eax,DWORD [40+esp]
        rol     eax,1
        add     esi,ebp
        ror     ecx,2
        mov     ebp,ebx
        rol     ebp,5
        lea     eax,[3395469782+esi*1+eax]
        mov     esi,DWORD [56+esp]
        add     eax,ebp
        ; 20_39 78
        mov     ebp,ebx
        xor     esi,DWORD [esp]
        xor     ebp,ecx
        xor     esi,DWORD [24+esp]
        xor     ebp,edx
        xor     esi,DWORD [44+esp]
        rol     esi,1
        add     edi,ebp
        ror     ebx,2
        mov     ebp,eax
        rol     ebp,5
        lea     esi,[3395469782+edi*1+esi]
        mov     edi,DWORD [60+esp]
        add     esi,ebp
        ; 20_39 79
        mov     ebp,eax
        xor     edi,DWORD [4+esp]
        xor     ebp,ebx
        xor     edi,DWORD [28+esp]
        xor     ebp,ecx
        xor     edi,DWORD [48+esp]
        rol     edi,1
        add     edx,ebp
        ror     eax,2
        mov     ebp,esi
        rol     ebp,5
        lea     edi,[3395469782+edx*1+edi]
        add     edi,ebp
        mov     ebp,DWORD [96+esp]
        mov     edx,DWORD [100+esp]
        add     edi,DWORD [ebp]
        add     esi,DWORD [4+ebp]
        add     eax,DWORD [8+ebp]
        add     ebx,DWORD [12+ebp]
        add     ecx,DWORD [16+ebp]
        mov     DWORD [ebp],edi
        add     edx,64
        mov     DWORD [4+ebp],esi
        cmp     edx,DWORD [104+esp]
        mov     DWORD [8+ebp],eax
        mov     edi,ecx
        mov     DWORD [12+ebp],ebx
        mov     esi,edx
        mov     DWORD [16+ebp],ecx
        jb      NEAR L$002loop
        add     esp,76
        pop     edi
        pop     esi
        pop     ebx
        pop     ebp
        ret
align   16
__sha1_block_data_order_shaext:
        push    ebp
        push    ebx
        push    esi
        push    edi
        call    L$003pic_point
L$003pic_point:
        pop     ebp
        lea     ebp,[(L$K_XX_XX-L$003pic_point)+ebp]
L$shaext_shortcut:
        mov     edi,DWORD [20+esp]
        mov     ebx,esp
        mov     esi,DWORD [24+esp]
        mov     ecx,DWORD [28+esp]
        sub     esp,32
        movdqu  xmm0,[edi]
        movd    xmm1,DWORD [16+edi]
        and     esp,-32
        movdqa  xmm3,[80+ebp]
        movdqu  xmm4,[esi]
        pshufd  xmm0,xmm0,27
        movdqu  xmm5,[16+esi]
        pshufd  xmm1,xmm1,27
        movdqu  xmm6,[32+esi]
db      102,15,56,0,227
        movdqu  xmm7,[48+esi]
db      102,15,56,0,235
db      102,15,56,0,243
db      102,15,56,0,251
        jmp     NEAR L$004loop_shaext
align   16
L$004loop_shaext:
        dec     ecx
        lea     eax,[64+esi]
        movdqa  [esp],xmm1
        paddd   xmm1,xmm4
        cmovne  esi,eax
        movdqa  [16+esp],xmm0
db      15,56,201,229
        movdqa  xmm2,xmm0
db      15,58,204,193,0
db      15,56,200,213
        pxor    xmm4,xmm6
db      15,56,201,238
db      15,56,202,231
        movdqa  xmm1,xmm0
db      15,58,204,194,0
db      15,56,200,206
        pxor    xmm5,xmm7
db      15,56,202,236
db      15,56,201,247
        movdqa  xmm2,xmm0
db      15,58,204,193,0
db      15,56,200,215
        pxor    xmm6,xmm4
db      15,56,201,252
db      15,56,202,245
        movdqa  xmm1,xmm0
db      15,58,204,194,0
db      15,56,200,204
        pxor    xmm7,xmm5
db      15,56,202,254
db      15,56,201,229
        movdqa  xmm2,xmm0
db      15,58,204,193,0
db      15,56,200,213
        pxor    xmm4,xmm6
db      15,56,201,238
db      15,56,202,231
        movdqa  xmm1,xmm0
db      15,58,204,194,1
db      15,56,200,206
        pxor    xmm5,xmm7
db      15,56,202,236
db      15,56,201,247
        movdqa  xmm2,xmm0
db      15,58,204,193,1
db      15,56,200,215
        pxor    xmm6,xmm4
db      15,56,201,252
db      15,56,202,245
        movdqa  xmm1,xmm0
db      15,58,204,194,1
db      15,56,200,204
        pxor    xmm7,xmm5
db      15,56,202,254
db      15,56,201,229
        movdqa  xmm2,xmm0
db      15,58,204,193,1
db      15,56,200,213
        pxor    xmm4,xmm6
db      15,56,201,238
db      15,56,202,231
        movdqa  xmm1,xmm0
db      15,58,204,194,1
db      15,56,200,206
        pxor    xmm5,xmm7
db      15,56,202,236
db      15,56,201,247
        movdqa  xmm2,xmm0
db      15,58,204,193,2
db      15,56,200,215
        pxor    xmm6,xmm4
db      15,56,201,252
db      15,56,202,245
        movdqa  xmm1,xmm0
db      15,58,204,194,2
db      15,56,200,204
        pxor    xmm7,xmm5
db      15,56,202,254
db      15,56,201,229
        movdqa  xmm2,xmm0
db      15,58,204,193,2
db      15,56,200,213
        pxor    xmm4,xmm6
db      15,56,201,238
db      15,56,202,231
        movdqa  xmm1,xmm0
db      15,58,204,194,2
db      15,56,200,206
        pxor    xmm5,xmm7
db      15,56,202,236
db      15,56,201,247
        movdqa  xmm2,xmm0
db      15,58,204,193,2
db      15,56,200,215
        pxor    xmm6,xmm4
db      15,56,201,252
db      15,56,202,245
        movdqa  xmm1,xmm0
db      15,58,204,194,3
db      15,56,200,204
        pxor    xmm7,xmm5
db      15,56,202,254
        movdqu  xmm4,[esi]
        movdqa  xmm2,xmm0
db      15,58,204,193,3
db      15,56,200,213
        movdqu  xmm5,[16+esi]
db      102,15,56,0,227
        movdqa  xmm1,xmm0
db      15,58,204,194,3
db      15,56,200,206
        movdqu  xmm6,[32+esi]
db      102,15,56,0,235
        movdqa  xmm2,xmm0
db      15,58,204,193,3
db      15,56,200,215
        movdqu  xmm7,[48+esi]
db      102,15,56,0,243
        movdqa  xmm1,xmm0
db      15,58,204,194,3
        movdqa  xmm2,[esp]
db      102,15,56,0,251
db      15,56,200,202
        paddd   xmm0,[16+esp]
        jnz     NEAR L$004loop_shaext
        pshufd  xmm0,xmm0,27
        pshufd  xmm1,xmm1,27
        movdqu  [edi],xmm0
        movd    DWORD [16+edi],xmm1
        mov     esp,ebx
        pop     edi
        pop     esi
        pop     ebx
        pop     ebp
        ret
align   16
__sha1_block_data_order_ssse3:
        push    ebp
        push    ebx
        push    esi
        push    edi
        call    L$005pic_point
L$005pic_point:
        pop     ebp
        lea     ebp,[(L$K_XX_XX-L$005pic_point)+ebp]
L$ssse3_shortcut:
        movdqa  xmm7,[ebp]
        movdqa  xmm0,[16+ebp]
        movdqa  xmm1,[32+ebp]
        movdqa  xmm2,[48+ebp]
        movdqa  xmm6,[64+ebp]
        mov     edi,DWORD [20+esp]
        mov     ebp,DWORD [24+esp]
        mov     edx,DWORD [28+esp]
        mov     esi,esp
        sub     esp,208
        and     esp,-64
        movdqa  [112+esp],xmm0
        movdqa  [128+esp],xmm1
        movdqa  [144+esp],xmm2
        shl     edx,6
        movdqa  [160+esp],xmm7
        add     edx,ebp
        movdqa  [176+esp],xmm6
        add     ebp,64
        mov     DWORD [192+esp],edi
        mov     DWORD [196+esp],ebp
        mov     DWORD [200+esp],edx
        mov     DWORD [204+esp],esi
        mov     eax,DWORD [edi]
        mov     ebx,DWORD [4+edi]
        mov     ecx,DWORD [8+edi]
        mov     edx,DWORD [12+edi]
        mov     edi,DWORD [16+edi]
        mov     esi,ebx
        movdqu  xmm0,[ebp-64]
        movdqu  xmm1,[ebp-48]
        movdqu  xmm2,[ebp-32]
        movdqu  xmm3,[ebp-16]
db      102,15,56,0,198
db      102,15,56,0,206
db      102,15,56,0,214
        movdqa  [96+esp],xmm7
db      102,15,56,0,222
        paddd   xmm0,xmm7
        paddd   xmm1,xmm7
        paddd   xmm2,xmm7
        movdqa  [esp],xmm0
        psubd   xmm0,xmm7
        movdqa  [16+esp],xmm1
        psubd   xmm1,xmm7
        movdqa  [32+esp],xmm2
        mov     ebp,ecx
        psubd   xmm2,xmm7
        xor     ebp,edx
        pshufd  xmm4,xmm0,238
        and     esi,ebp
        jmp     NEAR L$006loop
align   16
L$006loop:
        ror     ebx,2
        xor     esi,edx
        mov     ebp,eax
        punpcklqdq      xmm4,xmm1
        movdqa  xmm6,xmm3
        add     edi,DWORD [esp]
        xor     ebx,ecx
        paddd   xmm7,xmm3
        movdqa  [64+esp],xmm0
        rol     eax,5
        add     edi,esi
        psrldq  xmm6,4
        and     ebp,ebx
        xor     ebx,ecx
        pxor    xmm4,xmm0
        add     edi,eax
        ror     eax,7
        pxor    xmm6,xmm2
        xor     ebp,ecx
        mov     esi,edi
        add     edx,DWORD [4+esp]
        pxor    xmm4,xmm6
        xor     eax,ebx
        rol     edi,5
        movdqa  [48+esp],xmm7
        add     edx,ebp
        and     esi,eax
        movdqa  xmm0,xmm4
        xor     eax,ebx
        add     edx,edi
        ror     edi,7
        movdqa  xmm6,xmm4
        xor     esi,ebx
        pslldq  xmm0,12
        paddd   xmm4,xmm4
        mov     ebp,edx
        add     ecx,DWORD [8+esp]
        psrld   xmm6,31
        xor     edi,eax
        rol     edx,5
        movdqa  xmm7,xmm0
        add     ecx,esi
        and     ebp,edi
        xor     edi,eax
        psrld   xmm0,30
        add     ecx,edx
        ror     edx,7
        por     xmm4,xmm6
        xor     ebp,eax
        mov     esi,ecx
        add     ebx,DWORD [12+esp]
        pslld   xmm7,2
        xor     edx,edi
        rol     ecx,5
        pxor    xmm4,xmm0
        movdqa  xmm0,[96+esp]
        add     ebx,ebp
        and     esi,edx
        pxor    xmm4,xmm7
        pshufd  xmm5,xmm1,238
        xor     edx,edi
        add     ebx,ecx
        ror     ecx,7
        xor     esi,edi
        mov     ebp,ebx
        punpcklqdq      xmm5,xmm2
        movdqa  xmm7,xmm4
        add     eax,DWORD [16+esp]
        xor     ecx,edx
        paddd   xmm0,xmm4
        movdqa  [80+esp],xmm1
        rol     ebx,5
        add     eax,esi
        psrldq  xmm7,4
        and     ebp,ecx
        xor     ecx,edx
        pxor    xmm5,xmm1
        add     eax,ebx
        ror     ebx,7
        pxor    xmm7,xmm3
        xor     ebp,edx
        mov     esi,eax
        add     edi,DWORD [20+esp]
        pxor    xmm5,xmm7
        xor     ebx,ecx
        rol     eax,5
        movdqa  [esp],xmm0
        add     edi,ebp
        and     esi,ebx
        movdqa  xmm1,xmm5
        xor     ebx,ecx
        add     edi,eax
        ror     eax,7
        movdqa  xmm7,xmm5
        xor     esi,ecx
        pslldq  xmm1,12
        paddd   xmm5,xmm5
        mov     ebp,edi
        add     edx,DWORD [24+esp]
        psrld   xmm7,31
        xor     eax,ebx
        rol     edi,5
        movdqa  xmm0,xmm1
        add     edx,esi
        and     ebp,eax
        xor     eax,ebx
        psrld   xmm1,30
        add     edx,edi
        ror     edi,7
        por     xmm5,xmm7
        xor     ebp,ebx
        mov     esi,edx
        add     ecx,DWORD [28+esp]
        pslld   xmm0,2
        xor     edi,eax
        rol     edx,5
        pxor    xmm5,xmm1
        movdqa  xmm1,[112+esp]
        add     ecx,ebp
        and     esi,edi
        pxor    xmm5,xmm0
        pshufd  xmm6,xmm2,238
        xor     edi,eax
        add     ecx,edx
        ror     edx,7
        xor     esi,eax
        mov     ebp,ecx
        punpcklqdq      xmm6,xmm3
        movdqa  xmm0,xmm5
        add     ebx,DWORD [32+esp]
        xor     edx,edi
        paddd   xmm1,xmm5
        movdqa  [96+esp],xmm2
        rol     ecx,5
        add     ebx,esi
        psrldq  xmm0,4
        and     ebp,edx
        xor     edx,edi
        pxor    xmm6,xmm2
        add     ebx,ecx
        ror     ecx,7
        pxor    xmm0,xmm4
        xor     ebp,edi
        mov     esi,ebx
        add     eax,DWORD [36+esp]
        pxor    xmm6,xmm0
        xor     ecx,edx
        rol     ebx,5
        movdqa  [16+esp],xmm1
        add     eax,ebp
        and     esi,ecx
        movdqa  xmm2,xmm6
        xor     ecx,edx
        add     eax,ebx
        ror     ebx,7
        movdqa  xmm0,xmm6
        xor     esi,edx
        pslldq  xmm2,12
        paddd   xmm6,xmm6
        mov     ebp,eax
        add     edi,DWORD [40+esp]
        psrld   xmm0,31
        xor     ebx,ecx
        rol     eax,5
        movdqa  xmm1,xmm2
        add     edi,esi
        and     ebp,ebx
        xor     ebx,ecx
        psrld   xmm2,30
        add     edi,eax
        ror     eax,7
        por     xmm6,xmm0
        xor     ebp,ecx
        movdqa  xmm0,[64+esp]
        mov     esi,edi
        add     edx,DWORD [44+esp]
        pslld   xmm1,2
        xor     eax,ebx
        rol     edi,5
        pxor    xmm6,xmm2
        movdqa  xmm2,[112+esp]
        add     edx,ebp
        and     esi,eax
        pxor    xmm6,xmm1
        pshufd  xmm7,xmm3,238
        xor     eax,ebx
        add     edx,edi
        ror     edi,7
        xor     esi,ebx
        mov     ebp,edx
        punpcklqdq      xmm7,xmm4
        movdqa  xmm1,xmm6
        add     ecx,DWORD [48+esp]
        xor     edi,eax
        paddd   xmm2,xmm6
        movdqa  [64+esp],xmm3
        rol     edx,5
        add     ecx,esi
        psrldq  xmm1,4
        and     ebp,edi
        xor     edi,eax
        pxor    xmm7,xmm3
        add     ecx,edx
        ror     edx,7
        pxor    xmm1,xmm5
        xor     ebp,eax
        mov     esi,ecx
        add     ebx,DWORD [52+esp]
        pxor    xmm7,xmm1
        xor     edx,edi
        rol     ecx,5
        movdqa  [32+esp],xmm2
        add     ebx,ebp
        and     esi,edx
        movdqa  xmm3,xmm7
        xor     edx,edi
        add     ebx,ecx
        ror     ecx,7
        movdqa  xmm1,xmm7
        xor     esi,edi
        pslldq  xmm3,12
        paddd   xmm7,xmm7
        mov     ebp,ebx
        add     eax,DWORD [56+esp]
        psrld   xmm1,31
        xor     ecx,edx
        rol     ebx,5
        movdqa  xmm2,xmm3
        add     eax,esi
        and     ebp,ecx
        xor     ecx,edx
        psrld   xmm3,30
        add     eax,ebx
        ror     ebx,7
        por     xmm7,xmm1
        xor     ebp,edx
        movdqa  xmm1,[80+esp]
        mov     esi,eax
        add     edi,DWORD [60+esp]
        pslld   xmm2,2
        xor     ebx,ecx
        rol     eax,5
        pxor    xmm7,xmm3
        movdqa  xmm3,[112+esp]
        add     edi,ebp
        and     esi,ebx
        pxor    xmm7,xmm2
        pshufd  xmm2,xmm6,238
        xor     ebx,ecx
        add     edi,eax
        ror     eax,7
        pxor    xmm0,xmm4
        punpcklqdq      xmm2,xmm7
        xor     esi,ecx
        mov     ebp,edi
        add     edx,DWORD [esp]
        pxor    xmm0,xmm1
        movdqa  [80+esp],xmm4
        xor     eax,ebx
        rol     edi,5
        movdqa  xmm4,xmm3
        add     edx,esi
        paddd   xmm3,xmm7
        and     ebp,eax
        pxor    xmm0,xmm2
        xor     eax,ebx
        add     edx,edi
        ror     edi,7
        xor     ebp,ebx
        movdqa  xmm2,xmm0
        movdqa  [48+esp],xmm3
        mov     esi,edx
        add     ecx,DWORD [4+esp]
        xor     edi,eax
        rol     edx,5
        pslld   xmm0,2
        add     ecx,ebp
        and     esi,edi
        psrld   xmm2,30
        xor     edi,eax
        add     ecx,edx
        ror     edx,7
        xor     esi,eax
        mov     ebp,ecx
        add     ebx,DWORD [8+esp]
        xor     edx,edi
        rol     ecx,5
        por     xmm0,xmm2
        add     ebx,esi
        and     ebp,edx
        movdqa  xmm2,[96+esp]
        xor     edx,edi
        add     ebx,ecx
        add     eax,DWORD [12+esp]
        xor     ebp,edi
        mov     esi,ebx
        pshufd  xmm3,xmm7,238
        rol     ebx,5
        add     eax,ebp
        xor     esi,edx
        ror     ecx,7
        add     eax,ebx
        add     edi,DWORD [16+esp]
        pxor    xmm1,xmm5
        punpcklqdq      xmm3,xmm0
        xor     esi,ecx
        mov     ebp,eax
        rol     eax,5
        pxor    xmm1,xmm2
        movdqa  [96+esp],xmm5
        add     edi,esi
        xor     ebp,ecx
        movdqa  xmm5,xmm4
        ror     ebx,7
        paddd   xmm4,xmm0
        add     edi,eax
        pxor    xmm1,xmm3
        add     edx,DWORD [20+esp]
        xor     ebp,ebx
        mov     esi,edi
        rol     edi,5
        movdqa  xmm3,xmm1
        movdqa  [esp],xmm4
        add     edx,ebp
        xor     esi,ebx
        ror     eax,7
        add     edx,edi
        pslld   xmm1,2
        add     ecx,DWORD [24+esp]
        xor     esi,eax
        psrld   xmm3,30
        mov     ebp,edx
        rol     edx,5
        add     ecx,esi
        xor     ebp,eax
        ror     edi,7
        add     ecx,edx
        por     xmm1,xmm3
        add     ebx,DWORD [28+esp]
        xor     ebp,edi
        movdqa  xmm3,[64+esp]
        mov     esi,ecx
        rol     ecx,5
        add     ebx,ebp
        xor     esi,edi
        ror     edx,7
        pshufd  xmm4,xmm0,238
        add     ebx,ecx
        add     eax,DWORD [32+esp]
        pxor    xmm2,xmm6
        punpcklqdq      xmm4,xmm1
        xor     esi,edx
        mov     ebp,ebx
        rol     ebx,5
        pxor    xmm2,xmm3
        movdqa  [64+esp],xmm6
        add     eax,esi
        xor     ebp,edx
        movdqa  xmm6,[128+esp]
        ror     ecx,7
        paddd   xmm5,xmm1
        add     eax,ebx
        pxor    xmm2,xmm4
        add     edi,DWORD [36+esp]
        xor     ebp,ecx
        mov     esi,eax
        rol     eax,5
        movdqa  xmm4,xmm2
        movdqa  [16+esp],xmm5
        add     edi,ebp
        xor     esi,ecx
        ror     ebx,7
        add     edi,eax
        pslld   xmm2,2
        add     edx,DWORD [40+esp]
        xor     esi,ebx
        psrld   xmm4,30
        mov     ebp,edi
        rol     edi,5
        add     edx,esi
        xor     ebp,ebx
        ror     eax,7
        add     edx,edi
        por     xmm2,xmm4
        add     ecx,DWORD [44+esp]
        xor     ebp,eax
        movdqa  xmm4,[80+esp]
        mov     esi,edx
        rol     edx,5
        add     ecx,ebp
        xor     esi,eax
        ror     edi,7
        pshufd  xmm5,xmm1,238
        add     ecx,edx
        add     ebx,DWORD [48+esp]
        pxor    xmm3,xmm7
        punpcklqdq      xmm5,xmm2
        xor     esi,edi
        mov     ebp,ecx
        rol     ecx,5
        pxor    xmm3,xmm4
        movdqa  [80+esp],xmm7
        add     ebx,esi
        xor     ebp,edi
        movdqa  xmm7,xmm6
        ror     edx,7
        paddd   xmm6,xmm2
        add     ebx,ecx
        pxor    xmm3,xmm5
        add     eax,DWORD [52+esp]
        xor     ebp,edx
        mov     esi,ebx
        rol     ebx,5
        movdqa  xmm5,xmm3
        movdqa  [32+esp],xmm6
        add     eax,ebp
        xor     esi,edx
        ror     ecx,7
        add     eax,ebx
        pslld   xmm3,2
        add     edi,DWORD [56+esp]
        xor     esi,ecx
        psrld   xmm5,30
        mov     ebp,eax
        rol     eax,5
        add     edi,esi
        xor     ebp,ecx
        ror     ebx,7
        add     edi,eax
        por     xmm3,xmm5
        add     edx,DWORD [60+esp]
        xor     ebp,ebx
        movdqa  xmm5,[96+esp]
        mov     esi,edi
        rol     edi,5
        add     edx,ebp
        xor     esi,ebx
        ror     eax,7
        pshufd  xmm6,xmm2,238
        add     edx,edi
        add     ecx,DWORD [esp]
        pxor    xmm4,xmm0
        punpcklqdq      xmm6,xmm3
        xor     esi,eax
        mov     ebp,edx
        rol     edx,5
        pxor    xmm4,xmm5
        movdqa  [96+esp],xmm0
        add     ecx,esi
        xor     ebp,eax
        movdqa  xmm0,xmm7
        ror     edi,7
        paddd   xmm7,xmm3
        add     ecx,edx
        pxor    xmm4,xmm6
        add     ebx,DWORD [4+esp]
        xor     ebp,edi
        mov     esi,ecx
        rol     ecx,5
        movdqa  xmm6,xmm4
        movdqa  [48+esp],xmm7
        add     ebx,ebp
        xor     esi,edi
        ror     edx,7
        add     ebx,ecx
        pslld   xmm4,2
        add     eax,DWORD [8+esp]
        xor     esi,edx
        psrld   xmm6,30
        mov     ebp,ebx
        rol     ebx,5
        add     eax,esi
        xor     ebp,edx
        ror     ecx,7
        add     eax,ebx
        por     xmm4,xmm6
        add     edi,DWORD [12+esp]
        xor     ebp,ecx
        movdqa  xmm6,[64+esp]
        mov     esi,eax
        rol     eax,5
        add     edi,ebp
        xor     esi,ecx
        ror     ebx,7
        pshufd  xmm7,xmm3,238
        add     edi,eax
        add     edx,DWORD [16+esp]
        pxor    xmm5,xmm1
        punpcklqdq      xmm7,xmm4
        xor     esi,ebx
        mov     ebp,edi
        rol     edi,5
        pxor    xmm5,xmm6
        movdqa  [64+esp],xmm1
        add     edx,esi
        xor     ebp,ebx
        movdqa  xmm1,xmm0
        ror     eax,7
        paddd   xmm0,xmm4
        add     edx,edi
        pxor    xmm5,xmm7
        add     ecx,DWORD [20+esp]
        xor     ebp,eax
        mov     esi,edx
        rol     edx,5
        movdqa  xmm7,xmm5
        movdqa  [esp],xmm0
        add     ecx,ebp
        xor     esi,eax
        ror     edi,7
        add     ecx,edx
        pslld   xmm5,2
        add     ebx,DWORD [24+esp]
        xor     esi,edi
        psrld   xmm7,30
        mov     ebp,ecx
        rol     ecx,5
        add     ebx,esi
        xor     ebp,edi
        ror     edx,7
        add     ebx,ecx
        por     xmm5,xmm7
        add     eax,DWORD [28+esp]
        movdqa  xmm7,[80+esp]
        ror     ecx,7
        mov     esi,ebx
        xor     ebp,edx
        rol     ebx,5
        pshufd  xmm0,xmm4,238
        add     eax,ebp
        xor     esi,ecx
        xor     ecx,edx
        add     eax,ebx
        add     edi,DWORD [32+esp]
        pxor    xmm6,xmm2
        punpcklqdq      xmm0,xmm5
        and     esi,ecx
        xor     ecx,edx
        ror     ebx,7
        pxor    xmm6,xmm7
        movdqa  [80+esp],xmm2
        mov     ebp,eax
        xor     esi,ecx
        rol     eax,5
        movdqa  xmm2,xmm1
        add     edi,esi
        paddd   xmm1,xmm5
        xor     ebp,ebx
        pxor    xmm6,xmm0
        xor     ebx,ecx
        add     edi,eax
        add     edx,DWORD [36+esp]
        and     ebp,ebx
        movdqa  xmm0,xmm6
        movdqa  [16+esp],xmm1
        xor     ebx,ecx
        ror     eax,7
        mov     esi,edi
        xor     ebp,ebx
        rol     edi,5
        pslld   xmm6,2
        add     edx,ebp
        xor     esi,eax
        psrld   xmm0,30
        xor     eax,ebx
        add     edx,edi
        add     ecx,DWORD [40+esp]
        and     esi,eax
        xor     eax,ebx
        ror     edi,7
        por     xmm6,xmm0
        mov     ebp,edx
        xor     esi,eax
        movdqa  xmm0,[96+esp]
        rol     edx,5
        add     ecx,esi
        xor     ebp,edi
        xor     edi,eax
        add     ecx,edx
        pshufd  xmm1,xmm5,238
        add     ebx,DWORD [44+esp]
        and     ebp,ediMZ       ÿÿ  ¸       @                                     º ´	Í!¸LÍ!This program cannot be run in DOS mode.
$       ‰çfÍ`‰5Í`‰5Í`‰5Ä5Á`‰5Eˆ4Ë`‰5EŒ4Ö`‰5E4Æ`‰5EŠ4Ë`‰5yüf5À`‰5Í`ˆ5\`‰5E€4Á`‰5E‰4Ì`‰5Ev5Ì`‰5Í`5Ì`‰5E‹4Ì`‰5RichÍ`‰5                        PE  L ³]        à "! Œ  ¨      à+                   
           `    r  @A                   pd 47  xÒ @   ğ H$           4 A     ü=  °g  8                   Œh     èg  @            Ğ t                          .text   ¤‹     Œ                   `.data   è*      (                @  À.idata  j   Ğ     ¸             @  @.rsrc   H$   ğ  &   Ğ             @  @.reloc  ü=      >   ö             @  B                                                                                                                                                                                                                                                                                                                     à ğ  ‘         0#@3                               à   ğ    ‘    ‘   À‘   Ğ‘   0’   à”   °•   à•   ğ•    –   –   P–   `–   p–   0—   @—   —   ğ—   @˜   p˜    ˜   à˜   @™    ™   Ğ™    š   0š   `š   àš   p       °   à   ğ       Ğ   §   `§   p§   €§   À§   ©   ğ©   ª    ª   0ª    ®   P®   à®    ¯   @¯   `±  €³  @´   ¼    ½    ¿   Ğ¿   àÀ    Â   €Ä   °Ä   Å   pÅ  Î   €Î    Ú   ĞÚ   0Ü    Ü   @İ   İ   €Ş   €ß   Àß   Ğà   Pâ   àä   €æ   pç   è   ğë   Àí    û   pû   °û   Àû   À  ğ  P à  €   Ğ p Ğ 0 €   ` À ğ 0'  '   '  ğ'   (  (   (  )  °F ÀF ĞF  G °G p  @p  p  °p   q  ğr  ğs  Pt  t   t  àt  @u   u   v  x  `x  Py  py  z   |  ğ|  0~   ~  à  À‡  °  @”  P”  `•  `¡ à¡ `¢ ğ¢ 0£ `£ €£ À£ à£  ¤ @¤ €¤ ¤ °¤ À¤ Ğ¤ à¤ 0¥ P¥ p¥ à¥ €¦  ¦ À¦  § 0§ @§ P§ `§ p§ À§ P¨  ¨ 0© €© À©  ª  Pª ª  Àª  Ğª « P« « Ğ« à«  ¬ `¬  ¬ à¬ P­ ° P° ²  Ğ² ³  ´ À´ @µ pµ Àµ àµ ¶ à· 0¸ €¸ P¹ ¹ °¹ €º  P» P¼ `¾ `¿ PÀ pÁ Â  Ã  `Ã ĞÃ  Ä PÅ ğÅ  Ç È Ú  Û `Û `Ü  pé Pê Àê ë  `ë Ğë @õ   p
 à   P   P  0  Ğ  €  ğ     P  Ğ8  ğ8  9  ğ9  P:  p:   <  @  °@  Ğ@  A  `A  pA   A  ÀA   B  0B   B  ğB  PC  `C   D  D  pD  €D  E   E  0E  €E  F  pF  €F  G  €G  G  àG  pH  ĞH  àH  PI  `I  pI   J  `J  pJ   K  €K  àK  ğK  `L  pL  ĞL  àL   M   M  °M  ğM  pN  €N  ğN  pO  ĞO  àO  pP  ÀP   Q  0Q  Q  ğQ  PR  `R  àR  @S   S  °S   T  €T  àT  ğT  `U  0V  V   V   W  `W  pW  ĞW   X   Z  €[  [   [  °[  Ğ[  0\  @\  P\  p\   ]  Ğ]  Ğr  ps  Ğs  às  €t  ğt  Pu  `u  Àu  Ğu  0v  @v  àv  Pw  `w   x  `y  py   y  €‡  à‰  @Š  PŠ  `Š  àŠ   Œ  `Œ  pŒ  €Œ  @    Ğ € Ğ @‘ `‘ ğ– à¦   §  0§  @§  P§  `§  p§  §   §  °§   ¬   ®  Ğ¯  Ğ°  ±  pµ  P¹   ½  p½   ½   ¾  °¿  À  €Á  °Á  Â   Ã   Ä  €É  ĞÊ  @Ë  €Ì  Í  Î   Ï  @Ğ  ğĞ  pÑ  pÒ  àÒ  Õ  pÕ  €Õ  Õ   Õ  °Õ   Ö  Ö   Ö  Põ  Àö   ÷ @÷ ÷ Ğ÷ à÷ ğ÷  ø ø Pù `ú  pş  °ş  0ÿ  Àÿ  °             `  à  `    `           P ° à p P  ° p    P à p ° ğ @ € À  !   "  0#  à#  À(  à+  0-  p-  -  `.  À2  @3  ĞÇ  ğÇ   È  0È           ¤h  "a p i - m s - w i n - c o r e - s y n c h - l 1 - 2 - 0 . d l l     k e r n e l 3 2 . d l l     SleepConditionVariableCS    WakeAllConditionVariable        pÆÀÆøk Ğ‘ À‘ ˆ„ pÀ‘ ìh -À‘ bad array new length    Unknown exception               Feature not supported on cpu_accelerator    Feature not supported on cpu_accelerator    Feature not supported on cpu_accelerator    Feature not supported on cpu_accelerator    Feature not supported on cpu_accelerator    Feature not supported on cpu_accelerator    Feature not supported on cpu_accelerator            NULL D3D device pointer.    _D3D_device does not point to a supported Direct3D device object.   Failed to create accelerator_view.  Timeout disablement is only applicable to Direct3D accelerators.        Cannot query timeout disabled setting for a non-D3D accelerator_view.   Failed to create staging buffer.    Failed to create texture: the limit for each dimension is %d.   Failed to create staging texture.   Failed to clone texture.    Failed to copy between buffers. Failed to copy between textures.    Failed to copy between buffers. Failed to create shader.    full double_precision   limited_double_precision    msad4   debug_intrinsics    Failed to create shader.    concurrency::parallel_for_each uses features (%s) unsupported by the selected accelerator.  Failed to create constant buffer.   Failed to dispatch kernel.  
   
   Failed to release sampler states.   
   Failed to flush accelerator_view.   
   Failed to flush accelerator_view.   Cannot get D3D buffer from a staging array. Cannot get D3D buffer from a non-D3D array. Invalid D3D sampler argument.   Cannot create D3D sampler state on a non-D3D accelerator_view.  Cannot get D3D device from a non-D3D accelerator_view.  Cannot lock a non-D3D accelerator_view. Cannot lock a non-D3D accelerator_view. Cannot unlock a non-D3D accelerator_view.   Cannot lock a non-D3D accelerator_view. Cannot lock a non-D3D accelerator_view.                                                  
                                                                                                     $   &   "   #   %   *   +   )                                                               W                   X       2   4       1   3   9   ;   6   8   :   >   @       =   ?               J                   M                   S                                       b                   G                   P       <   5   '   0   !                    	      >   @       =   ?   9   ;   6   8   :   *   +   )           2   4       1   3   $   &   "   #   %                                                                                                    
                          DXBC#æ@·rÂe™)ÌÁ¹   À     4   Ì  Ü  ì  $  RDEF     ˆ      <    SC   Z  RD11<          (   $          |                          ‚                             _Buff cb0 ««‚                            $       4      ÿÿÿÿ    ÿÿÿÿ    X  0   $      l      ÿÿÿÿ    ÿÿÿÿ      `   $      ¤      ÿÿÿÿ    ÿÿÿÿ    È     $       Ø      ÿÿÿÿ    ÿÿÿÿ    ü  À   $            ÿÿÿÿ    ÿÿÿÿ    4  ğ   $      H      ÿÿÿÿ    ÿÿÿÿ    l     $      |      ÿÿÿÿ    ÿÿÿÿ       P  $      ´      ÿÿÿÿ    ÿÿÿÿ    Ø  t         à      ÿÿÿÿ    ÿÿÿÿ      x         à      ÿÿÿÿ    ÿÿÿÿ    	  |         à      ÿÿÿÿ    ÿÿÿÿ      €        à      ÿÿÿÿ    ÿÿÿÿ      „        à      ÿÿÿÿ    ÿÿÿÿ    !  ˆ        à      ÿÿÿÿ    ÿÿÿÿ    4  Œ        à      ÿÿÿÿ    ÿÿÿÿ    G          à      ÿÿÿÿ    ÿÿÿÿ    _Src_extents dword «                            -  _Src_multipliers «««                            -  _Src_copy_offset «««                            -  _Dst_extents «««                            -  _Dst_multipliers «««                            -  _Dst_copy_offset «««                            -  _Copy_extents ««                            -  _Copy_multipliers ««                            -  pad4 «««                             -  pad8 pad12 _Rank _Tid_stride _Total_copy_extent _Src_linear_offset _Dst_linear_offset Microsoft (R) HLSL Shader Compiler 9.30.9200.16384 «««ISGN          OSGN          SHEX0  P    j Y  F            à     _    h     i            i           i           i           ›           L  
€           @     6  0          
  6        
  0  P  "      
      *€                6  "      
0            B            
€           ‚            
€           ‚      :      
€           B      *      :€         )  
Â      ¦     @                ¥  ‰Â €ƒ™ B      *      à     ¦  à     :      *              
      €           "            €         6  0                      @     N         Ğ  
  
€         #  
"      
 €A       
€         
  6  0         
      6  0              6        
  0  P  "      
      *€                6  "      
0           B            
€           ‚            
€         6       
0          "     
     
€           B     
     
€         #  
B      *      
€              #  
‚      :      
€         *       ‚      :      
€           B      *      :€         )  
Â      ¦     @                ¥  ‰Â €ƒ™ B      *      à     ¦  à     :      *              
      €           B      
     €         O  ‚      *      
€         N  
          *      
€         7  	B      :      *      
     7  
     :      €         
                  
     7  	"      :            
     6  0               6  0        *            @     N         Ğ  
  
€         #  
"      
 €A       
€         
  N  	B       Ğ        
€         #  "      * €A       
€               6  0         
      6  0        *      6  0              6        
  0  P  "      
      *€                6  "      
0           B            
€           ‚            
€         6       
0          "     
     
€           B     
     
€         6  ‚     
0               :     
€           "     :     
€         &  	 Ğ  "          
€         #  
B      *      
€              &  	 Ğ  "     *     
€         #  
‚      :      
€                Â          ¦       ‚      :      
€           B      *      :€         )  
Â      ¦     @                ¥  ‰Â €ƒ™ B      *      à     ¦  à     :      *              
      €         6  0        
       B      :     €         O  ‚      *      
€         N  
          *      
€         7  	B      :      *      
     7  
"     :      €         
       :        ‚           
     O       :      
€         N  
          :      
€         7  	‚      
     :      
     6  0        :      7  	"     
          
       6       @  ÿÿÿÿ    ‚                 7  	"      
           :      6  ‚      
0        6  0               6  0        :      6  0        *          
      >  STAT”   r                 !   	                                              J                                                                     DXBC[íÇ˜íF^ğ”   ø     4   ø      \  RDEF¼     ´      <    SC   †  RD11<          (   $          œ                          ¦                          °                             _Src_buff _Dst_buff cb0 °      Ì              L      $       `      ÿÿÿÿ    ÿÿÿÿ    „  0   $      ˜      ÿÿÿÿ    ÿÿÿÿ    ¼  `   $      Ğ      ÿÿÿÿ    ÿÿÿÿ    ô     $             ÿÿÿÿ    ÿÿÿÿ    (  À   $      <      ÿÿÿÿ    ÿÿÿÿ    `  ğ   $      t      ÿÿÿÿ    ÿÿÿÿ    ˜     $      ¨      ÿÿÿÿ    ÿÿÿÿ    Ì  P  $      à      ÿÿÿÿ    ÿÿÿÿ      t               ÿÿÿÿ    ÿÿÿÿ    0  x               ÿÿÿÿ    ÿÿÿÿ    5  |               ÿÿÿÿ    ÿÿÿÿ    ;  €              ÿÿÿÿ    ÿÿÿÿ    A  „              ÿÿÿÿ    ÿÿÿÿ    M  ˆ              ÿÿÿÿ    ÿÿÿÿ    `  Œ              ÿÿÿÿ    ÿÿÿÿ    s                ÿÿÿÿ    ÿÿÿÿ    _Src_extents dword «                            Y  _Src_multipliers «««                            Y  _Src_copy_offset «««                            Y  _Dst_extents «««                            Y  _Dst_multipliers «««                            Y  _Dst_copy_offset «««                            Y  _Copy_extents ««                            Y  _Copy_multipliers ««                            Y  pad4 «««                             Y  pad8 pad12 _Rank _Tid_stride _Total_copy_extent _Src_linear_offset _Dst_linear_offset Microsoft (R) HLSL Shader Compiler 9.30.9200.16384 «««ISGN          OSGN          SHEX<  P    j Y  F         ¡   p        à     _    h     i            i           i           i           ›           L  
€           @     6  0          
  6        
  0  P  "      
      *€                6  "      
0            B            
€           ‚            
€           ‚      :      
€           B      *      :€         )  
Â      ¦     @                ¥  ‰Â €ƒ™ B      *      p     ¦  à     :      *              
      €           "            €         6  0                      @     N         Ğ  
  
€         #  
"      
 €A       
€         
  6  0         
      6  0              6        
  0  P  "      
      *€                6  "      
0           B            
€           ‚            
€         6       
0          "     
     
€           B     
     
€         #  
B      *      
€              #  
‚      :      
€         *       ‚      :      
€           B      *      :€         )  
Â      ¦     @                ¥  ‰Â €ƒ™ B      *      p     ¦  à     :      *              
      €           B      
     €         O  ‚      *      
€         N  
          *      
€         7  	B      :      *      
     7  
     :      €         
                  
     7  	"      :            
     6  0               6  0        *            @     N         Ğ  
  
€         #  
"      
 €A       
€         
  N  	B       Ğ        
€         #  "      * €A       
€               6  0         
      6  0        *      6  0              6        
  0  P  "      
      *€                6  "      
0           B            
€           ‚            
€         6       
0          "     
     
€           B     
     
€         6  ‚     
0               :     
€           "     :     
€         &  	 Ğ  "          
€         #  
B      *      
€              &  	 Ğ  "     *     
€         #  
‚      :      
€                Â          ¦       ‚      :      
€           B      *      :€         )  
Â      ¦     @                ¥  ‰Â €ƒ™ B      *      p     ¦  à     :      *              
      €         6  0        
       B      :     €         O  ‚      *      
€         N  
          *      
€         7  	B      :      *      
     7  
"     :      €         
       :        ‚           
     O       :      
€         N  
          :      
€         7  	‚      
     :      
     6  0        :      7  	"     
          
       6       @  ÿÿÿÿ    ‚                 7  	"      
           :      6  ‚      
0        6  0               6  0        :      6  0        *          
      >  STAT”   r                 !   	                                              J                                                                         s e t u p a p i . d l l     SetupDiGetClassDevsW    SetupDiEnumDeviceInterfaces SetupDiGetDeviceInterfaceDetailW    SetupDiGetDevicePropertyW   SetupDiDestroyDeviceInfoList    g d i 3 2 . d l l   D3DKMTOpenAdapterFromDeviceName D3DKMTCloseAdapter  M i c r o s o f t   B a s i c   R e n d e r   D r i v e r   _   C P P A M P _ D E F A U L T _ A C C E L E R A T O R     €Q ™¦
EšŞO¾=İ‰d i r e c t 3 d \ w a r p   d i r e c t 3 d \ r e f     d e f a u l t   c p u       No supported accelerator available. No accelerator with the specified path available.   Invalid access_type specified. accelerator does not support zero copy.  Failed to create new view on the accelerator.   Failed to create buffer.    Failed to create buffer.    Failed to create buffer.    Failed to create temporary staging buffer.  Failed to copy between buffers. Failed to copy between buffers. Failed to copy between buffers because extents do not match.    Failed to create texture.   Failed to create texture.   The combination of the short vector type and bits-per-scalar-element for the texture is not supported.  Adopting staging textures with mipmap levels > 1 is not supported   Failed to create texture.   Failed to create texture.   Failed to create texture.   Staging texture cannot be created for access on a non-cpu accelerator_view. Failed to copy between textures.    The combination of the short vector type and bits-per-scalar-element for the texture is not supported.  Failed to create buffer.    Invalid view extents.   Failed to copy between buffers. Failed to copy because ranks do not match.  Failed to copy because extents do not match.        at least    The binary for the parallel_for_each is incompatible with this version of runtime.      concurrency::parallel_for_each: unsupported compute domain, the extent of dimension %d of the compute domain (%d) cannot be smaller than or equal to 0. concurrency::parallel_for_each: unsupported compute domain, The number of threads requested (%s%llu) exceeds the limit (%lu).   concurrency::parallel_for_each (tiling): unsupported compute domain, the extent of dimension %d of the compute domain (%d) cannot be evenly divided by the extent of dimension %d of the tile (%d).     concurrency::parallel_for_each (tiling): unsupported compute domain, the extent of dimension %d of the compute domain (%d) exceeds the exclusive limit (%d).    Read/Write aliasing is detected between two textures (texture_view's). RW-aliasing is not allowed for texture.  Both read and write are detected on a texture with bits-per-scalar-element not equal to 32. d 3 d 1 1 . d l l   Read/Write aliasing detected between two textures or texture_views. \   concurrency::parallel_for_each is not supported on the selected accelerator "%S".   cs_5_0      The number of writable data containers referenced in the entry function of the parallel_for_each call (%d) exceeds the selected accelerator's limit (%d).   
   At least one of the array or texture objects referenced in the entry function of the parallel_for_each call is not on the specified target accelerator_view.    Not all of the array or texture objects referenced in the entry function of the parallel_for_each call are on the same accelerator_view.    N V I D I A     remap shader unknown failure    Failed to release constant buffer.  Failed to release shader.   Failed to release shader linkage.   
   
       Failed to copy.     Failed to register ETW provider Failed to create ETW provider       C P U   a c c e l e r a t o r   Failed to copy between buffers  vector<T> too long  string too long lk À§ À§ €§ p§ § `§ äk @™ À‘ ¨k p– ğ— — @˜ P–   ° à ğ p˜  ™ Ğ™  š 0š àš p `š 0— 0—   Ğ `– `– €k – à• ğ•  –  – @— 0— ”k °• À2À2À2À2À2À2¼k à” À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2Ğk 0’ tl  ® ğ© ª à®  ª  ¯ 0ª @¯ ˆl @™ À‘ ln  (ğ' ''0'`§ €n )ğ' ((0'`§ Ğn  Ú 0Ü ĞÚ  Ü @İ İ €Ş €ß Àß Pâ €æ àä Ğà pç Àí ğë è °û Àû À û pû ğ”n Å  ¿  Â ¨n °Ä àÀ Ğ¿ ¼n €Ä  ¿ Ğ¿ än  ½ À‘ 4} €Œğ'pŒ`Œ Œ`§ H} àŠğ'`ŠPŠà‰@Š\} €tğ'àsĞsps`§ p} Àuğ'`uPuğt`§ „} àvğ'@v0vĞu`§ ˜}  xğ'`wPwĞu`§ ¬}  y ypy`yA`§ Œ €‡0P – à À}  A ApA`AA`§   Ğr0P€[ Z´ °[°[ [[A`§ È p\P\@\0\Ğ[`§ x Ğ] XĞWd  ] XĞWÜ ğ8Ğ8Ğ@ğ'ğ 9Ğ8°@ğ'Ô}  Bğ'0B BÀA`§ è}  Dğ'`CPCğB`§ ü} Eğ'€DpDD`§ ~ €Eğ'0E E0'`§ $~ Gğ'€FpFF`§ 8~ àGğ'G€G0'`§ L~ PIğ'àHĞHpH`§ `~ pIğ' (`I0'`§ t~  Kğ'pJ`J J`§ ˆ~ `Lğ'ğKàK€K`§ œ~  Mğ'àLĞLpL`§ °~ ğMğ'°M MpL`§ Ä~ ğNğ'€NpN J`§ Ø~ pPğ'àOĞOpO`§ ì~ Qğ'0Q QÀP`§   àRğ'`RPRğQ`§   Tğ'°S S@S`§ ( `Uğ'ğTàT€T`§ <  Wğ' VV0V`§ P pWğ'`R`WğQ`§ € ğ9Ğ8@ğ'à€ PPy€Ì€  Ğ¤€ ğ0P – à @€ ë,€ `ÜT€  Ãh€ €º€ ²|€ @™ À‘ € `•À‘ ¸€ àt@”P”p q°p °À2ô€ À‡À2À2X `x ğ|À20 zPyÀ2D pyPyl pÀ‘ € pÀ‘ ” àtt tp q°p¨ ğsÀ‘ ¼ ğrÀ‘ Ğ pÀ‘ ˆ‚  Ö ÖÖ Ö°Õ`§ œ‚  ¬À°¿ ®Ğ¯à¦Ğ°±pµP¹ ½p½ ½ ¾€Á°ÁÂ Ä Ã€ÉĞÊ@Ë€ÌÍÎ Ï@ĞğĞpÑpÒàÒÕpÕ€ÕÕ ÕÀª §0§@§P§`§p§°§§ §°‚ À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2À2`„  `– à`$„ °  8„ pş°şÀÿ0ÿt„ `ú`– À2À2L„ Põ`– `  †€    :   out_of_memory   Internal error  M i c r o s o f t   B a s i c   R e n d e r   D r i v e r       accelerator_view_removed    Failed to create buffer.    Invalid D3D buffer argument.    Cannot release buffer.  Failed to create read-only buffer view. Failed to create read-write buffer view.    Failed to create texture.   Invalid D3D texture argument.   Failed to create read-only texture view.    Failed to create read-write texture view.   ,   list<T> too long    unordered_map/set too long  invalid hash bucket count     @ map/set too long    G P U _ D E B U G _ A D A P T O R S     d i r e c t 3 d _ r e f     d i r e c t 3 d _ w a r p   ;   :   x®
woòºM¨)%<ƒÑ³‡ÈOÃxJÊJ¤RMR™nW   generic Fail to schedule the chore! This function cannot be called on a default constructed task    broken promise  future already retrieved    promise already satisfied   no state    future  Failed to copy to buffer.   Invalid _Src argument(s). _Src size exceeds total size of the _Dest.    vector<bool> too long   Mû"×hzzC²Xî$”¦n†~mõWC¨¯«¾n%òªoÒ‰Nš´H•5ÓOœ'\ûø³ÆuO¤ÈCšòïVL…WHîÑÍO¢Pë5"°7—ÛwvbºHº(C´9,QêoÚLV‡D˜ğĞù´ã¥ÛmoÛw¬ˆN‚Sù»ñ@Failed to remap shader          À      F† ıûQ@§H„´ö©úwìTwæDŒ2ˆı_DÈLbad allocation               
             	                                                                                                                     Ñ{¥ÿ¡bIŒÙÔaUUUUUUÕ?      à?   ÀÌÌô?      ğA  €Oÿÿÿÿÿ        ³]       X   ôŒ  ô€      ³]       ,  L  L  ¤                                                             „   tÒ    @ û   u                                                                        <ÈDÈÉ,       0             ( ¸h            Èh Ğh     (         ÿÿÿÿ    @   ¸h             @  i            i  i ¨ƒ °j     @        ÿÿÿÿ    @    i ´i Ği     Ği     ìi j \j     j \j     $j @j \j     @j \j     \j     xj ”j °j     ”j °j     °j     h        ÿÿÿÿ    @   Ìj è         ÿÿÿÿ    @   Üj 4¡       ÿÿÿÿ    @   ìj l¡       ÿÿÿÿ    @   üj  ¡       ÿÿÿÿ    @   k à¡       ÿÿÿÿ    @   k ¢        ÿÿÿÿ    @   ,k Œ¢       ÿÿÿÿ    @   <k ¼¢       ÿÿÿÿ    @   Lk è¢        ÿÿÿÿ    @   \k            <i            Hi            Pi            `i            li            |i            ˆi            i             i            ¬i             h Ìj             4¡ìj             l¡üj              ¡k             à¡k             ¢,k             Œ¢<k             è¢\k 8l ”j °j     £       ÿÿÿÿ    @   Tl <£       ÿÿÿÿ    @   dl            œl            l             £Tl             <£dl l j \j     m ˜m     (m ˜m     Dm |m     `m |m     |m     ˜m     ´m @j \j     Ğm ”j °j     h£       ÿÿÿÿ    @   ìm à£       ÿÿÿÿ    @   üm X¤       ÿÿÿÿ    @   n °¤       ÿÿÿÿ    @   n ¥        ÿÿÿÿ    @   ,n X¥        ÿÿÿÿ    @   <n ˜¥       ÿÿÿÿ    @   Ln H¦       ÿÿÿÿ    @   \n            ¬l            ¸l            Äl            Ğl            Ül            äl            ìl            ül             h£ìm             à£üm             X¤n             °¤n             ¥,n             ˜¥Ln             H¦\n r œw     $r Ìr     @r ˜m     \r ˜m     xr ˜m     ”r ˜m     °r v     Ìr     èr œw     s ˜m      s ˜m     <s ˜m     Xs ˜m     ts ˜m     s ˜m     ¬s ˜m     Ès ˜m     äs ˜m      t ˜m     t ˜m     8t ˜m     Tt ˜m     pt ˜m     Œt ˜m     ¨t ˜m     Ät ˜m     àt ˜m     üt ˜m     u ˜m     4u Pu dw ¸w     Pu dw ¸w     lu ˆu ôv     ˆu ôv     ¤u œw     Àu œw     Üu |x     øu |x     v     0v |x     Lv \j     hv \j     „v \j      v ¼v \j     ¼v \j     Øv ”j °j     ôv     w ˜x ìx     ,w €w     Hw Ôw ğw     dw ¸w     €w     œw     ¸w     Ôw ğw     ğw     x `x     (x °j     Dx °j     `x     |x     ˜x ìx     ´x Ğx y °j     Ğx y °j     ìx     y °j     €¦       ÿÿÿÿ    @   $y §       ÿÿÿÿ    @   4y x§       ÿÿÿÿ    @   Dy ğ§       ÿÿÿÿ    @   Ty h¨       ÿÿÿÿ    @   dy à¨       ÿÿÿÿ    @   ty X©       ÿÿÿÿ    @   „y È©        ÿÿÿÿ    @   ”y  ª       ÿÿÿÿ    @   ¤y `ª       ÿÿÿÿ    @   ´y Øª       ÿÿÿÿ    @   Äy P«       ÿÿÿÿ    @   Ôy È«       ÿÿÿÿ    @   äy @¬       ÿÿÿÿ    @   ôy ¸¬       ÿÿÿÿ    @   z 0­       ÿÿÿÿ    @   z ¨­       ÿÿÿÿ    @   $z  ®       ÿÿÿÿ    @   4z ˜®       ÿÿÿÿ    @   Dz ¯       ÿÿÿÿ    @   Tz ˆ¯       ÿÿÿÿ    @   dz  °       ÿÿÿÿ    @   tz x°       ÿÿÿÿ    @   „z ğ°       ÿÿÿÿ    @   ”z h±       ÿÿÿÿ    @   ¤z à±       ÿÿÿÿ    @   ´z X²       ÿÿÿÿ    @   Äz Ğ²       ÿÿÿÿ    @   Ôz H³       ÿÿÿÿ    @   äz Ğ´       ÿÿÿÿ    @   { À³       ÿÿÿÿ    @   ôz ¼µ       ÿÿÿÿ    @   ${ Œµ       ÿÿÿÿ    @   { èµ       ÿÿÿÿ    @   4{ H¶       ÿÿÿÿ    @   D{ ¨¶       ÿÿÿÿ    @   T{ ø¶       ÿÿÿÿ    @   d{ T·        ÿÿÿÿ    @   t{ ·       ÿÿÿÿ    @   „{ Ü·       ÿÿÿÿ    @   ”{ ¸       ÿÿÿÿ    @   ¤{ D¸       ÿÿÿÿ    @   ´{ p¸       ÿÿÿÿ    @   Ä{ œ¸       ÿÿÿÿ    @   Ô{ È¸       ÿÿÿÿ    @   ä{ ü¸        ÿÿÿÿ    @   ô{ $¹       ÿÿÿÿ    @   | P¹       ÿÿÿÿ    @   | ˆ¹       ÿÿÿÿ    @   $| ô¹       ÿÿÿÿ    @   4| 4º        ÿÿÿÿ    @   D| hº        ÿÿÿÿ    @   T| Œº        ÿÿÿÿ    @   d| Àº       ÿÿÿÿ    @   t| »        ÿÿÿÿ    @   „| 4»       ÿÿÿÿ    @   ”| 8Ã       ÿÿÿÿ    @   ¤| Ã       ÿÿÿÿ    @   ´| p»        ÿÿÿÿ    @   Ä|  »        ÿÿÿÿ    @   Ô| Ä»       ÿÿÿÿ    @   ä|  Ã       ÿÿÿÿ    @   ô| €Ã       ÿÿÿÿ    @   } ğ»        ÿÿÿÿ    @   } `Ã       ÿÿÿÿ    @   $}            øn            o            o            o            (o            4o            @o            Lo            To            `o            lo            xo            „o            o            œo            ¨o            ´o            Ào            Ìo            Øo            äo            ğo            üo            p            p             p            ,p            8p            Dp            dp            Pp            „p            tp            p            œp            ¨p            ´p            Àp            Èp            Ôp            àp            ìp            øp            q            q            $q            ,q            <q            Hq            Xq            dq            lq            tq            |q            ˆq            q            œq            ¨q            ´q            ¼q            Äq            Ğq            äq            ôq            üq             €¦$y             §4y             x§Dy             ğ§Ty             h¨dy             à¨ty             X©„y              ª¤y             `ª´y             ØªÄy             P«Ôy             È«äy             @¬ôy             ¸¬z             0­z             ¨­$z              ®4z             ˜®Dz             ¯Tz             ˆ¯dz              °tz             x°„z             ğ°”z             h±¤z             à±´z             X²Äz             Ğ²Ôz             H³äz             À³ôz             Ğ´{             Œµ{             ¼µ${             èµ4{             H¶D{             ¨¶T{             ø¶d{             ·„{             Ü·”{             ¸¤{             D¸´{             p¸Ä{             œ¸Ô{             È¸ä{             ¼¢Lk             ü¸ô{             $¹|             P¹|             ˆ¹$|             ô¹4|             4ºD|             Œºd|             Àºt|             »„|             4»”|             8Ã¤|             Ã´|             Ä»ä|              Ãô|             €Ã}             `Ã$} ‚ Ği      ‚ <‚     <‚     ÀÃ       ÿÿÿÿ    @   X‚ @Ä       ÿÿÿÿ    @   h‚ pÄ        ÿÿÿÿ    @   x‚            ä            ğ            ü             ÀÃX‚             @Äh‚             pÄx‚ ƒ Œƒ \j     8ƒ Œƒ \j     Tƒ Œƒ \j     pƒ Œƒ \j     Œƒ \j     ¨ƒ °j     ØÄ       ÿÿÿÿ    @   Äƒ Å       ÿÿÿÿ    @   Ôƒ TÅ       ÿÿÿÿ    @   äƒ Å       ÿÿÿÿ    @   ôƒ ĞÅ       ÿÿÿÿ    @   „  Æ       ÿÿÿÿ    @   „            Ä‚            Ô‚            ä‚            ô‚            ƒ            ƒ             ØÄÄƒ             ÅÔƒ             TÅäƒ             Åôƒ             ĞÅ„              Æ„     `. £6 ¾6 á6 37 a7 ›7 ¾7 á7 !8 Q8 y8 œ8 ¿8 9 ¨9 ä9 /: \: ; q; ”; Ø; < K< è< = 6= k= ×= -> Z> ‡> »> é> 5? q? ´? á? @ /@ ]@ €@ ±@ Ì@ ÷@ A ZA A ÙA üA ,B pB ´B C FC iC ŒC ¯C D aD ®D ûD 'E SE vE ™E ÊE ûE GF †F ĞF G NG ©G H ‚H âH I ¹I J ZL óL AM dM ­M N ™N êN KO nO ÑO üO ğP (Q UQ xQ ­Q ÚQ ıQ  R KR „R ½R ØR S ES kS ›S ¾S ÙS ôS T 2T XT ¥T üT {U ¼U òU V FV ¼V êV W 0W KW nW ‘W ¿W ûW /X ]X X ¸X ãX Y '[ X[ {[ [ Á[ ç[ \ }\ ­\ È\ ã\ ] Y] Œ] ¯] Õ]  ^ +^ N^ q^ œ^ ×^ _ K_ ~_ ¡_ Ô_ 
` %` r` •` ¸` Û` 0a ua ¢a Åa ğa %b Pb „b §b Êb íb c 3c [c œc ¿c ïc d Nd qd ”d ·d Úd e ?e ee ˜e Ãe ûe ,f hf ‹f ±f íf g ‚g ¶g òg &h Wh Éi j Cj îj Kk nk ¡k ék l Ql tl —l Êl [m –m ßm n (n Œn ·n !o Lo wo šo Ğo óo p \p “q ¹q Üq r  r Ôr ÷r s =s ns Ês t <t it ”t ¿t u cu †u ©u ÷u "v Rv uv ¸v õv Bw w ½w ùw gx Âx y Ey 'z „z áz .{ [{ { Ë{ | J| n| ù| E} q Ó ‚ E‚ h‚ ™‚ Ò‚  ƒ Dƒ gƒ ‹ƒ ¿ƒ üƒ g„ Š„ -… e… Ø… ,† ·† ô† 1‡ T‡ …‡ ˆ ˆ Ôˆ ‰ >‰ ‰‹ Œ hŒ ¡Œ ÏŒ   ¼ ‹’ Ñ’ ÿ’ 8“ Ä“ ï“ ç” /• R• u• ˜• Ñ• – H– Õ– ø– #— ^— ¡— ı—  ˜ C˜ y˜ ²˜ å˜ ™ +™ V™ —™ Cš Øš ª› Ú› (œ [œ †œ Éœ … Ì 2Ÿ mŸ ˆŸ «Ÿ ÆŸ ôŸ '  R  u  ¶  å  (¡ ™¡ Ì¡ ú¡ ;¢ V¢ ¯¢ Ò¢ ø¢ &£ L£ ä£ 
¤ K¤ Œ¤ ²¤ Ø¤ ¥ G¥ ç¥ ¦ K¦ ±¦ ç¦ § C§ § Å§ ğ§ ¨ T¨ ˆ¨ «¨ Ù¨ © y© ª© Û© =ª `ª ™ª Äª @« « É« ¬ n¬ ´¬  ­ W­ ˜­ Ù­ X® Ï® ò® ¯ N¯ ‡¯ ­¯ Û¯ ° O° ° °° Ó° ö° Ã± æ± $² b² ¦² ç² ³ p³ ¦³ ñ³ '´ t´ š´ ½´ à´ µ lµ ”µ Ğµ óµ z¶ §· ¸ u¸ ª¸ Ğ¸ ¹ 3¹ V¹ ‡¹ ª¹ Õ¹ ı¹ %º Mº |º «º Úº şº +» O» ˜» È» ï» ¼ J¼ Ç¼ ½ 3½ v½ ¹½ ¾ 9¾ u¾ ¡¾ ú¾ S¿ v¿ ™¿ Ò¿  À |À ÅÀ ÿÀ AÁ tÁ °Á ÓÁ Â /Â RÂ uÂ µÂ ãÂ ,Ã mÃ ¨Ã ÕÃ Ä UÄ Ä ÇÄ ûÄ &Å IÅ €Å ¹Å ğÅ Æ PÆ “Æ Ç >Ç sÇ ˜Ç ³Ç RSDSÿ\À}êzD”u½êtİ&   d:\agent\_work\3\s\\binaries\x86ret\bin\i386\\vcamp140.i386.pdb GCTL      .CRT$XCA         .CRT$XCU         .CRT$XCZ         .CRT$XIA         .CRT$XIC    $     .CRT$XIZ    (     .CRT$XLA    ,     .CRT$XLZ    0     .CRT$XPA    4     .CRT$XPZ    8     .CRT$XTA    <     .CRT$XTZ    @  ğ	  .gfids  0  \N  .rdata  Œh     .rdata$T    ¤h  ü  .rdata$r     „  T  .rdata$sxdata   ôŒ  „  .rdata$zzzdbg   x     .rtc$IAA    |     .rtc$IZZ    €     .rtc$TAA    „     .rtc$TZZ      €   .text$di    ‘  “¥ .text$mn    £6 -‘  .text$x ĞÇ l   .text$yd    <È    .tls    @È    .tls$   DÈ    .tls$ZZZ    HÈ (œ  .xdata$x    pd 47  .edata     (   .data   (  ø%  .data$r  Æ È  .bss     Ğ t  .idata$5    tÒ    .00cfg  xÒ ,  .idata$2    ¤Ó    .idata$3    ¸Ó t  .idata$4    ,Ö >  .idata$6     ğ   .rsrc$01    ñ 8#  .rsrc$02                            VW¿   ¾   WVh|ÊÿÈĞWVhdÊÿÈĞWVh”ÊÿÈĞhğÇèx— Y_^ÃÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌjZévF ÌÌÌÌÌÌÌÌjZèfF £`ÊÃÌÌé÷F ÌÌÌÌÌÌÌÌÌÌÌ‹ÂÃÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ‹ñFÇà ƒ  ƒ` P‹EƒÀPÿ¬ÑYY‹Æ‹Môd‰    Y^ÉÂ U‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    AÇà Pÿ°ÑY‹Môd‰    YÉÃÌÌÌÌÌÌÌÌÌ‹A…Àu¸ ÃÌÌÌU‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ‹ñFÇà Pÿ°ÑöEYt
jVè YY‹Æ‹Môd‰    Y^ÉÂ ÇÜY ÃÌU‹ìöEV‹ñÇÜY t
jVèg YY‹Æ^]Â j¸á6èµ¡ ‹ñ‰uğƒ& ƒeü ‹Eƒxr‹ P‹Îèâ ƒMüÿ‹ÆèT¡ Â 3ÒV‹qB…öt‹I¯Iƒîuõ‹Â^ÃU‹ìVW3ÿ…Ét‹u+Ö‹2;uGƒÆ;ùrñ°_^]Ã2ÀëøU‹ìV‹ñ3Ò‹N…Ét‹Fƒ8uBƒÀ;Ñró+Êƒùv‹FBƒÀIP‹FèšÿÿÿƒÄ„Àtÿv‹Îè   ‹M‰‹Îè`ÿÿÿ‹M‰°^]Â U‹ì‹QS3ÛC+ÓV‹qx&‹A‹M+ÈW<‰M‹9‹M¯Ã¯üğƒêyê_‹Æ^[]Â j¸37è  ‹Ñ‰UğJ3ö‰1‰q‰q‰uüZ‰3‰s‰sÆEü‰r$‰r(‰r,ÆEü‰r0‰r4‰r8ÆEüz<‰7‰w‰wÆEü‹u‹E‰B‰2‹U²PRèº  ‹U‹Ë²PRè«  ‹]ğ‹U‹E‰C K$²PRè’  ‹U K0²PRè‚  ‹U$‹Ï²PRès  ƒMüÿ‹Ãè¢Ÿ Â  j¸a7èÊŸ ‹ñ‰uğÇ|Y ƒeü Nè—
  ƒMüÿÇÜY èmŸ Ãj¸a7è—Ÿ ‰Mğƒa ÇÜY ƒeü ‹E‰AŠEˆAŠEˆAŠEˆAŠEˆA‹E ‰A‹EÇ|Y ‰A…Àtğÿ@ƒMüÿ‹ÁèŸ Â ÌÌÌÌÌÌÌÌÌÌÌÌU‹ìV‹ñèSÿÿÿöEt
jVè¸Œ YY‹Æ^]Â j¸›7èŸ ‹ñ‰uğÇ\Y ÇEü   Nÿ(ĞÆEü NèÃ	  ƒMüÿÇÜY è™ Ãj¸›7èÃ ‹ñ‰uğ3ÉÇÜY ‰N‰MüŠEˆFŠEˆF	ŠEÇ\Y ˆF
‰NÆEü‹EˆNN‰FÿĞƒMüÿ‹Æè= Â ÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìV‹ñèGÿÿÿöEt
j8Vèè‹ YY‹Æ^]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌ¸LX ÃÌÌÌÌÌÌÌÌÌÌ¸|L ÃÌÌÌÌÌÌÌÌÌÌ2ÀÃÌÌÌÌÌÌÌÌÌÌÌÌÌj¸¾7èø ‹ñÇ<Y ƒMüÿèÕşÿÿöEt
j8Vèv‹ YY‹Æè™ Â ÌÌÌÌÌÌÌÌÌU‹ì‹EŠ@(]Â ÌÌÌÃÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌj¸á7è˜ ‹ñÇÜX ƒMüÿè±ıÿÿöEt
jVè‹ YY‹Æè9 Â j¸!8èa ‹ñ‰uì3ÛCSjSSQèşÿÿƒeü jÇ<Y èèŠ ‹ĞY‰Uèˆ]ü3ÀSPPPPSV‹ÊèıÿÿÆEüÇÜX ÆEü ‰UğğÿBÆEüEğPNè)  ÆEü Mğè×  ƒMüÿ‹Æè±œ ÃÌÌÌ3ÀÃÌÌÌÌÌÌÌÌÌÌÌÌÌj¸Q8èÈœ ‹ñjèjŠ ‹ĞY‰Uğ3À‰Eü‹ÊÿuPPPPjVè ıÿÿÆEüÇÜX ƒMüÿ‹ÂèWœ Â ÌÌÌÌÌÌÌj¸y8èxœ ‹ù‹E¯EPèxŠ jT‹ğèŠ YY‰Eğ3É‰MüQQÿu‹ÈjÿuÿujjVVWèô! ƒMüÿèû› Â ÌÌÌÌÌÌÌÌÌÌÌj¸y8èœ ‹ñjTèº‰ Y‰Eğ3É‰MüjQQQÿu‹ÈÿujjÿuÿuVè¢! ƒMüÿè©› Â ÌÌÌÌÌÌÌÌÌU‹ìV‹u€~( t	ÿvèš‰ Y3À‰F‰F‰F^]Â ÌÌÌÌÌÌÌÌÌÌU‹ìƒìMğh8 èİ hbEğPè5š ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿhœ8d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿèÁ ‹Môd‰    YÉÃÌÌÌÌU‹ìjÿh¿8d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÿuèï ƒeü ÇĞX ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿh¿8d¡    PQV¡ 3ÅPEôd£    ‹ñƒMüÿè! öEt
jVè4ˆ YY‹Æ‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìMğhd è­ hbEğPè™ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìMğh è} hbEğPèÕ˜ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìMğh¼ èM hbEğPè¥˜ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìMğhè è hbEğPèu˜ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌj¸9è¨™ ‹U‹Eƒeğ ‹z ‹H ‹X‹BÁïÁé‹÷¯}¯M¯u¸‹3ÿG‰}ü‹ÆÁàPRQèâ› ‹EƒÄƒ  ‰}üjY‰Mğ‰Mğƒáı‰Mğƒeü ‰}ğè™ Â ÌÌÌÌÌÌÌj\¸¨9è(™ ƒeì ÇEü   ‹u‹]‹~‹[…ÿu‹û‹E‹H‹@QPQM˜èû  ÆEü‹E‹H‹@QPQM¤èà  ÆEü‹E‹H‹@QPQM°èÅ  ÆEü‹E‹H‹@QPQM¼èª  ÆEü‹E‹H‹@QPQMÈè  ÆEü‹E‹H‹@QPQMÔèt  ÆEü‹F ‹M˜Áè‰Eğ‹E‹p ‹EÁî‹P‹D‘ü¯Eğ‰D‘ü‹E‹M¤‹P‹D‘ü¯Eğ‰D‘ü‹E‹M°‹P‹D‘ü¯Eğ‰D‘ü‹E‹M¼‹P‹D‘ü¯Æ‰D‘ü‹E‹MÈ‹P‹D‘ü¯Æ‰D‘ü‹E‹MÔ‹P‹D‘ü¯Æ‰D‘ü‹Eÿp‹Hÿu°¯Mğÿu¤ÿu˜Qÿpè¹ ‹ğƒÄ‰uè…ötğÿFÆEü	‹Eÿp‹HÿuÔ¯MğÿuÈÿu¼Qÿpè† ‹ÈƒÄ‰MğQ…ÉtğÿÆEü
Q‰eä‹Ä‰…ÉtğÿÆEüSQ‰eà‹Ä‰0…ötğÿFÆEüWÆEü
‹Mè»  ƒÄÇEì   ÆEü	Mğè  ÆEüMèè  ÆEüMÔèm  ÆEüMÈèa  ÆEüM¼èU  ÆEüM°èI  ÆEüM¤è=  ÆEüM˜è1  ÆEüMè­  ÆEü Mè¡  ‹Eè~– Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìƒeü Mìh èÙ hbEìPè1• ÌÌÌÌÌÌÌÌÌÌÌÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌj¸ä9èX– 3É‰Mğ‹E‰‰MüÇEğ   è– Â ÌÌÌÌÌÌÌÌÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌj,¸/:èL– ‹ù‹uMØh|L è  ƒeü EØjÿuMÔVPè/ôÿÿÆEüQQ‹Ì‰eĞQ‹Èè© ÆEüQQ‰eÌ‹Ìj Q‰eÈ‹Ä‰8…ÿtğÿGÆEüÆEüèÏ
 ÆEüÆEüè² ƒÄ‹ğÆEü MÔèy   ƒMüÿMØèq  ‹Æè`• Â ÌÌÌÌÌÌÌÌÌÌÌU‹ìƒìMğh@ è­ hbEğPè” ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌj¸ä9è8• 3É‰Mğ‹E‰‰MüÇEğ   èè” Â U‹ìjÿh£6d¡    PQ¡ 3ÅPEôd£    ‹	…ÉtƒÈÿğÁAHuè¯ ‹Môd‰    YÉÃU‹ìQ‹EV‹ñ‹‹;Êt‰ƒ  …ÉtƒÈÿğÁAHuèw ‹Æ^ÉÂ V‹ñ‹…Ét‹V+Ñƒâüè¸  3À‰‰F‰F^Ãj¸\:èv” ‹Ù‹u3ÿ‰;‰{‰{…öt;şÿÿÿ?w=Vèø  ‰]ğ‰}ü‹;ÁæVj Wèÿ’ ƒeğ >ƒÄ‰CƒMüÿMğè  ‹Ãèê“ Â è°  ÌV‹ñ‹Vƒúr‹U   è)  ƒf 3ÀÇF   f‰^ÃU‹ìQSVW‹ù3Û‹M3Àj^‰_‰wQf‰f‹ƒÁf;Ãuõ+ÊÑù;Îw4	‰OVÿuWè(– ƒÄ3Àf‰>ëÿuˆ]üÿuüQ‹Ïèä  ‹Ç_^[ÉÂ U‹ì‹U‹MÁâèŸ  ]Â U‹ìQS‹]+]VW‹ù‹ÃÁø‹w+7Áş;Æv6=ÿÿÿ?wKPè  ƒ? ‰Eüt‹‹ÖÁâèZ  3À‰‰G‰G‹EüP‹Ïè¾  ‹7SÿuVèŒ• ƒÄ3‰G_^[ÉÂ è‘  Ìj¸\:èí’ ‹ù‹E3ö+E‹Ø‰7Áû‰w‰w‰E…Ût;ûÿÿÿ?w=Sèd  ‰}ğ‰uüÿu‹7ÿuVè*• ƒeğ ƒÄ‰GƒMüÿMğèù  ‹ÇèV’ Â è  Ìh¬   ¸;èu’ ‹Ù‰] ƒeì ÇEü   ‹u‹FŠ „Àt1‹Îè ‰Eğ…Àtğÿ@ÆEüEğPMèaıÿÿÆEüMğèıÿÿ‹u‹}‹GŠ „Àt4‹ÏèQ ‰Eğ…Àtğÿ@ÆEüEğPMè$ıÿÿÆEüMğèÒüÿÿ‹}‹uEè‹ÎPEğPè—ğÿÿ„ÀtjEà‹ÏPEäPè„ğÿÿ„ÀtW‹M‹Eğ‹M‹Eä‰U‰EÆEü‹MèÁáQRPè” ƒ# ƒÄÇEü   jY‹Á‰Mì‰Eìƒàı‰Eì‰MüÇEì   é  QÿvM¤èİüÿÿÆEü‹EQM°ÿpèÊüÿÿÆEü‹EQM¼ÿpè·üÿÿÆEü	‹EQMÈÿpè¤üÿÿÆEü
‹EQMÔÿpè‘üÿÿÆEü3Ò‹E9PvQ‹@‹‹E¤‰‹E‹@‹‹E°‰‹E‹@‹‹E¼‰‹E‹@‹‹EÈ‰‹E‹@‹‹EÔ‰B‹E;Pr¯ÿuÔ‹MÿuÈÿu¼ÿqHÿÿÿÿu°ÿu¤ÿpÿpèòïÿÿÆEüƒì(‹E‹Ô‹M‰Uè‰eàƒb$ ÆEüÇ´X ‰B‰J‰R$ÆEü…HÿÿÿjPÆEüèˆ	 ƒÄ0…Àxyƒ# ÆEüÇEì   ÆEüHÿÿÿè­  ÆEü
MÔèxûÿÿÆEü	MÈèlûÿÿÆEüM¼è`ûÿÿÆEüM°èTûÿÿÆEüM¤èHûÿÿÆEüMèÄúÿÿÆEü Mè¸úÿÿ‹Ãè– Ãh@ €hlX Mè& hTbEPè^ ÌU‹ìQSVW‹ù¾şÿÿ‹M;Îw|‹_ƒÉ;Îw‹Ó‹ÆÑê+Â;Øw	4;Îr‹ñF =ÿÿÿvƒÉÿèN   ‹È‰w‹E‰Mü‰G4 VÿuQè¾‘ ‹Eü3ÉƒÄf‰ƒûr‹]   èR   ‹Eü‰‹Ç_^[ÉÂ è   Ìù   r'A#;ÁwƒÈÿPè§| Y‹È…Ét
A#ƒàà‰HüÃÿ%0Ò…ÉtQè†| YÃ3ÀÃU‹ìjÿh£6d¡    PV¡ 3ÅPEôd£    ú   r‹qüƒÂ#+ÎAüƒøw‹ÎRQè/| YY‹Môd‰    Y^ÉÃÿ0ÒÌU‹ìjÿhq;d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÇEü   N<èŸùÿÿÆEüN0è“ùÿÿÆEüN$è‡ùÿÿÆEü Nè{ùÿÿƒMüÿNèoùÿÿ‹Môd‰    Y^ÉÃU‹ìjÿh”;d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿè   ‹Môd‰    YÉÃS‹ÙW‹{$…ÿt ‹;ûV•À¶À‹r‹ÎPÿtÒ‹ÏÿÖƒc$ ^_[ÃV‹1…öt‹…Ét‹V+Ñƒâüè«şÿÿ3À‰‰F‰F^Ãh X ÿÑÌhŒX ÿÑÌU‹ìVW‹}‹ñÁç}ÿÿÿ?‹ÏvƒÉÿè)şÿÿ‰‰FÇ_‰F^]Â U‹ì‹Q¸ÿÿÿ?+Áú‹ÊÑé+Á;Ğw;Es‹E]Â U‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    €} t
jQèqz YY‹Môd‰    YÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌAÃÌÌÌÌÌÌÌÌÌÌÌÌ¸T¢ÃÌÌÌÌÌÌÌÌÌÌU‹ì‹UV‹ñ‹B<‹ ÁàP‹B‹J‹FˆP‹B0‹J ‹FˆPèÜ ƒÄ3À^]Â ÌU‹ì‹EÇ ´X ‹Q‰P‹I‰H]Â j,¸Ø;è`Œ ‹ñ‰uÌ‰uÈƒeĞ 3ÛC‰]üƒz t/RMÔè‰  YÆEü‹Èƒxr‹ÿpQMè  ˆ]üMÔè8  E‹ÎPèP  ‰]ĞÆEü Mè  ‹Æè¢‹ Ãj4¸<èë‹ ‹ú‹ñÿ €uS€} t1ƒì‹Ì‰eĞh b è:  ƒeü ƒMüÿ‹ÖMÔèIÿÿÿƒÄÇEü   MÔèš  PMÀè" hœbEÀPè
Š €} tJƒì‹Ì‰eĞhb èç  ÇEü   ƒMüÿ‹ÖMÔèóşÿÿƒÄÇEü   MÔWèC  PMÀè{  hTbë§WëèÌU‹ìjÿh¿8d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğÿuè¿  ƒeü ÇZ ƒMüÿ‹Æ‹Môd‰    Y^ÉÂ Qjj èæşÿÿÌ‹AÃj¸K<è˜Š ‹ñF3ÛPMØCÿĞƒeü NŠ„Àt2Ûë€} tŠÃ†‹UN‡ƒMüÿMØÿĞŠÃèŠ Â V‹ñƒ> t \Ê„Àu‹P‹ÿQƒ& ^ÃÌÌÌÌÌÌÌÌÌÌƒ=`Ê uƒyD¸ b t‹A<ÃÌÌÌÌÌÌÌÌ‹A@ÃÌÌÌÌÌÌÌÌÌÌÌÌ°ÃÌÌÌÌÌÌÌÌÌÌÌÌÌ‹I<‹    Áè
Ãj(¸è<èÅ‰ ‹Ù‰]Ü‹u3É…ötŠÁƒşu°QQQPQ‹ËèÓêÿÿ3É‰Mü‹EQ‰C8‹E‰K<‹ËjÇäY ‰C@‰sDèH  ‹ğ‰uè…ö„U  ‰uìğÿFÆEüEìPKèôÿÿÆEü Mìè/ôÿÿƒ{8 u‹~‹‹°Œ   ‹ÎÿtÒ‹ÏÿÖ‹uè‰C8‹~‹‹°´   ‹ÎÿtÒ‹ÏÿÖh$  ˆC	è¯v Y‹K8‰C<PQ‹‹r ‹ÎÿtÒÿÖƒ{@ uÇC@p €{	 „¼   d¡,   ‹É‹<ˆ¡øÉ;‡   ª   ¡Ê;‡   Ú   ¡Ê;‡   
  ¡Ê;‡   4  ¡(Ê¾,Ê;‡   Z  ‹K<º\Ê‹   9tƒÆ;òuõ;òt6‹  ‹Në9w	;Aw²ë2Ò„ÒuƒÁ;Nuå;Ntj j‹ËèuıÿÿƒMüÿ‹Ãè×‡ Â ¾øÉVèVx ƒ=øÉÿY…=ÿÿÿÆEüÇüÉp˜  Ç Ê˜  ÆEü VèÜw Yéÿÿÿ¾ÊVèx ƒ=ÊÿY…ÿÿÿÆEüÇÊà˜  ÇÊ˜  ÆEü Vè›w Yéåşÿÿ¾ÊVèÔw ƒ=ÊÿY…İşÿÿÆEüƒ%Ê ƒÊÿÆEü Vè`w Yé»şÿÿ¾ÊVè™w ƒ=ÊÿY…³şÿÿÆEü¸Œ   £ Ê£$ÊÆEü Vè$w Yéşÿÿ¿(ÊWè]w ƒ=(ÊÿY…şÿÿÆEüMÌ¡üÉ‰EÌ¡ Ê‰EĞ¡Ê‰EÔ¡ÊQ‰EØEÜPQMàèw  ÆEüEàPhøa ‹ÎèÖ	  ÆEü	Màè5  ¡ÊMä‰Eä¡ÊQ‰EèEìPQMĞè6  ÆEü
EĞPhôa ¹<Êè’	  ÆEüMĞèñ  ¡ ÊMä‰Eä¡$ÊQ‰EèEìPQMĞèò  ÆEüEĞPhğa ¹LÊèN	  ÆEüMĞè­  ÆEühĞÇè?z YÆEü Wèv Yé‘ıÿÿÌÌÌÌÌÌÌÌÌU‹ìV‹ñèd   öEt
jHVèxs YY‹Æ^]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿh=d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿƒÁè#  ‹Môd‰    YÉÃj¸¾7èy… ‹ñ‰uğÇäY ƒeü h$  ÿv<èúr YYN8ƒ9 tèûÿÿƒMüÿ‹Îè1æÿÿè… ÃÌÌÌÌÌÌÌÌÌU‹ìQ‹A8Müƒeü VQ‹0j P‹NÿtÒÿV^…Ày2ÀÉÃMüè¶úÿÿ°ÉÃÌÌÌÌÌÌÌÌÌÌU‹ìj ÿuè´   ]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌj¸6=èÈ„ ‹ñ‹VD‹MèÂù ‹ø…ÿt#j$èYr Y‰Eğƒeü ‹Èj ÿuVWès)  ƒMüÿë3ÀèT„ Â U‹ì‹A…Àuÿu‹QDQ‹I8èø YYë4‹@-   tƒètÿ,Ò¸ ±  ë¸ °  ÿu‹QDQ‹I8Pè±ø ƒÄ]Â j¸6=è'„ ‹ñÿuQè”ÿÿÿ‹ø…ÿt!j$èºq Y‰Eğƒeü ‹ÈjÿuVWèÔ(  ƒMüÿè¹ƒ Â j¸k=èáƒ 3Û‹ûj^+Ët+Îu8jHèvq Y‰Eğ‰uüVh4L ëjHè`q Y‰Eğ‰]üShPL S‹ÈèÏùÿÿ‹øƒMüÿ9_u‹V‹0‹ÎÿtÒ‹ÏÿÖ‹û‹ÇèDƒ ÃU‹ìì(  ¡ 3Å‰EüS‹Ù•Øşÿÿ‹MVRQ‹‹p ‹ÎÿtÒÿÖ‹K<‹Eô;  u‹Eø;   u°ëYƒ{D t
ƒ{Dt2ÀëI‹W½Øşÿÿ‹p‹ÎÿtÒ‹ËÿÖf‹f;uf…Étf‹Hf;OuƒÀƒÇf…ÉuŞ3ÀëÀƒÈ…À_”À‹Mü^3Í[èSp ÉÂ ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌjL¸×=èÜ‚ ‹E‹M‰E¨ƒe¬ ‰E´‹E‰E¸‰M°…À„Â  ‹Èè#% ‹Ø‰]¼…Û„˜  èä¬  ‹ø3ö‰}À‰uÔÇEü   ‹ËèR% ƒËÿƒøu‹G‰EĞ…Àtğÿ@ÆEüë…Àu@‹G‰EĞ…Àtğÿ@ÆEüEĞPMÔèBíÿÿÆEü‹MĞ…Ét‹ÃğÁAHuèÊú  ‹uÔé¤   ‹G3É+Áø‰EÈ‰MĞ…À„Œ   …ö…„   ‹‹ˆ‰EÌ‹ ‹x‹ÏÿtÒ‹MÌÿ×„Àtÿu¼‹MÌè3şÿÿë2À‹}À„Àt@‹‹MĞ‹ˆ‰EÄ…Àtğÿ@ÆEüEÄPMÔè©ìÿÿÆEü‹MÄ…Ét‹ÃğÁAHuè1ú  ‹uÔ‹MĞA‰MĞ;MÈ‚tÿÿÿM¼èşöÿÿ…öt_‹j ÿu°‹x‹Ïÿu¸ÿtÒ‹Îÿ×‹ÈQ‰e¸‹Ä‰…ÉtğÿAÆEüÆEü‹}´‹Ïè%ö  ÇE¬   ÆEü ğÁ^Ku‹Îè»ù  ‹ÇèÆ€ ÃÆEü MÔè¿ëÿÿh MØèu  ÇEü   ëht MØè_  ÇEü   ºW €MØèñõÿÿÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌj(¸->è¼€ ‹M‹}ŠE‰}ÌƒeĞ ‹ˆEÔ‹‹p‹ÎÿtÒ‹ËÿÖ„Àt`ÿuÔ‹Ëÿuèüÿÿ‹È…ÉuhÔ MØèå  ÇEü   º@ €ëK3ÛSQ‹Ä‰eÔ‰ğÿAÇEü   ˆ]ü‹Ïè,õ  ‰]üÇEĞ   ‹Çèİ Ãhø MØè˜  ÇEü   ºW €MØè*õÿÿÌÌÌÌÌÌÌÌÌj¸Z>èü ‹E‹‹{‹‹p‹ÎÿtÒ‹ÏÿÖ„Àt‹{‹‹°¬   ‹ÎÿtÒ‹ÏÿÖèm Ãh@ MØè(  ƒeü ºW €MØè½ôÿÿÌV‹ñ‹…Ét‹V+Ñƒâøèƒğÿÿ3À‰‰F‰F^Ãj¸‡>èA ‹ñ‹]3À‹}‰‰F‰F‹Ã+ÇÁø…Àt?=ÿÿÿwBPè5  ‰uğƒeü ‹ë‹‰‹G‰AƒÁƒÇ;ûuìƒeğ ‰NƒMüÿMğè©  ‹Æè§~ Â èmñÿÿÌƒyr‹	‹ÁÃU‹ì‹E‹Ğƒxr‹ÿpRèÕ   ]Â V‹ñ‹Vƒúr‹BèÄïÿÿƒf ÇF   Æ ^ÃU‹ì‹E‹ÑSVW3Û‹ğj‰Z‹ú‰ZYó¥_‰Xˆ^Ç@   ‹Â[]Â U‹ìVÿu‹ñƒf ÇF   Æ è   ‹Æ^]Â U‹ìQV‹uW‹ùNŠF„Àuù+ñ;ww"ƒS‹ßr‹Vÿu‰wSè€ ƒÄÆ [ëÿuÆEü ‹ÏÿuüVè  ‹ø‹Ç_^ÉÂ U‹ìQS‹]W‹ù‹G‹O+Á;Øw*ƒ‰G‹Çr‹VSÿu4Vè$€ ƒÄÆ ‹Ç^ëSÿuÆEü ‹ÏÿuüSè›  _[ÉÂ j¸»>èv} ‹ù‰}è3É‰Mü‰Mğ‰OÇG   ˆ‰Mü‹E‹_ÇEğ   ‹@ƒÀ;ØwI9GtDsˆMì+Ãÿuì‹ÏPèz  ‰_ë-ƒøs(ƒr"‹7CPVWè† ‹WƒÄB‹Îè+îÿÿÇG   jhüa ‹Ïèÿÿÿÿu‹Ïèşÿÿ‹Çè¤| Ãj¸é>èÎ| ‹Ù‰]è‹E{‹ ‰3À‰‰G‰G‹E‹0‹@‰Eì;ğt@+Æ‹ÏÁøPè·  ‰}ğƒeü ‹‹Uì‹‰‹FƒÆ‰AƒÁ;òuìƒeğ ‰OƒMüÿMğè*  ƒMüÿ‹Ãè$| Â U‹ìQQS‹]VW‹ùûÿÿÿwP‹GS‰Eøè!  ‹ğNèíÿÿSÿu‰EüP‰_‰wè‘~ ‹uüƒÄ‹EøÆ ƒør
‹Pè(íÿÿ‰7‹Ç_^[ÉÂ èyîÿÿÌU‹ìƒì‹U¸ÿÿÿS‹ÙVW‹K+Á‰Mø;Â‚ˆ   ‹C<W‹Ë‰Eüè£   ‹ğNè›ìÿÿƒ}ü‹Mø‰{‰Eô‰s<Qr.‹3VPè~ ÿuÿuWèû} ‹EƒÄ‹Uü‹ÎÆ Rè—ìÿÿëSPèÛ} ‹uVÿuWèÎ} ƒÄÆ7 ‹Eô_‰‹Ã^[ÉÂ èÈíÿÿÌV‹1…öt‹…Ét‹V+ÑƒâøèLìÿÿ3À‰‰F‰F^ÃU‹ì‹UW‹yƒÊ¹ÿÿÿ;ÑwV‹÷‹ÁÑî+Æ;øw	>;Ñr‹Ê^‹Á_]Â U‹ìVW‹}‹ñÁç}ÿÿÿ‹ÏvƒÉÿè®ëÿÿ‰‰FÇ_‰F^]Â U‹ìƒì‹U¸ÿÿÿS‹ÙVW‹K+Á‰Mü;Âra‹C<W‹Ë‰Eøèlÿÿÿ‹ğNèdëÿÿ‹Mü‰{A‹}ø‰Eô‰sQƒÿr‹3VPèĞ| ƒÄW‹Îèvëÿÿë
SPèº| ƒÄ‹Eô_‰‹Ã^[ÉÂ è¸ìÿÿÌ¸°ÉÃU‹ìEPj ÿuÿuÿuèãÿÿÿÿpÿ0ÿ@ÒƒÄ…ÀyƒÈÿ]ÃU‹ìQV¾Å3É¶3Æiğ“ Aƒùrî‹Æ^ÉÃU‹ìƒäøƒìS‹]V3ö!t$W‰t$9u†   ‹Q`‹AX‹y\‰T$‹Qp¯Ql‰D$ ‰|$$‰T$‹ğ‹ËÓî…öuF‹ËÓï…ÿuG‹D$‹ËÓè…Àu@j Pj RèCz j WRPè9z j VRPè/z ‹t$ƒÀ‹|$$ƒÒ ¬ĞÁêğ‹D$ T$Cƒm‹T$‰t$u’_‹Æ^[‹å]Â j¸5?èy ‹ò‹ù‰}ì‹M‹E‰}èƒeğ 3ÛC‰]üj PQQQE‰eì‹ÌPèŒë  ÆEü‹NVWˆ]üè[ ‰]ğƒeü Mè¤ãÿÿ‹Çè‚x ÃU‹ì‹APS…Àt‹ 3ÛV‹uC‹Î‹ÓÁîƒáÓâ…°^u2ÛŠÃ[]Â U‹ì‹Eƒa ‰‹Á]Â j¸q?èkx ‹ñ‰uì‰uèƒeğ 3ÿG‰}üEPèÆùÿÿ‰}ğÆEü Mè”ùÿÿ‹Æèx ÃjP¸´?èax ‹ú‹ñƒeü ƒìE‰e¸‹ÌPèŠùÿÿÆEüÆEü MÔèÿÿÿƒÄÆEü> zˆu\€} tNƒì‹Ì‰e¸h`b è„ùÿÿÆEüÆEüUÔM¼è’ëÿÿƒÄÆEüM¼ÿvèãøÿÿPM¤èëî  hÈbE¤PèSv ÿvMÔëÜÿuMÔWèr`  ‹‹ÈèÁëÿÿÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿhá?d¡    PQVW¡ 3ÅPEôd£    ‹ù‰}ğ‹uVè-í  ƒeü ÇÜZ ‹F‰GƒMüÿ‹Ç‹Môd‰    Y_^ÉÂ ÌÌÌÌÌÌU‹ìjÿh¿8d¡    PQV¡ 3ÅPEôd£    ‹ñƒMüÿèaí  öEt
jVètd YY‹Æ‹Môd‰    Y^ÉÂ j¸@è·v ‹ñƒeü ƒìM‰eğ‹Ôè†_  P‹ÊèøÿÿÆEüjÆEü 2Ò‹ÎèMşÿÿÌj¸/@èyv ‹ñƒì‹Ì‰eğh\b èøÿÿƒeü jƒMüÿ²‹ÎèşÿÿÌj¸@èEv ‹ñƒeü ƒìM‰eğ‹Ôè_  P‹Êè÷ÿÿÆEüjÆEü ²‹ÎèÛıÿÿÌU‹ìjÿh¾6d¡    P¡ 3ÅPEôd£    ÿ1ÿ¼Ğ‹Môd‰    YÉÃU‹ìjÿh]@d¡    PQV¡ 3ÅPEôd£    ‹ñ‰uğƒeü NèáÿÿƒMüÿ‹Îèøàÿÿ‹Môd‰    Y^ÉÃU‹ìjÿh€@d¡    PQ¡ 3ÅPEôd£    ‰MğƒMüÿè   ‹Môd‰    YÉÃU‹ìjÿh±@d¡    PQVW¡ 3ÅPEôd£    ‹ñ‰uğ3ÿ‰}ü‹N…Ét‹V+Ñƒâüè9æÿÿ‰~‰~‰~ƒMüÿ‹Vè¾b  ‹Nj0Zèæÿÿ‹Môd‰    Y_^ÉÃU‹ìjÿhÌ@d¡    PQQSVW¡ 3ÅPEôd£    ‹Ùƒ{ ÇÌZ t"‹CMìÿsQ‹x‹‹p8‹ÎÿtÒ‹ÏÿÖƒc ‹Môd‰    Y_^[ÉÃÌÌÌÌÌj ¸÷@èht ƒMüÿMè@ßÿÿ3Àèt Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌj ¸÷@è8t ƒMüÿMèßÿÿ3Àèîs Â$ U‹ìƒäøƒìS‹ÙVWKƒ9 t°ëAÿu‹CÿuQ‹xD$j jÿs‹7P‹NLÿtÒ‹ÏÿVLƒ|$ |‹C…ÀtÇC   •À_^[‹å]Â L$è0ıÿÿÌj¸Aè¨s ‰Mğ‹E‹x$‹H‹X ‹p‹P‰Mä‹H‰}ì‹}ğ¯]ì‰Mè‹H‹@‰G‹ÇÇÌZ ‰H‹Ï‹Eè‰A‹Eä‰Q‰q‰Y‰Aƒeü Ç¼Z ƒMüÿ‹Áè	s Â ÌÌÌÌÌÌÌÌÌj¸ZAè(s ‹Ù‹E‰Eğƒeü ‹{9}…¸   ¯E;C‡«   €} u‹‹‹°°   ‹ÎÿtÒ‹ÏÿÖ„Àt°ƒ{ u„Àt~j j ‹Ëè©şÿÿ„ÀtojTèk` Y‹È‰MìÆEü3Ò‹C‹uğ÷öj jjjVPÿsÿsÿsÿsÿsèGø  ‹ğÆEü ‹C‰Eğ…Àtğÿ@ÆEüEğPNè”İÿÿÆEü MğèBİÿÿƒc ë3öƒMüÿMè.İÿÿ‹Æèr Â j¸Aè4r ‰Mğ‹MQjj ‹A‹Y‹y‹q‰Eä‹A‰Eè‹A‰Eìè4øÿÿ‹Uğ‹Mì‰B‹Eè‰B‹EäÇÌZ ‰r‰z‰Z‰J‰B3ö‰uü‹MÇ¬Z ‹AT‰B ‹AX…Àu@‰B$‹A\…Àu@‰B(‹A`…Àu@‰B,‹Ad‰B0€y+ u‹ql‰r4‹Ap‰B8‹At‰B<‹Ax‰B@‹A|‰BDƒMüÿ‹ÂèAq Â Ìj$¸Aèœq ‹Ùƒeü ‹E$;C0…5  ‹U;S …)  ‹E ;C<…  ‹{9}…  ‹C$3É‰EØ‹C(‰EÜ‹C,‰Eà‹E‰Eä‹E‰Eè‹E‰Eì…Òt‹Dä;DØ‡Ù   A;Êrí€}( u‹‹‹°°   ‹ÎÿtÒ‹ÏÿÖ„Àt°ƒ{ u„À„£   CD‹ËPC@Pè“üÿÿ„À„Œ   h€   èN^ Y‰EĞÆEüj jjQÿs4‹Èÿs8ÿs0ÿs0ÿs<ÿs,ÿs(ÿs$ÿs ÿsÿsÿsÿsÿsè¡ş  ‹ğÆEü ‹C‰EÔ…Àtğÿ@ÆEüEÔPNèiÛÿÿÆEü MÔèÛÿÿ‹C@‰Fx‹CD‰F|ƒc ë3öƒMüÿMè÷Úÿÿ‹Æèêo Â$ j¸ÙAèıo ‹ñ‰uğ¸ €  Ç  €3ÿÇF   N‰F‰FÇF  P ‰F‰~ÿĞ‰}üjY‰~<‰~@è£àÿÿ‰ ‰@‰F<ƒMüÿ‹Æèmo Â ÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìV‹ñè©úÿÿöEt
j Vè] YY‹Æ^]Â ÌÌÌÌÌÌÌÌÌÌÌÌÌÌU‹ìjÿhüAd¡    PQV¡ 3ÅPEôd£    ‹ñÇ¼Z ƒMüÿèOúÿÿöEt
j Vè¾\ YY‹Æ‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌU‹ìjÿhüAd¡    PQV¡ 3ÅPEôd£    ‹ñÇ¬Z ƒMüÿèïùÿÿöEt
jHVè^\ YY‹Æ‹Môd‰    Y^ÉÂ ÌÌÌÌÌÌÌÌÌU‹ìV‹u¹d W‹yü3Ò‹Æ÷÷ƒøsƒéùd wçë‹÷_‹Æ^]Ãj¸,Bèhn ¿dÊW‰}ğÿÀĞƒeü ‹5¸É…öu$jDèï[ ‰EìÆEüƒì‹Èè*şÿÿ‹ğÆEü ‰5¸ÉƒMüÿWÿ¼Ğ‹ÆèŞm ÃU‹ìQQ‹Á‰EøV‹@<‹0‰uü;ğt]SW€} u'‹Fƒx u‹@‹X‹‹¸°   ‹ÏÿtÒ‹Ëÿ×„Àt‹E‹H;Ht‰1ƒ@ëUüRQ‹ÈèqY  ‹Eø‹6‰uü;p<u§_[‹EÆEø ÿuøÿpÿ0ètV  ƒÄ^ÉÂ U‹ì‹EV‹ ‹P‹Eƒz ‹ •Á‹pƒ~ •À:Èu‹B;F’ÀëŠÁ^]Â j@¸pBè@m ‹Ù‰]ÔŠE‹M‹U‰MØ‰UÜˆEäƒeü ‹Â¯Á;C‚ù   ;C‡ğ   3À‹ø‰Eè‰Eì‰EğÆEüCPM´ÿĞÆEüMèÿs@èoO  Eè‹ËPÿuäè¿şÿÿ‹Eì3É‹Uè+ÂÁø‰Mà…Àtoÿuä‹4ŠEÿuÜÿuØ‹^QQ‹Ì‰eĞPèLß  ÆEü‹ÆEü‹x‹ÏÿtÒ‹Ëÿ×‹ø…ÿu‹Eì‹Mà‹UèA+Â‰MàÁø;Èr¬ë‹F‹MÔV‹@)AEĞPƒÁ<èO  ÆEüM´ÿĞÆEü ‹Mè…Ét‹Uğ+ÑƒâüèUİÿÿ3À‰Eè‰Eì‰Eğë3ÿƒMüÿMèôÖÿÿ‹ÇèÒk Â jP¸´Bèúk ‹Ù‰]Ä‹E‰EÈ‹E‰EÌ‹E‰EĞ‹E‰EÔ‹E ‰EØ‹E$‰EÜŠE,ˆEä3É‰Mü‹E(;C‚  ;C‡ú   ‹ù‰Mè‰Mì‰MğÆEüCPM¤ÿĞÆEüMèÿs@èN  Eè‹ËPÿuäèdıÿÿ‹Eì3É‹Uè+ÂÁø‰Mà…Àt{ÿuä‹4ŠEÿuÜÿuØ‹^