 %include "PARAM.MAC"

; Multi thread safe functions

; GLOBAL Function****
GLOBAL	_DgStrCpy, _DgStrCmp, _DgStrLen
GLOBAL	_DgStrCpyNOEMMS, _DgStrCmpNOEMMS, _DgStrLenNOEMMS

SECTION .text
[BITS 32]
ALIGN 32

_DgStrCpy:
    ARG	outCpyStrP, 4, inCpyStrP, 4
		PUSH		EDI
		PUSH	    ESI

		MOV		    ESI,[EBP+inCpyStrP]
		MOV		    EDI,[EBP+outCpyStrP]

.Align8Loop:
		TEST		ESI,0x7
		JZ		    SHORT .CpyMMX
		LODSB
		OR			AL,AL
		JZ			SHORT .EndStrCpy
		STOSB
		JMP			SHORT .Align8Loop

.CpyMMX:
		MOVQ		mm0,[ESI]
		PXOR		mm1,mm1
		PXOR		mm2,mm2
.CpyMMXLoop:
		PCMPEQB		mm1,mm0
		PCMPEQB		mm2,mm0
		PSRLQ		mm1,32
		MOVD		EDX,mm2 ; low 4 chars
		MOVD		ECX,mm1 ; high 4 chars
		OR			EDX,EDX
		JNZ			SHORT .Last4Bytes
		OR			ECX,ECX
		JNZ			SHORT .Last8Bytes
		MOVQ		[EDI],mm0
		LEA			ESI,[ESI+8]
		LEA			EDI,[EDI+8]
		MOVQ		mm0,[ESI]
		JMP			SHORT .CpyMMXLoop

.Last8Bytes:
		MOVD		[EDI],mm0 ; write first 4 chars, as they are fine
		PSRLQ		mm0,32
		ADD			EDI,BYTE 4

.Last4Bytes:
		MOVD		EDX,mm0
		MOVD		ECX,mm0
		OR			DL,DL
		JZ			SHORT .EndStrCpy
		MOV			[EDI],DL
		OR			DH,DH
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCpy
		SHR			ECX,16
		MOV			[EDI],DH
		OR			CL,CL
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCpy
		MOV			[EDI],CL
		MOV			[EDI+1],CH
		JMP			SHORT .EndStrCpy2

.EndStrCpy:
		MOV			[EDI],BYTE 0 ; add endian zero
.EndStrCpy2:
		MOV			EAX,[EBP+outCpyStrP]
		POP		    ESI
		POP		    EDI

    MMX_RETURN

ALIGN 8
_DgStrLen:
    ARG	SLenStrP, 4
		PUSH		ESI

		LEA 		ECX,[ECX-ECX]
		MOV		    ESI,[EBP+SLenStrP]

.Align8Loop:
		TEST		ESI,0x7
		JZ		    SHORT .LenMMX
		LODSB
		OR			AL,AL
		JZ			.EndStrLen
		INC			ECX
		JMP			SHORT .Align8Loop

.LenMMX:
		MOVQ		mm0,[ESI]
		PXOR		mm1,mm1
		PXOR		mm2,mm2
.LenMMXLoop:
		; (2) detect any endian zero in source
		PCMPEQB		mm1,mm0 ; mm1 = 8 bytes cmp source with '0' endian
		PCMPEQB		mm2,mm0 ; mm2 = 8 bytes cmp dest with '0' endian
		MOVD		EAX,mm1 ; EAX = low 4 bytes CMP with '0'
		PSRLQ		mm2,32
		OR			EAX,EAX
		MOVD		EBP,mm2
		JNZ			SHORT .LastLenLow4Bytes
		OR			EBP,EBP
		LEA			ESI,[ESI+8]
		JNZ			SHORT .LastLenHigh4Bytes
		MOVQ		mm0,[ESI]
		LEA			ECX,[ECX+8]
		JMP			SHORT .LenMMXLoop

.LastLenHigh4Bytes:
		MOV			EAX,EBP
		LEA			ECX,[ECX+4]
.LastLenLow4Bytes:
		CMP			AL,0
		LEA			EDX,[EDX-EDX]
		JNZ			.EndStrLen
		SHLD        EDX,EAX,16 ; EDX = EAX >> 16  EDX should be equal to zero
		CMP			AH,0
		LEA			ECX,[ECX+1]
		JNZ			.EndStrLen
		CMP			DL,0
		LEA			ECX,[ECX+1]
		JNZ			.EndStrLen
		CMP			DH,0
		LEA			ECX,[ECX+1]
		JNZ			.EndStrLen
		LEA			ECX,[ECX+1]

.EndStrLen:
		MOV			EAX,ECX

		POP			ESI
    MMX_RETURN

