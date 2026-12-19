 %include "PARAM.MAC"

; Multi thread safe functions

; GLOBAL Function****
GLOBAL	_SurfCopyRaw,_DgMemCpy, _DgStrCpy, _DgStrCmp, _DgStrLen
GLOBAL	_ProtectSetPalette,_ProtectViewSurf, _ProtectSetWindowVBE
GLOBAL	_ProtectViewSurfWaitVR,_DgWaitVSync,_GetMaxResVSetSurf, _BlndCol16
GLOBAL  _SensPoly,_ValidSPoly

; GLOBAL DATA
GLOBAL  _DgNanoSurf, _dummyDBMFONT, _RendFrontSurf, _RendSurf
GLOBAL  QBlue16Mask, QGreen16Mask, QRed16Mask, WBGR16Mask
GLOBAL  PntInitCPTDbrd, DGDQ0_1_2_3, DGDQInitCPTDbrd, NegDecPosInc, MaxPolyDeltaDim
GLOBAL  MaskB_RGB16, MaskG_RGB16, MaskR_RGB16, RGB16_PntNeg, Mask2B_RGB16, Mask2G_RGB16, Mask2R_RGB16
GLOBAL  RGBDebMask_GGG, RGBDebMask_IGG, RGBDebMask_GIG, RGBDebMask_IIG, RGBDebMask_GGI, RGBDebMask_IGI, RGBDebMask_GII, RGBDebMask_III
GLOBAL  RGBFinMask_GGG, RGBFinMask_IGG, RGBFinMask_GIG, RGBFinMask_IIG, RGBFinMask_GGI, RGBFinMask_IGI, RGBFinMask_GII, RGBFinMask_III


; EXTERN DATA
EXTERN	_SetPalPMI, _WindowControlPMI, _ViewAddressPMI, _CurPalette, _ShiftPal, _VSurf, _NbVDgSurf
EXTERN	_EnableMPIO,_SelMPIO, _CurViewVSurf

SECTION .text
[BITS 32]
ALIGN 32

_BlndCol16:
  ARG SrcCol16, 4, DstCol16, 4, BlndVal16, 4

            MOV         ECX,[EBP+BlndVal16] ;
            MOV         EAX,[EBP+SrcCol16] ;
            AND         ECX,BYTE BlendMask
            MOV         EDX,[EBP+DstCol16] ;
            JZ          .FinBlndCol16
            CMP         CL,31
            JZ          .ChooseDst16
			MOVD		mm0,EDX
			MOVD		mm1,EDX
			MOVD		mm2,EDX

			MOV       	EBX,EAX ;
			MOV       	ECX,EAX ;
			MOV       	EDX,EAX ;
			AND			EBX,[QBlue16Mask] ; EBX = Bclr16
			SHR			EAX,24
			AND			ECX,[QGreen16Mask] ; ECX = Gclr16
			AND			AL,BlendMask ; remove any ineeded bits
			JZ			.FinBlndCol16 ; nothing 0 is the source
			AND			EDX,[QRed16Mask] ; EDX = Rclr16
			XOR			AL,BlendMask ; 31-blendsrc
			MOV			BP,AX
			SHL			EBP,16
			OR			BP,AX
			XOR			AL,BlendMask ; 31-blendsrc
			INC			AL
			SHR			DX,5 ; right shift red 5bits
			IMUL		BX,AX
			IMUL		CX,AX
			IMUL		DX,AX
			MOVD		mm3,EBX
			MOVD		mm4,ECX
			MOVD		mm5,EDX
			MOVD		mm7,EBP

            ;------------
			PAND		mm0,[QBlue16Mask]
			PAND		mm1,[QGreen16Mask]
			PAND		mm2,[QRed16Mask]
			PMULLW		mm0,mm7 ; [blend_src]
			PSRLW		mm2,5
			PMULLW		mm1,mm7 ; [blend_src]
			PMULLW		mm2,mm7 ; [blend_src]
			PADDW		mm0,mm3
			PADDW		mm1,mm4
			PADDW		mm2,mm5
			PSRLW		mm0,5
			PSRLW		mm1,5
			PAND		mm2,[QRed16Mask]
			;PAND		mm0,[QBlue16Mask]
			PAND		mm1,[QGreen16Mask]
			POR			mm0,mm2
			POR			mm0,mm1

			MOVD		EAX,mm0

            JMP         .FinBlndCol16
