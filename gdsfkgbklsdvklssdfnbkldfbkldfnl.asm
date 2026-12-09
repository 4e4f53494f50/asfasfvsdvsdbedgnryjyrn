includelib		kernel32.lib
includelib		user32.lib


extern		WriteConsoleA:PROC
extern		ReadConsoleA:PROC
extern		CreateFileA:PROC
extern		ReadFile:PROC
extern		WriteFile:PROC
extern		GetStdHandle:PROC
extern		MessageBoxA:PROC
extern		GetFileSizeEx:PROC
extern		CloseHandle:PROC



.CODE
MAIN		PROC

mov		rax, gs:[30h]
lea		rax, [rax + 1790h]
mov		QWORD PTR[rax], rsp


sub		rsp, 1a8h

mov		rcx, 40000h

	vzeroall
				
	;clear 64 mib of stack space
	;=================================================================================================
	vpxor	ymm0, ymm0, ymm0
	vpxor	ymm1, ymm1, ymm1
	vpxor	ymm2, ymm2, ymm2
	vpxor	ymm3, ymm3, ymm3
	vpxor	ymm4, ymm4, ymm4
	vpxor	ymm5, ymm5, ymm5
	vpxor	ymm6, ymm6, ymm6
	vpxor	ymm7, ymm7, ymm7
	
	
	
	lea		rdx, [rsp + 00h]
	lea		rdi, [rsp + 20h]
	lea		rsi, [rsp + 40h]
	lea		r10, [rsp + 60h]
	lea		r11, [rsp + 80h]
	lea		r12, [rsp + 0a0h]
	lea		r13, [rsp + 0c0h]
	lea		r14, [rsp + 0e0h]
	                 
	clear64mib:
		
		vmovups		YMMWORD PTR [rdx], ymm0
		vmovups		YMMWORD PTR [rdi], ymm1
		
		sub			rdx, 100h
		sub			rdi, 100h
		
		vmovups		YMMWORD PTR [rsi], ymm2
		vmovups		YMMWORD PTR [r10], ymm3
		
		sub			rsi, 100h
		sub			r10, 100h
		
		vmovups		YMMWORD PTR [r11], ymm4
		vmovups		YMMWORD PTR [r12], ymm5
		
		sub			r11, 100h
		sub			r12, 100h
		
		vmovups		YMMWORD PTR [r13], ymm6
		vmovups		YMMWORD PTR [r14], ymm7
		
		sub			r13, 100h
		sub			r14, 100h
		
		sub			rsp, 100h
		
		dec			rcx
		test		rcx, rcx
		jnz			clear64mib
		
		add			rsp, 1000h
		mov			spl, 00h
		
	;clear errors
	
	mov		rcx, gs:[30h]
	lea		rcx, [rcx + 68h]
	mov		DWORD PTR[rcx], 0
	
	mov		QWORD PTR[rsp + 210h], rcx
	
	
		
		
	;=================================================================================================
	;prompt for file entry
	;=================================================================================================
	
	;get handles for i/o
	
	
	mov		rcx, -11
	call	GetStdHandle
	
	mov		QWORD PTR[rsp + 200h], rax
	
	mov		rcx, -10
	call	GetStdHandle
	
	mov		QWORD PTR[rsp + 208h], rax
	
	;printing
	
	entry:
	
	mov		r10, 'ap retnE'
	mov		r11, ' :ht'
	
	mov		r12, 00000013
	
	mov		QWORD PTR[rsp + 900h], r10
	mov		QWORD PTR[rsp + 908h], r11
	mov		QWORD PTR[rsp + 800h], r12
	

	
	
	mov		rcx, QWORD PTR[rsp + 200h]
	lea		rdx, [rsp + 900h]
	xor		r8, r8
	mov		r8w,  WORD PTR[rsp + 800h]
	xor		r9,  r9
	mov		QWORD PTR[rsp + 32], 0
	call	WriteConsoleA
	
	
	mov		rcx, QWORD PTR[rsp + 208h]
	lea		rdx, [rsp + 500h]
	mov		r8,  100h
	lea		r9,  [rsp + 4f8h]
	mov		QWORD PTR[rsp + 32], 0
	call	ReadConsoleA
	
	
	test	rax, rax
	jz		RCA_Failed
	
	mov		eax, DWORD PTR[rsp + 4f8h]
	test	rax, rax
	jz		RCA_Failed
	
	mov		edi, 67676767h
	xor		edx, edx
	mov		r10, QWORD PTR[rsp + 210h]
	
	cmp		rax, 100h
	cmova	edx, edi
	mov		DWORD PTR[r10], edx
	ja		RCA_Failed
	
	sub		eax, 2
	lea		rcx, [rsp + 500h]
	add		rcx, rax
	mov		QWORD PTR[rcx], 0
	
	mov		r11, 'cba.'
	mov		r12d, DWORD PTR[rcx - 4h]
	xor		r11, r12
	jnz		bitch
	
	
	;=================================================================================================
	;get file
	;=================================================================================================
	
	
	
	;test if file exists or not
	
	lea		rcx, [rsp + 500h]
	mov		rdx, 0C0000000h          
	mov		r8,  1                   
	mov		r9,  0                   
	mov		DWORD PTR[rsp + 32], 3   
	mov		DWORD PTR[rsp + 36], 128 
	mov		DWORD PTR[rsp + 40], 0                                                
	call	CreateFileA
	
	cmp		rax, -1
	jne		cont_file
	
	mov		rcx, QWORD PTR[rsp + 210h]
	mov		ecx, DWORD PTR[rcx]
	
	cmp		ecx, 2
	je		FNF
	jmp		CFA_Failed

	cont_file:
	
	;=================================================================================================
	;get fileSize, max is 0100 0000h (16 mib), read file into memory, test return size and read count
	;=================================================================================================
						
	
	
	mov		QWORD PTR[rsp + 218h], rax
	
	mov		rcx, rax
	lea		rdx, [rsp + 220h]
	call	GetFileSizeEx
	
	test	rax, rax
	jz		GFS_Failed
	
	mov		r13, QWORD PTR[rsp + 220h]
	cmp		r13, 01800000h
	ja		fileTooBigBitch
	
	mov		rcx, QWORD PTR[rsp + 218h]
	lea		rdx, [rsp + 2000h]
	mov		r8,  01800000h
	lea		r9,  [rsp + 1ffch]
	mov		QWORD PTR[rsp + 32], 0
	call	ReadFile
	
	test	rax, rax
	jz		RF_Failed
	
	
	mov		ecx, DWORD PTR[rsp + 1ffch]
	test	ecx, ecx
	jz		RF_Failed
	
	cmp		ecx, 01800000h
	jg		fileTooBigBitch
	
	lea		r8, [rsp + 2000h]
	add		r8, rcx
	
	mov		rsi, 1fh
	and		rsi, r8		;get unaligned bits
	mov		rdi, r8
	sub		rdi, rsi	;unaligned read ptr
    
	;r8 is aligned here
	sub		r8, rsi
	
	;TEMP FOR TESTING!!!!
	sub		rdi, 20h
	
	
	
	lea		r9,  [rsp + 1a10000h]
	
	
	;move data into 13-15
	;prepare accumulators in 10-11
	
	;stages:
		;0a(dir) 15_dat, 9_tmp, 0_0a_imm		--------|
		;40(dir) 15_dat, 10_acc, 0_0a_imm 		------10_acc
			;15_dat = (15_dat + 0_0a_imm)
		
		;20(shf) 14_dat, 1_ef_imm, 2_20_imm, 3_20_shf, 3_20_tmp		---------|
		;30(shf) 04_dat, 5_ef_imm, 6_10_imm, 7_30_shf, 7_30_tmp 	------acc_11
		
		;41 -> 4f (add) 15_dat, 8_10_imm, 9_6f_imm
		
		;50 -> 5f (shf)
		
			;60 -> 6f (shf)
			;70 -> 7f (shf)
	
	
	
	;0a
		;(9_tmp = (15_dat ?= 0_0a_imm))
		;(9_tmp = (9_tmp << 4))
		
		;40
			;(0_40_imm = (0_0a_imm << 5))
			;(10_acc = (15_dat ?= 0_40_imm))
			;(10_acc = (10_acc + 10_acc))
	;<<<<<<<
	;(10_acc = (10_acc | 9_tmp))
		
			;15_tmp = (15_dat + 0_40_imm)
			;13_dat = (13_dat - 0_40_imm)
	
	
	;20
		;(1_20_tmp = (14_dat - 2_20_imm))
		;(1_20_tmp = (vpavgb(1_20_tmp, 2_ef_imm)))
		;(2_20_shf = (vpshufb(1_20_tmp, 3_20_shf)))
	
	;30
		;(4_30_dat = (transient(1_20_tmp)))
		;(4_30_tmp = (4_30_tmp - 5_10_imm))
		;(6_ef_shf = (duplicate(2_ef_imm)))
		;(4_30_tmp = (vpavgb(4_30_tmp, 6_ef_imm)))
		;(7_30_tmp = (vpshufb(4_30_tmp, 7_30_shf)))
	
	;unlock
		;9_tmp
		;15_tmp
		;14_dat
			
			;beginUnlock
				;3_20_shf
				;7_30_shf
					;(11_acc = (3_20_shf | 7_30_shf))
	
	;40
		;(15_tmp = (15_tmp - 5_10_imm))
		;(09_tmp = (15_tmp >? 8_6f_imm))
		;(09_tmp = (09_tmp & 14_dat))
		;(09_tmp = (09_tmp + 1_20_imm))
	
	;unlock
		;3_20_shf
		;7_20_shf
			;beginUnlock
				;15_tmp
	
	;50
		;(12_tmp = (13_dat - 5_10_imm))
		;(12_tmp = vpavgb(12_tmp, 6_ef_imm))
		;(12_tmp = vpshufb(12_tmp, load(3_50_shf)))
	
	;60
	

		
		
		
	;dat: 13, 14, 15
	;acc: 12, 11
	;imm: 10_50
	
	;free: 0, 1, 2, 3, 4, 5, 6, 7, 8
	
	;9_dat = (satSub(9_dat, 7f))
	;9_dat = vptest(9_dat, 9_dat)
		;if non zero, annihilate user and their family immediately
	
	;0a, 40:
		
		;0_imm_0a, 11_acc
		
		;11_acc = (15_dat ?= 0_imm_0a)
		;11_acc = (11_acc & 15_dat)
		
		;0_imm_40 = vpsllw(0_imm_0a, 5)
		;5_imm_40 = (0_imm_40)
		;1_40_tmp = (15_dat ?= 0_imm_40)
		;1_40_tmp = (1_40_tmp + 1_40_tmp)
		
		;beginUnlock
			;1_40_tmp
				;11_acc = (11_acc | 1_40_tmp)
		
	
	;20
		;14_dat = (14_dat - 2_imm_10)
		;12_acc = (14_dat >? 3_imm_6f)
		;12_acc = vpshufb(12_acc, 4_2x_shf)
		
		;beginUnlock
			;12_acc
				;11_acc = (11_acc | 12_acc)
	
	;30
		;5_imm_20 = vpsrlw(5_imm_40, 1)
		;13_dat = (13_dat - 5_imm_20)
		;6_3x_tmp = (13_dat >? 7_imm_6f)
		;6_3x_tmp = (6_3x_tmp )
	
	

	
	
	
	
    
     
     
		
		
	
	
	

        
        
        
        
		
    
    
 
    
    
    
    
    
    

	
	
	
	
	
	
	
	;====================================================
	;'ReadConsoleA failed. Error: 0x00000000'
	;====================================================
	
	RCA_Failed:
	
		mov		r10, 'snoCdaeR'
		mov		r11, 'iaf Aelo'
		mov		r12, 7272450a2e64656ch ;rrE*.del
		mov		r13, '00x0 :ro' ;e
		mov		r14, '000000' 
		xor		r15, r15
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		mov		QWORD PTR[rsp + 378h], r15
		
		lea		r10, [rsp + 36eh]
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		ecx, DWORD PTR[rcx]
		jmp		errorLoop
	
	;====================================================
	;...
	;====================================================
	
	bitch:
	
		mov		r10, 0a2e2e2eh
		
		mov		QWORD PTR[rsp + 350h], r10
		
		mov		rcx, QWORD PTR[rsp + 200h]
		lea		rdx, [rsp + 350h]
		mov		r8,  4h
		xor		r9,  r9
		mov		QWORD PTR[rsp + 20h], 0
		call	WriteConsoleA
		
		jmp		entry
	
	bitchend:
		
		mov		r10, 'm os yhw'
		mov		r11, '?DNE yna'
		mov		r12, 203a726f7272450ah	; :rorrE*
		mov		r13, '000000x0'
		mov		r14, '00'
		
		
		mov		rdx, 76767676h
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		DWORD PTR[rcx], r13d
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		
		lea		r10, [rsp + 36ah]
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		ecx, DWORD PTR[rcx]
		
		jmp		errorLoop
	
	notEmptyAfterDNEbitch:
	annihilateUserImmediately:
	
		mov		r10, 'srahc on'
		mov		r11, 'E retfa '
		mov		r12, '!!!!!!DN'
		mov		r13, 203a726f7272450ah	; :rorrE*
		mov		r14, '000000x0'
		mov		r15, '00'
		
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		DWORD PTR[rcx], 69696969h
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		mov		QWORD PTR[rsp + 378h], r15
		
		lea		r10, [rsp + 372h]
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		ecx, DWORD PTR[rcx]
				lea		rcx, punish
				add		rcx, 15h
				
				punish:
		               vzeroall
                xor rsp, rsp
                sete r12b
                sub rsp, rbx
                lfence
                ret 0f000h
                add    QWORD PTR [rdi],rcx
                or     DWORD PTR [rax],eax
                jmp		rcx
		jmp		errorLoop
	
	
	noend:
		
		mov		r10, 'ne selif'
		mov		r11, 'E htiw d'
		mov		r12, 726f7272450a444eh;rorrE*DN
		mov		r13, '00000x0 '
		mov		r14, '000'
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		
		mov		rdx, QWORD PTR[rsp + 210h]
		mov		DWORD PTR[rdx], 76767676h
		mov		rcx, rdx
		lea		r10, [rsp + 36ah]
		
		jmp		errorLoop
	
	
	CFA_Failed:
		
		mov		r10, 'iFetaerC'
		mov		r11, 'liaf Ael'
		mov		r12, 6f7272450a2e6465h	;orrE*.de
		mov		r13, '000x0 :r'
		mov		r14, '00000'
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		
		
		lea		r10, [rsp + 36dh]
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		ecx, DWORD PTR[rcx]
		
		jmp		errorLoop	
		
	FNF:
		
		mov		r10, 'ton eliF'
		mov		r11, 0a2e646e6f7566h;*.dnouf 
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		
		mov		rcx, QWORD PTR[rsp + 200h]
		lea		rdx, [rsp + 350h]
		mov		r8,  0eh
		xor		r9,  r9
		mov		QWORD PTR[rsp + 32], 0
		call	WriteConsoleA
		
		jmp		entry
	
	GFS_Failed:
		
		mov		r10, 'SeliFteG'
		mov		r11, 'liaf ezi'
		mov		r12, 6f7272450a2e6465h	;orrE*.de
		mov		r13, '000x0 :r'
		mov		r14, '00000'
		xor		r15, r15
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11	
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		mov		QWORD PTR[rsp + 378h], r15
		
		lea		r10, [rsp + 36dh]
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		ecx, DWORD PTR[rcx]
		
		jmp		errorLoop
		
	
	fileTooBigBitch:
		
		mov		DWORD PTR[rsp + 350h], 003e3e3eh
		mov		DWORD PTR[rsp + 354h], 0
		
		xor		rcx, rcx
		lea		rdx, [rsp + 350h]
		xor		r8, r8
		xor		r9, r9
		call	MessageBoxA
		
		mov		rcx, QWORD PTR[rsp + 218h]
		call	CloseHandle
		jmp		ok
		
	RF_Failed:
		
		mov		r10, 'eliFdaeR'
		mov		r11, '.deliaf '
		mov		r12, 203a726f7272450ah; :rorrE*
		mov		r13, '000000x0'
		mov		r14, '00'
		xor		r15, r15
		
		mov		QWORD PTR[rsp + 350h], r10
		mov		QWORD PTR[rsp + 358h], r11
		mov		QWORD PTR[rsp + 360h], r12
		mov		QWORD PTR[rsp + 368h], r13
		mov		QWORD PTR[rsp + 370h], r14
		mov		QWORD PTR[rsp + 378h], r15
		
		mov		rcx, QWORD PTR[rsp + 218h]
		call	CloseHandle
		
		lea		r10, [rsp + 36ah]
		mov		rcx, QWORD PTR[rsp + 210h]
		mov		ecx, DWORD PTR[rcx]
		jmp		errorLoop
		
	
	;errors
	
	
	errorLoop:
	;ecx should hold the error code
	;r10 should hold the pointer to where the error code
		

		movd		xmm0, ecx                                                                       
		mov			r12d, 0f0f0f0f0h ;high nibble                                                   
		movd		xmm1, r12d                                                                      
		shr			r12,  4                                                                         
		movd		xmm2, r12d                                                                      
		mov			r12d, 30303030h ;ascii 0                                                        
		movd		xmm3, r12d                                                                      
		mov			r12d, 0f8f8f8f8h ;saturated sub value                                           
		movd		xmm4, r12d                                                                      
		mov			r12d, 09090909h	;cmp value                                                      
		movd		xmm5, r12d                                                                      
																									
																									
		pand		xmm1, xmm0 ;high nibble                                                         
	
																									
		pand		xmm2, xmm0 ;low nibble                                                          

																									
		psrlw		xmm1, 4 ;shift right by 4 to normalize high nibbles                             
	
																									
		movq		xmm6, xmm1                                                                      
		movq		xmm7, xmm2                                                                      
																									
																									
		pcmpgtb		xmm6, xmm5 ;xmm6 = xmm1 (high nibble)        																		
		psubusb		xmm6, xmm4                                                                      

		paddb		xmm1, xmm6                                                                      
	
																									
		paddb		xmm1, xmm3                                                                      
																									
	
																									
		pcmpgtb	xmm7, xmm5 ;xmm7 = xmm2                                                             
																									

																									
		psubusb		xmm7, xmm4                                                                      

		paddb		xmm2, xmm7                                                                      
																									

		paddb		xmm2, xmm3                                                                      
																									
																									

		punpcklbw	xmm2, xmm1                                                                      
																									

		movq		rax, xmm2                                                                       
		bswap		rax  ;this makes it backwards backwards, which cancels out                      
						 ;to make it forwards when printed                                          
		mov			QWORD PTR[r10], rax ;storing error code                                         
																									
	
																									
		xor			rcx, rcx                                                                        
		lea			rdx, QWORD PTR[rsp + 350h]                                       
		xor			r8,  r8                                                                         
		xor			r9,  r9                                                                         
		call		MessageBoxA                                                                     
		jmp			ok    
	
	
	ok:
		
		mov 	rsp, gs:[30h]
		lea		rsp, [rsp + 1790h]
		mov		rsp, QWORD PTR[rsp]
		
		
		ret
		MAIN	ENDP
		END	