ALIGN 8
_DgStrCmp:
    ARG	S1CmpStrP, 4, S2CmpStrP, 4
		PUSH		EDI
		PUSH	    ESI

		MOV		    ESI,[EBP+S1CmpStrP]
		MOV		    EDI,[EBP+S2CmpStrP]

		; regular implementation for not aligned bytes
.Align8CmpLoop:
		TEST		ESI,0x7
		JZ		    SHORT .CmpMMX
		LODSB
		MOV			DL,[EDI]
		CMP			AL,0
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCmp1
		CMP			DL,0
		JZ			SHORT .EndStrCmp1
		CMP			AL,DL
		JNE			SHORT .EndStrCmp1
		JMP			SHORT .Align8CmpLoop

.EndStrCmp1:
		SUB			AL,DL
		MOVSX		EAX,AL

		POP		    ESI
		POP		    EDI

    RETURN

.CmpMMX:
		MOVQ		mm0,[ESI]
		MOVQ		mm7,[EDI]
		PXOR		mm1,mm1
		PXOR		mm3,mm3
.CmpMMXLoop:
		; (1) read source/dest (mm0/mm7) compute diff (low4, high4) in (mm5, mm6)
		; (2) detect any endian zero in source or dest
		PCMPEQB		mm1,mm0 ; mm1 = 8 bytes cmp source with '0' endian
		PCMPEQB		mm3,mm7 ; mm3 = 8 bytes cmp dest with '0' endian
		MOVQ		mm6,mm0 ; -(1)-
		POR			mm1,mm3 ; combine comparison with '0' endian
		PSUBSB		mm6,mm7 ; -(1)-
		MOVD		EAX,mm1
		MOVQ		mm5,mm6 ; -(1)- mm5 = low  diff 4 chars
		PSRLQ		mm1,32  ; mm1 = high 4 bytes cmp source with '0' endian
		PSRLQ		mm6,32  ; -(1)- mm6 = high diff 4 chars
		MOVD		EDX,mm1
		OR			EAX,EDX
		JNZ			.mmxFinishEndian
		; (3) finish if any diff detected
		MOVD		EDX,mm5 ; low 4 chars (s1-s2)
		MOVD		ECX,mm6 ; high 4 chars (s1-s2)
		OR			EDX,EDX
		JNZ			SHORT .CmpLow4Bytes
		OR			ECX,ECX
		JNZ			SHORT .CmpHigh4Bytes
		; all fine => equal and no endian zero => loop to next 8 bytes
		LEA			ESI,[ESI+8]
		LEA			EDI,[EDI+8]
		MOVQ		mm0,[ESI]
		MOVQ		mm7,[EDI]
		JMP			SHORT .CmpMMXLoop

.CmpHigh4Bytes:
		MOV			EDX,ECX ; EDX = high 4 chars (s1-s2)
.CmpLow4Bytes:
		CMP			DL,0
		MOVZX		EAX,DL ; => EAX=0 + AL = DL
		JNZ			SHORT .EndStrCmp
		CMP			DH,0
		MOV			AL,DH
		JNZ			SHORT .EndStrCmp
		SHLD        EAX,EDX,16 ; EAX = EDX >> 16  EAX should be equal to zero
		CMP			AL,0
		JNZ			SHORT .EndStrCmp
		MOV			AL,AH ; EAX >> 8 move to next byte
		JMP			SHORT .EndStrCmp

; input mm0 = source 8 bytes; mm7 = dest 8 bytes; mm5 = low diff 4 chars; mm6 = high diff 4 chars;
.mmxFinishEndian:
		; try low 4 bytes
		XOR			ECX,ECX
		PAND		mm0,mm7
		MOVD		EAX,mm5
		MOVD		EDX,mm0
.F4Handle:
		CMP			AL,0 ; not equal ?
		JNE			SHORT .EndStrCmp
		CMP			DL,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		OR			AL,AH ; AL=AH (as AL zero) and compare with zero "not equal ?"
		JNZ			SHORT .EndStrCmp
		CMP			DH,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		SHR			EAX,16
		SHR			EDX,16
		CMP			AL,0 ; not equal ?
		JNE			SHORT .EndStrCmp
		CMP			DL,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		OR			AL,AH ; AL=AH (as AL zero) and compare with zero "not equal ?"
		JNZ			SHORT .EndStrCmp
		CMP			DH,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
; try high 4 bytes
.FHigh4:
		PSRLQ		mm0,32
		MOVD		EAX,mm6
		MOVD		EDX,mm0
		JMP			SHORT .F4Handle

.EndStrCmp:
		MOVSX		EAX,AL

		POP		    ESI
		POP		    EDI

    MMX_RETURN