.ChooseDst16:
            MOV         EAX,EDX
.FinBlndCol16:


      RETURN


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
		MOVZX		EAX,BYTE [ESI]
		MOVZX		EDX,BYTE [EDI]
		MOV			ECX,EAX
		LEA			ESI,[ESI+1]
		SUB			EAX,EDX
		JECXZ		.EndStrCmp1
		JNZ			SHORT .EndStrCmp1
		OR			EDX,EDX
		LEA			EDI,[EDI+1]
		JZ			SHORT .EndStrCmp1
		JMP			SHORT .Align8CmpLoop

.EndStrCmp1:
		POP		    ESI
		POP		    EDI

    MMX_RETURN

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
		PAND		mm1,mm3 ; combine comparison with '0' endian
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

.F4Loop:
		CMP			AL,0 ; not equal ?
		JNE			SHORT .EndStrCmp
		CMP			DL,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		OR			AL,AH ; AL=AH (as AL zero) and compare with zero "not equal ?"
		JNZ			SHORT .EndStrCmp
		CMP			DH,0 ; endian s1|s2
		JE			SHORT .EndStrCmp
		SHR			EDX,16
		SHR			EAX,16
		JNZ			SHORT .F4Loop
; try high 4 bytes
.FHigh4:
		PSRLQ		mm0,32
		MOVD		EAX,mm6
		MOVD		EDX,mm0
		JMP			SHORT .F4Loop

.EndStrCmp:
		MOVSX		EAX,AL

		POP		    ESI
		POP		    EDI

    MMX_RETURN


ALIGN 8
_DgMemCpy:
    ARG	PMemCDst, 4, PMemCSrc, 4, PMemCSize, 4
		PUSH	    ESI
		PUSH		EDI

		MOV		    ESI,[EBP+PMemCSrc]
		MOV		    EDI,[EBP+PMemCDst]
		MOV		    EBP,[EBP+PMemCSize]
        JMP         _SurfCopyRaw.DoMemCpy

ALIGN 8
_SurfCopyRaw:
	ARG	PDstSrf, 4, PSrcSrf, 4
		PUSH	    ESI
		PUSH		EDI

		MOV		    ESI,[EBP+PSrcSrf]
		MOV		    EDI,[EBP+PDstSrf]
		MOV		    EBP,[ESI+DuglSurf.SizeSurf]

		MOV		    EDI,[EDI+DuglSurf.rlfb]
		MOV		    ESI,[ESI+DuglSurf.rlfb]
.DoMemCpy:
		CMP         EBP,8
        LEA         ECX,[ECX-ECX]
		JL          .CopyDAp

		TEST		EDI,0x7
		JZ		    .CpyMMX
.CopyBAv:
        TEST		EDI,0x1
		JZ		    .PasCopyBAv
		OR		    EBP,EBP
		JZ		    .FinSurfCopy
		DEC		    EBP
		MOVSB
.PasCopyBAv:
.CopyWAv:
        TEST		EDI,0x2
		JZ		    .PasCopyWAv
		CMP		    EBP,BYTE 2
		JL		    .CopyBAp
		SUB		    EBP,BYTE 2
		MOVSW
.PasCopyWAv:
.CopyDAv:
        TEST		EDI,0x4
		JZ		    .PasCopyDAv
		CMP		    EBP,BYTE 4
		JL		    .CopyWAp
		SUB		    EBP,BYTE 4
		MOVSD