ALIGN 8
_DgStrCpyNOEMMS:
    ARG	NOEMMSoutCpyStrP, 4, NOEMMSinCpyStrP, 4
		PUSH		EDI
		PUSH	    ESI

		MOV		    ESI,[EBP+NOEMMSinCpyStrP]
		MOV		    EDI,[EBP+NOEMMSoutCpyStrP]

.Align8Loop:
		TEST		ESI,0x7
		JZ		    SHORT .CpyMMX
		LODSB
		OR			AL,AL
		JZ			SHORT .EndStrCpy
		STOSB
		JMP			SHORT .Align8Loop

.CpyMMX:
		MOVQ		mm0,[ESI]
		PXOR		mm1,mm1
		PXOR		mm2,mm2
.CpyMMXLoop:
		PCMPEQB		mm1,mm0
		PCMPEQB		mm2,mm0
		PSRLQ		mm1,32
		MOVD		EDX,mm2 ; low 4 chars
		MOVD		ECX,mm1 ; high 4 chars
		OR			EDX,EDX
		JNZ			SHORT .Last4Bytes
		OR			ECX,ECX
		JNZ			SHORT .Last8Bytes
		MOVQ		[EDI],mm0
		LEA			ESI,[ESI+8]
		LEA			EDI,[EDI+8]
		MOVQ		mm0,[ESI]
		JMP			SHORT .CpyMMXLoop

.Last8Bytes:
		MOVD		[EDI],mm0 ; write first 4 chars, as they are fine
		PSRLQ		mm0,32
		ADD			EDI,BYTE 4

.Last4Bytes:
		MOVD		EDX,mm0
		MOVD		ECX,mm0
		OR			DL,DL
		JZ			SHORT .EndStrCpy
		MOV			[EDI],DL
		OR			DH,DH
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCpy
		SHR			ECX,16
		MOV			[EDI],DH
		OR			CL,CL
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCpy
		MOV			[EDI],CL
		MOV			[EDI+1],CH
		JMP			SHORT .EndStrCpy2

.EndStrCpy:
		MOV			[EDI],BYTE 0 ; add endian zero
.EndStrCpy2:
		MOV			EAX,[EBP+NOEMMSoutCpyStrP]
		POP		    ESI
		POP		    EDI

    RETURN

ALIGN 8
_DgStrLenNOEMMS:
    ARG	NOEMMSSLenStrP, 4
		PUSH		ESI

		LEA 		ECX,[ECX-ECX]
		MOV		    ESI,[EBP+NOEMMSSLenStrP]

.Align8Loop:
		TEST		ESI,0x7
		JZ		    SHORT .LenMMX
		LODSB
		OR			AL,AL
		JZ			.EndStrLen
		INC			ECX
		JMP			SHORT .Align8Loop

.LenMMX:
		MOVQ		mm0,[ESI]
		PXOR		mm1,mm1
		PXOR		mm2,mm2
.LenMMXLoop:
		; (2) detect any endian zero in source
		PCMPEQB		mm1,mm0 ; mm1 = 8 bytes cmp source with '0' endian
		PCMPEQB		mm2,mm0 ; mm2 = 8 bytes cmp dest with '0' endian
		MOVD		EAX,mm1 ; EAX = low 4 bytes CMP with '0'
		PSRLQ		mm2,32
		OR			EAX,EAX
		MOVD		EBP,mm2
		JNZ			SHORT .LastLenLow4Bytes
		OR			EBP,EBP
		LEA			ESI,[ESI+8]
		JNZ			SHORT .LastLenHigh4Bytes
		MOVQ		mm0,[ESI]
		LEA			ECX,[ECX+8]
		JMP			SHORT .LenMMXLoop

.LastLenHigh4Bytes:
		MOV			EAX,EBP
		LEA			ECX,[ECX+4]
.LastLenLow4Bytes:
		CMP			AL,0
		LEA			EDX,[EDX-EDX]
		JNZ			.EndStrLen
		SHLD        EDX,EAX,16 ; EDX = EAX >> 16  EDX should be equal to zero
		CMP			AH,0
		LEA			ECX,[ECX+1]
		JNZ			.EndStrLen
		CMP			DL,0
		LEA			ECX,[ECX+1]
		JNZ			.EndStrLen
		CMP			DH,0
		LEA			ECX,[ECX+1]
		JNZ			.EndStrLen
		LEA			ECX,[ECX+1]

.EndStrLen:
		MOV			EAX,ECX

		POP			ESI
    RETURN