.PasCopyDAv:
.CpyMMX:
        SHLD        ECX,EBP,26 ; ECX = EBP >> 6  ECX should be equal to zero

		JZ		    .PasCpyMMXBloc
		AND		    EBP,BYTE 0x3F
.BcCpyMMXBloc:
		MOVQ		mm0,[ESI]
		MOVQ		mm1,[ESI+32]
		MOVQ		mm2,[ESI+8]
		MOVQ		mm3,[ESI+40]
		MOVQ		mm4,[ESI+16]
		MOVQ		mm5,[ESI+48]
		MOVQ		mm6,[ESI+24]
		MOVQ		mm7,[ESI+56]
		MOVQ		[EDI],mm0
		MOVQ		[EDI+32],mm1
		MOVQ		[EDI+8],mm2
		MOVQ		[EDI+40],mm3
		MOVQ		[EDI+16],mm4
		MOVQ		[EDI+48],mm5
		MOVQ		[EDI+24],mm6
		MOVQ		[EDI+56],mm7
		DEC		    ECX
		LEA		    ESI,[ESI+64]
		LEA		    EDI,[EDI+64]
		JNZ		    .BcCpyMMXBloc
.PasCpyMMXBloc:
        SHLD        ECX,EBP,29 ; ECX = EBP >> 3  ECX should be equal to zero
		JZ		    .PasCpyMMX
		AND		    EBP,BYTE 7
.BcCpyMMX:
		MOVQ		mm0,[ESI]
		MOVQ		[EDI],mm0
		DEC		    ECX
		LEA		    ESI,[ESI+8]
		LEA		    EDI,[EDI+8]
		JNZ		    .BcCpyMMX

.PasCpyMMX:
.CopyDAp:
        CMP		    EBP,BYTE 4
		JL		    .CopyWAp
		SUB		    EBP,BYTE 4
		MOVSD
.PasCopyDAp:
.CopyWAp:
        CMP		    EBP,BYTE 2
		JL		    .CopyBAp
		SUB		    EBP,BYTE 2
		MOVSW
.PasCopyWAp:
.CopyBAp:
        OR		    EBP,EBP
		JZ		    .FinSurfCopy
		MOVSB
.PasCopyBAp:
.FinSurfCopy:

		POP		    EDI
		POP		    ESI
    MMX_RETURN

_GetMaxResVSetSurf:
		MOV		EAX,MaxResV
		FRETURN


_ProtectSetPalette:
	ARG	Dbcol, 4, Nbcol, 4, Tcol, 4

		PUSH		EDI
		PUSH		ESI
		PUSH		EBX
		PUSH		ES

		MOV		EDX,[EBP+Dbcol]
		AND		EDX,BYTE -1
		MOV		ECX,[EBP+Nbcol]
		OR		ECX,ECX
		JS		.FinProtectSP
		JZ		.FinProtectSP
		CMP		ECX,256
		JG		.FinProtectSP

		MOV		AL,[_ShiftPal]
		OR		AL,AL
		JZ		.CopyPal

		MOV		ESI,[EBP+Tcol]
		LEA		EDI,[_CurPalette+EDX*4]
.BcShiftPal:	LODSD
		MOV		EBX,EAX
		SHR		AL,2
		SHR		EBX,16
		SHR		AH,2
		SHR		BL,2
		BSWAP		EAX
		MOV		AH,BL
		DEC		ECX
		BSWAP		EAX
		STOSD
		JNZ		.BcShiftPal
		JMP		SHORT .PasCopyPal
.CopyPal:
		MOV		ESI,[EBP+Tcol]
		LEA		EDI,[_CurPalette+EDX*4]
		REP		MOVSD
.PasCopyPal:
		MOV		EDX,[EBP+Dbcol]
		MOV		ECX,[EBP+Nbcol]
		AND		EDX,BYTE -1
		CMP		BYTE [_EnableMPIO],0
		JE		SHORT .NoMPIOSel
		MOV		AX,[_SelMPIO]
		MOV		ES,AX
.NoMPIOSel:
		MOV		EAX,[_SetPalPMI]
		LEA		EDI,[_CurPalette+EDX*4]
		XOR		EBX,EBX
		CALL		EAX
.FinProtectSP:
		POP		ES
		POP		EBX
		POP		ESI
		POP		EDI

	RETURN

_ProtectViewSurf:
	ARG	NbSurf, 4
		MOVD		mm0,EBX
		MOVD		mm2,ESI
		PUSH		ES

		MOV			ECX,[EBP+NbSurf]
		CMP			ECX,[_NbVDgSurf]
		JNB			.FInNbSurf
		MOV			[_CurViewVSurf],ECX
		IMUL    	ECX,BYTE SurfUtilSize ;SHL ECX,6
		ADD			ECX,DuglSurf.OffVMem ; OffVMem
		ADD			ECX,[_VSurf]
		MOV			EAX,[ECX]   ; EAX = VSurf[NbSurf].OffVMem
		ROR			EAX,2
		XOR			ECX,ECX
		MOV			CX,AX ; CX = OffVMem[2..17]
		SHR			EAX,16
		XOR			EDX,EDX
		MOV			DX,AX ; DX = OffVMem[18..31][0..1]
		XOR			EBX,EBX ; EBX 0
		CMP			BYTE [_EnableMPIO],0
		JE			SHORT .NoMPIOSel
		MOV			AX,[_SelMPIO]
		MOV			ES,AX
.NoMPIOSel:
		MOV			EAX,[_ViewAddressPMI]
		CALL		EAX

.FInNbSurf:
		POP			ES
		MOVD		EBX,mm0
		MOVD		ESI,mm2
		;EMMS
		MMX_RETURN

_ProtectViewSurfWaitVR:
	ARG	NbVRSurf, 4
		MOVD		mm0,EBX
		MOVD		mm2,ESI
		PUSH		ES

		MOV			ECX,[EBP+NbVRSurf]
		CMP			ECX,[_NbVDgSurf]
		JNB			.FInNbSurf
		MOV			[_CurViewVSurf],ECX
		IMUL		ECX,BYTE SurfUtilSize ;SHL		ECX,6
		ADD			ECX,DuglSurf.OffVMem ; OffVMem
		ADD			ECX,[_VSurf]
		MOV			EAX,[ECX]   ; EAX = VSurf[NbSurf].OffVMem
		ROR			EAX,2
		XOR			ECX,ECX
		MOV			CX,AX ; CX = OffVMem[2..17]
		SHR			EAX,16
		XOR			EDX,EDX
		MOV			DX,AX ; DX = OffVMem[18..31][0..1]
		XOR         EBX,EBX
		MOV			BL,0x80
		CMP			BYTE [_EnableMPIO],0
		JE			SHORT .NoMPIOSel
		MOV			AX,[_SelMPIO]
		MOV			ES,AX
.NoMPIOSel:
		MOV			EAX,[_ViewAddressPMI]
		CALL		EAX

.FInNbSurf:
		POP		ES
		MOVD		EBX,mm0
		MOVD		ESI,mm2

    MMX_RETURN


_ProtectSetWindowVBE:
	ARG	PWinBankID, 4, PWinNumber, 4
		PUSH		EBX
		PUSH		EDI
		PUSH		ES

		MOVZX		EBX,WORD [EBP+PWinBankID]
		MOVZX		EDX,WORD [EBP+PWinNumber]

		CMP			BYTE [_EnableMPIO],0
		JE			SHORT .NoMPIOSel
		MOV			AX,[_SelMPIO]
		MOV			ES,AX
.NoMPIOSel:
		MOV			EAX,[_WindowControlPMI]
		CALL		EAX