ALIGN 8
_DgStrCmpNOEMMS:
    ARG	NOEMMSS1CmpStrP, 4, NOEMMSS2CmpStrP, 4
		PUSH		EDI
		PUSH	    ESI

		MOV		    ESI,[EBP+NOEMMSS1CmpStrP]
		MOV		    EDI,[EBP+NOEMMSS2CmpStrP]

		; regular implementation for not aligned bytes
.Align8CmpLoop:
		TEST		ESI,0x7
		JZ		    SHORT .CmpMMX
		LODSB
		MOV			DL,[EDI]
		CMP			AL,0
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCmp1
		CMP			DL,0
		JZ			SHORT .EndStrCmp1
		CMP			AL,DL
		JNE			SHORT .EndStrCmp1
		JMP			SHORT .Align8CmpLoop

.EndStrCmp1:
		SUB			AL,DL
		MOVSX		EAX,AL

		POP		    ESI
		POP		    EDI

    RETURN

.CmpMMX:
		MOVQ		mm0,[ESI]
		MOVQ		mm7,[EDI]
		PXOR		mm1,mm1
		PXOR		mm3,mm3
.CmpMMXLoop:
		; (1) read source/dest (mm0/mm7) compute diff (low4, high4) in (mm5, mm6)
		; (2) detect any endian zero in source or dest
		PCMPEQB		mm1,mm0 ; mm1 = 8 bytes cmp source with '0' endian
		PCMPEQB		mm3,mm7 ; mm3 = 8 bytes cmp dest with '0' endian
		MOVQ		mm6,mm0 ; -(1)-
		POR			mm1,mm3 ; combine comparison with '0' endian
		PSUBSB		mm6,mm7 ; -(1)-
		MOVD		EAX,mm1
		MOVQ		mm5,mm6 ; -(1)- mm5 = low  diff 4 chars
		PSRLQ		mm1,32  ; mm1 = high 4 bytes cmp source with '0' endian
		PSRLQ		mm6,32  ; -(1)- mm6 = high diff 4 chars
		MOVD		EDX,mm1
		OR			EAX,EDX
		JNZ			.mmxFinishEndian
		; (3) finish if any diff detected
		MOVD		EDX,mm5 ; low 4 chars (s1-s2)
		MOVD		ECX,mm6 ; high 4 chars (s1-s2)
		OR			EDX,EDX
		JNZ			SHORT .CmpLow4Bytes
		OR			ECX,ECX
		JNZ			SHORT .CmpHigh4Bytes
		; all fine => equal and no endian zero => loop to next 8 bytes
		LEA			ESI,[ESI+8]
		LEA			EDI,[EDI+8]
		MOVQ		mm0,[ESI]
		MOVQ		mm7,[EDI]
		JMP			SHORT .CmpMMXLoop

.CmpHigh4Bytes:
		MOV			EDX,ECX ; EDX = high 4 chars (s1-s2)
.CmpLow4Bytes:
		CMP			DL,0
		MOVZX		EAX,DL ; => EAX=0 + AL = DL
		JNZ			SHORT .EndStrCmp
		CMP			DH,0
		MOV			AL,DH
		JNZ			SHORT .EndStrCmp
		SHLD        EAX,EDX,16 ; EAX = EDX >> 16  EAX should be equal to zero
		CMP			AL,0
		JNZ			SHORT .EndStrCmp
		MOV			AL,AH ; EAX >> 8 move to next byte
		JMP			SHORT .EndStrCmp

; input mm0 = source 8 bytes; mm7 = dest 8 bytes; mm5 = low diff 4 chars; mm6 = high diff 4 chars;
.mmxFinishEndian:
		; try low 4 bytes
		XOR			ECX,ECX
		PAND		mm0,mm7
		MOVD		EAX,mm5
		MOVD		EDX,mm0
.F4Handle:
		CMP			AL,0 ; not equal ?
		JNE			SHORT .EndStrCmp
		CMP			DL,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		OR			AL,AH ; AL=AH (as AL zero) and compare with zero "not equal ?"
		JNZ			SHORT .EndStrCmp
		CMP			DH,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		SHR			EAX,16
		SHR			EDX,16
		CMP			AL,0 ; not equal ?
		JNE			SHORT .EndStrCmp
		CMP			DL,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		OR			AL,AH ; AL=AH (as AL zero) and compare with zero "not equal ?"
		JNZ			SHORT .EndStrCmp
		CMP			DH,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
; try high 4 bytes
.FHigh4:
		PSRLQ		mm0,32
		MOVD		EAX,mm6
		MOVD		EDX,mm0
		JMP			SHORT .F4Handle

.EndStrCmp:
		MOVSX		EAX,AL

		POP		    ESI
		POP		    EDI

    RETURN

ALIGN 32
SECTION	.data