.EnvWinVBE:
		POP			ES
		POP			EDI
		POP			EBX
	RETURN

_DgWaitVSync:
		MOV		EDX,0x3da
.wait1:		IN		AL,DX
		TEST		AL,0x08
		JNZ		.wait1
.wait2:		IN		AL,DX
		TEST		AL,0x08
		JZ		.wait2
		FRETURN


_ValidSPoly:
	ARG	VPtrListPt, 4
		MOVD		mm7,ESI
		MOVD		mm6,EBX

		MOV			ESI,[EBP+VPtrListPt]

		MOV			ECX,[ESI+8]
		MOV			EAX,[ESI]
		MOV			EBX,[ESI+4]
		MOVQ		mm0,[EAX] ; = XP1, YP1
		MOVQ		mm1,[EBX] ; = XP2, YP2
		MOVQ		mm2,[ECX] ; = XP3, YP3
		MOVQ		mm3,mm0 ; = XP1, YP1
		MOVQ		mm4,mm1 ; = XP2, YP2

;(XP2-XP1)*(YP3-YP2)-(XP3-XP2)*(YP2-YP1)
; s'assure que les points suive le sens inverse de l'aiguille d'une montre
.verifSens:
		PSUBD		mm1,mm0 ; = (XP2-XP1) | (YP2 - YP1)
		PSUBD		mm2,mm4 ; = (XP3-XP2) | (YP3 - YP2)
		MOVD		ECX,mm1 ; = (XP2-XP1)
		MOVD		EDX,mm2 ; = (XP3-XP2)
		PSRLQ		mm1,32
		PSRLQ		mm2,32
		MOVD		ESI,mm1 ; = (YP2-YP1)
		MOVD		EBX,mm2 ; = (YP3-YP2)
		IMUL		ESI,EDX
		IMUL		ECX,EBX
		XOR			EAX,EAX
		CMP			ECX,ESI
		SETG		AL

		MOVD		EBX,mm6
		MOVD		ESI,mm7

	MMX_RETURN

_SensPoly:
	ARG	VSPtrListPt, 4

		MOVD		mm7,ESI
		MOVD		mm6,EBX

		MOV			ESI,[EBP+VSPtrListPt]

		MOV			ECX,[ESI+8]
		MOV			EAX,[ESI]
		MOV			EBX,[ESI+4]
		MOVQ		mm0,[EAX] ; = XP1, YP1
		MOVQ		mm1,[EBX] ; = XP2, YP2
		MOVQ		mm2,[ECX] ; = XP3, YP3
		MOVQ		mm3,mm0 ; = XP1, YP1
		MOVQ		mm4,mm1 ; = XP2, YP2

;(XP2-XP1)*(YP3-YP2)-(XP3-XP2)*(YP2-YP1)
; s'assure que les points suive le sens inverse de l'aiguille d'une montre
.verifSens:
		PSUBD		mm1,mm0 ; = (XP2-XP1) | (YP2 - YP1)
		PSUBD		mm2,mm4 ; = (XP3-XP2) | (YP3 - YP2)
		MOVD		EAX,mm1 ; = (XP2-XP1)
		MOVD		EDX,mm2 ; = (XP3-XP2)
		PSRLQ		mm1,32
		PSRLQ		mm2,32
		MOVD		ESI,mm1 ; = (YP2-YP1)
		MOVD		EBX,mm2 ; = (YP3-YP2)
		IMUL		ESI,EDX
		IMUL		EAX,EBX
		SUB			EAX,ESI

		MOVD		EBX,mm6
		MOVD		ESI,mm7

	MMX_RETURN

SECTION .data   ALIGN=32

_DgNanoSurf:
NScanLine           DD      2
Nrlfb               DD      NOffVMem
NOrgX               DD      0
NOrgY               DD      0
NMaxX               DD      0
NMaxY               DD      0
NMinX               DD      0
NMinY               DD      0;-----------------------
NMask               DD      0
NResH               DD      1
NResV               DD      1
Nvlfb               DD      NOffVMem
NNegScanLine        DD      -2
NOffVMem            DD      0
NBitsPixel          DD      16
NSizeSurf           DD      2;-----------------------
_dummyDBMFONT:
dBMCharsSSurfs      DD    256 dup (_DgNanoSurf)
dBMCharsPlusX       DD    256 dup (0)
dBMCharsWidth       DD    256 dup (1)
dBMCharsHeight      DD    256 dup (1)
dBMCharsXOffset     DD    256 dup (0)
dBMCharsYOffset     DD    256 dup (0)
dBMCharsGHeight     DD    1
dBMCharsGLineHeight DD    1
dBMCharX            DD    0
dBMCharY            DD    0
dBMCharCurChar      DD    0
dBMCharsMainSurf    DD    0
dBMCharsRendX       DD    0
dBMCharsRendY       DD    0;--------------


PntInitCPTDbrd		DD	0,((1<<Prec)-1)
Temp2				DD	0
MaskB_RGB16			DD	0x1f	 ; blue bits 0->4
MaskG_RGB16			DD	0x3f<<5  ; green bits 5->10
MaskR_RGB16			DD	0x1f<<11 ; red bits 11->15
RGB16_PntNeg		DD	((1<<Prec)-1) ;----------
Mask2B_RGB16		DD	0x1f,0x1f ; blue bits 0->4
Mask2G_RGB16		DD	0x3f<<5,0x3f<<5  ; green bits 5->10 ;----------
Mask2R_RGB16		DD	0x1f<<11,0x1f<<11 ; red bits 11->15
RGBDebMask_GGG		DD	0,0,0,0
RGBDebMask_IGG		DD	((1<<Prec)-1),0,0,0
RGBDebMask_GIG		DD	0,((1<<(Prec+5))-1),0,0
RGBDebMask_IIG		DD	((1<<Prec)-1),((1<<(Prec+5))-1),0,0
RGBDebMask_GGI		DD	0,0,((1<<(Prec+11))-1),0
RGBDebMask_IGI		DD	((1<<Prec)-1),0,((1<<(Prec+11))-1),0
RGBDebMask_GII		DD	0,((1<<(Prec+5))-1),((1<<(Prec+11))-1),0
RGBDebMask_III		DD	((1<<Prec)-1),((1<<(Prec+5))-1),((1<<(Prec+11))-1),0

RGBFinMask_GGG		DD	((1<<Prec)-1),((1<<(Prec+5))-1),((1<<(Prec+11))-1),0
RGBFinMask_IGG		DD	0,((1<<(Prec+5))-1),((1<<(Prec+11))-1),0
RGBFinMask_GIG		DD	((1<<Prec)-1),0,((1<<(Prec+11))-1),0
RGBFinMask_IIG		DD	0,0,((1<<(Prec+11))-1),0
RGBFinMask_GGI		DD	((1<<Prec)-1),((1<<(Prec+5))-1),0,0
RGBFinMask_IGI		DD	0,((1<<(Prec+5))-1),0,0
RGBFinMask_GII		DD	((1<<Prec)-1),0,0,0
RGBFinMask_III		DD	0,0,0,0
; BLENDING 16BPP ----------
QBlue16Mask			DW	CMaskB_RGB16,CMaskB_RGB16,CMaskB_RGB16,CMaskB_RGB16
QGreen16Mask		DW	CMaskG_RGB16,CMaskG_RGB16,CMaskG_RGB16,CMaskG_RGB16
QRed16Mask			DW	CMaskR_RGB16,CMaskR_RGB16,CMaskR_RGB16,CMaskR_RGB16

; the main Surf 16bpp that DUGL will render to
;   user mostly has to set this as CurSurf unless other intermediate DgSurf
_RendSurf           DD    0
_RendFrontSurf      DD    0
