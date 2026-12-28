
; Multi thread safe functions

; GLOBAL Function****
GLOBAL	_SurfCopyRaw,_DgMemCpy, _SurfCopyTrans16, _SurfCopyBlnd16
GLOBAL	_ProtectSetPalette,_ProtectViewSurf, _ProtectSetWindowVBE
GLOBAL	_ProtectViewSurfWaitVR,_DgWaitVSync,_GetMaxResVSetSurf, _BlndCol16
GLOBAL  _SensPoly,_ValidSPoly
GLOBAL  _Poly, _RePoly,_PutSurf,_PutMaskSurf, _Clear
GLOBAL  _PutPixel,_GetPixel,_line,_Line,_linemap,_LineMap

; GLOBAL DATA
GLOBAL  _DgNanoSurf, _dummyDBMFONT, _RendFrontSurf, _RendSurf, _CurViewVSurf, PtrTbDegCol, _TbDegCol
GLOBAL  QBlue16Mask, QGreen16Mask, QRed16Mask, WBGR16Mask
GLOBAL  PntInitCPTDbrd, DGDQ0_1_2_3, DGDQInitCPTDbrd, NegDecPosInc, MaxPolyDeltaDim
GLOBAL  MaskB_RGB16, MaskG_RGB16, MaskR_RGB16, RGB16_PntNeg, Mask2B_RGB16, Mask2G_RGB16, Mask2R_RGB16
GLOBAL  RGBDebMask_GGG, RGBDebMask_IGG, RGBDebMask_GIG, RGBDebMask_IIG, RGBDebMask_GGI, RGBDebMask_IGI, RGBDebMask_GII, RGBDebMask_III
GLOBAL  RGBFinMask_GGG, RGBFinMask_IGG, RGBFinMask_GIG, RGBFinMask_IIG, RGBFinMask_GGI, RGBFinMask_IGI, RGBFinMask_GII, RGBFinMask_III


; EXTERN DATA
EXTERN	_SetPalPMI, _WindowControlPMI, _ViewAddressPMI, _CurPalette, _ShiftPal, _VSurf, _NbVDgSurf
EXTERN	_EnableMPIO,_SelMPIO, _CurViewVSurf
EXTERN  _vlfb,_ResH,_ResV,_MaxX,_MaxY,_MinX, _MinY, _OrgY, _OrgX, _SizeSurf
EXTERN  _OffVMem, _rlfb, _BitsPixel, _ScanLine, _Mask, _NegScanLine
EXTERN  _SrcSurf, _LastPolyStatus
EXTERN  _TPolyAdDeb,_TPolyAdFin,_TexXDeb,_TexXFin,_TexYDeb,_TexYFin,_PColDeb,_PColFin
EXTERN  SScanLine,Srlfb,SOrgX,SOrgY,SMaxX,SMaxY,SMinX,SMinY,SMask,SResH,SResV,Svlfb,SNegScanLine,SOffVMem,SBitsPixel,SSizeSurf

SECTION .text
[BITS 32]
ALIGN 32
%include "GLOBAL.ASM"
%include "GFXGLOB.ASM"
%include "poly.asm"
%include "hzline.asm"
%include "fill.asm"
%include "pts_line.asm"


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

%macro	@TransBlndQ 0
		PAND		mm0,[QBlue16Mask]
		PAND		mm3,[QBlue16Mask]
		PAND		mm1,[QGreen16Mask]
		PAND		mm4,[QGreen16Mask]
		PAND		mm2,[QRed16Mask]
		PMULLW		mm0,mm7 ; [blend_src]
		PAND		mm5,[QRed16Mask]
		PMULLW		mm3,mm6 ; [blend_dst]
		PSRLW		mm2,5
		PMULLW		mm4,mm6 ; [blend_dst]
		PSRLW		mm5,5
		PMULLW		mm1,mm7 ; [blend_src]
		PMULLW		mm2,mm7 ; [blend_src]
		PADDW		mm0,mm3
		PMULLW		mm5,mm6 ; [blend_dst]

		PADDW		mm1,mm4
		PADDW		mm2,mm5
		PSRLW		mm0,5
		PSRLW		mm1,5
		PAND		mm2,[QRed16Mask]
		;PAND		mm0,[QBlue16Mask]
		PAND		mm1,[QGreen16Mask]
		POR			mm0,mm2
		POR			mm0,mm1
%endmacro

ALIGN 8
_SurfCopyTrans16:
	ARG	PDstSrfT, 4, PSrcSrfT, 4, SCTrans, 4
		PUSH		EDI
		PUSH		ESI
		PUSH		EBX

; prepare col blending
		MOV			EAX,[EBP+SCTrans] ;
		AND			EAX,BYTE BlendMask
		JZ			.FinSurfCopy
		MOV			EDX,EAX ;
		INC			EAX

		XOR			DL,BlendMask ; 31-blendsrc
		MOVD		mm7,EAX
		MOVD		mm6,EDX
		PUNPCKLWD	mm7,mm7
		PUNPCKLWD	mm6,mm6
		PUNPCKLDQ	mm7,mm7
		PUNPCKLDQ	mm6,mm6

		MOV			ESI,[EBP+PSrcSrfT]
		MOV			EDI,[EBP+PDstSrfT]
		MOV			EBX,[ESI+DuglSurf.SizeSurf]

		MOV			EDI,[EDI+DuglSurf.rlfb]
		SHR			EBX,1
		MOV			ESI,[ESI+DuglSurf.rlfb]

.BcStBAv:
		TEST		EDI,6  		; qword aligned ?
		JZ			.FPasStBAv
		MOV			AX,[ESI]
		MOV			DX,[EDI]
		DEC			EBX
		MOVD		mm0,EAX
		MOVD		mm3,EDX
		MOVQ		mm1,mm0
		MOVQ		mm4,mm3
		MOVQ		mm2,mm0
		MOVQ		mm5,mm3
		@TransBlndQ
		MOVD		EAX,mm0
		LEA			ESI,[ESI+2]
		STOSW
		JZ			.FinSurfCopy
		JMP			.BcStBAv
.FPasStBAv:
		MOV			ECX,EBX
		SHR			ECX,2
		JZ			.StBAp
;ALIGN 4
.StoMMX:
		MOVQ		mm0,[ESI]
		MOVQ		mm3,[EDI]
		MOVQ		mm1,mm0
		MOVQ		mm4,mm3
		MOVQ		mm2,mm0
		MOVQ		mm5,mm3
		@TransBlndQ
		DEC			ECX
		MOVQ		[EDI],mm0
		LEA			ESI,[ESI+8]
		LEA			EDI,[EDI+8]
		JNZ			.StoMMX
.StBAp:
		AND			EBX,BYTE 3
		JZ			.FinSurfCopy
.BcStBAp:
		MOV			AX,[ESI]
		MOV			DX,[EDI]
		DEC			EBX
		MOVD		mm0,EAX
		MOVD		mm3,EDX
		MOVQ		mm1,mm0
		MOVQ		mm4,mm3
		MOVQ		mm2,mm0
		MOVQ		mm5,mm3
		@TransBlndQ
		MOVD		EAX,mm0
		LEA			ESI,[ESI+2]
		STOSW
		JNZ			.BcStBAp
.PasStBAp:
.FinSurfCopy:

		POP			EBX
		POP			ESI
		POP			EDI
	MMX_RETURN


%macro	@SolidBlndQ 0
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
%endmacro

ALIGN 8
_SurfCopyBlnd16:
	ARG	PDstSrfB, 4, PSrcSrfB, 4, SCBCol, 4
		PUSH		EDI
		PUSH	    ESI
		PUSH		EBX

; prepare col blending
		MOV			EAX,[EBP+SCBCol] ;
		MOV			EBX,EAX ;
		MOV			ECX,EAX ;
		MOV			EDX,EAX ;
		AND			EBX,[QBlue16Mask] ; EBX = Bclr16 | Bclr16
		SHR			EAX,24
		AND			ECX,[QGreen16Mask] ; ECX = Gclr16 | Gclr16
		AND			AL,BlendMask ; remove any ineeded bits
		AND			EDX,[QRed16Mask] ; EDX = Rclr16 | Rclr16
		XOR			AL,BlendMask ; 31-blendsrc
		MOV			DI,AX
		SHL			EDI,16
		OR			DI,AX
		XOR			AL,BlendMask ; 31-blendsrc
		INC			AL
		SHR			DX,5 ; right shift red 5bits
		IMUL		BX,AX
		IMUL		CX,AX
		IMUL		DX,AX
		MOVD		mm3,EBX
		MOVD		mm4,ECX
		MOVD		mm5,EDX
		PUNPCKLWD	mm3,mm3
		PUNPCKLWD	mm4,mm4
		PUNPCKLWD	mm5,mm5
		PUNPCKLDQ	mm3,mm3
		PUNPCKLDQ	mm4,mm4
		MOVD		mm7,EDI
		PUNPCKLDQ	mm5,mm5
		PUNPCKLDQ	mm7,mm7

		MOV			ESI,[EBP+PSrcSrfB]
		MOV			EDI,[EBP+PDstSrfB]
		MOV			EBX,[ESI+DuglSurf.SizeSurf]

		MOV			EDI,[EDI+DuglSurf.rlfb]
		SHR			EBX,1
		MOV			ESI,[ESI+DuglSurf.rlfb]

.BcStBAv:
		TEST		EDI,6  		; dword aligned ?
		JZ			.FPasStBAv
		MOV			AX,[ESI]
		DEC			EBX
		MOVD		mm0,EAX
		MOVD		mm1,EAX
		MOVD		mm2,EAX
		@SolidBlndQ
		MOVD		EAX,mm0
		LEA			ESI,[ESI+2]
		STOSW
		JZ			.FinSurfCopy
		JMP			SHORT .BcStBAv
.FPasStBAv:
		MOV			ECX,EBX
		SHR			ECX,2
		JZ			.StBAp
;ALIGN 4
.StoMMX:
		MOVQ		mm0,[ESI]
		MOVQ		mm1,[ESI]
		MOVQ		mm2,[ESI]
		@SolidBlndQ
		DEC			ECX
		MOVQ		[EDI],mm0
		LEA			ESI,[ESI+8]
		LEA			EDI,[EDI+8]
		JNZ			.StoMMX
.StBAp:
		AND			EBX,BYTE 3
		JZ			.FinSurfCopy
.BcStBAp:
		MOV			AX,[ESI]
		DEC			EBX
		MOVD		mm0,EAX
		MOVD		mm1,EAX
		MOVD		mm2,EAX
		@SolidBlndQ
		MOVD		EAX,mm0
		LEA			ESI,[ESI+2]
		STOSW
		JNZ			.BcStBAp
.FinSurfCopy:

		POP		EBX
		POP		ESI
		POP		EDI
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

; 8 bpp rendering currently without multi-core capability
; structure point { DWORD X, DWORD Y }
_PutPixel:
	ARG	PtrPoint, 4, col, 4

		MOV		EDX,[EBP+PtrPoint]
		MOV		CL,[EBP+col]
		MOV		EAX,[EDX+4]
		MOV		EDX,[EDX]
		IMUL	      EAX,[_NegScanLine]
		ADD		EAX,[_vlfb]
		MOV		[EAX+EDX],CL
    RETURN

_GetPixel:
	ARG	PtrGPoint, 4

		MOV		EDX,[EBP+PtrGPoint]
		MOV		ECX,[_NegScanLine]
		IMUL	      ECX,[EDX+4]
		XOR		EAX,EAX
		MOV		EDX,[EDX]
		;ADD		ECX,EDX
		ADD		ECX,[_vlfb]
		MOV		AL,[ECX+EDX]
	RETURN

_Clear:
	ARG	clrcol, 4

		PUSH		EDI
		PUSH		ESI
		PUSH		EBX

		MOV		EAX,[EBP+clrcol]
		MOV		AH,AL
		MOV		ECX,EAX
		MOV		ESI,[_SizeSurf]
		BSWAP		EAX
		MOV		EDI,[_rlfb]
		MOV		AX,CX
		@SolidHLine

		POP		EBX
		POP		ESI
		POP		EDI

    MMX_RETURN


_RePoly:
    ARG RePtrListPt, 4, ReSSurf, 4, ReTypePoly, 4, ReColPoly, 4

            PUSH        ESI
            PUSH        EBX
            PUSH        EDI

            ;CMP         [LastPolyStatus], BYTE 'N'
            MOV         EAX,[EBP+ReTypePoly]
            MOV			EBX,[EBP+ReColPoly]
            ;JE			_Poly16.PasDrawPoly
            TEST		EAX,POLY_FLAG_DBL_SIDED
            JZ			SHORT .DblSideCheck ; not a double-sided RePoly16 ?
.doRePoly:
            AND         EAX,DEL_POLY_FLAG_DBL_SIDED
            MOV         ECX,[EBP+ReSSurf]
            MOV         [clr],EBX
            MOV         [SSSurf],ECX
            CMP         [_LastPolyStatus], BYTE 'I' ; last render IN ?
            JNE			.ClipRepoly
            JMP			[InFillPolyProc+EAX*4]
.ClipRepoly:
			JMP			[ClFillPolyProc+EAX*4]
.DblSideCheck:
			; if this is a reversed dbl_sided then skip repoly
			CMP			DWORD [PPtrListPt], ReversedPtrListPt
			JNE			SHORT .doRePoly
			JMP			_Poly.PasDrawPoly

;****************************************************************************
; struct of PtrlistPt
; 0‚		  DWORD : n count of PtrPoint
; 1‚.. n‚  DWORD : PtrP1(X1,Y1,Z1,XT1,YT1)...PtrPn(Xn,Yn,Zn,XTn,YTn)
;****************************************************************************
; TypePoly POLY_SOLID				= 0	 FIELDS USED (X,Y)
; TypePoly POLY_TEXT				= 1	 FIELDS USED (X,Y,XT,YT)
; TypePoly POLY_MASK_TEXT			= 2	 FIELDS USED (X,Y,XT,YT)
; TypePoly POLY_FLAT_DEG			= 3	 FIELDS USED (X,Y,DEG)
; TypePoly POLY_DEG		    		= 4	 FIELDS USED (X,Y,DEG)
; TypePoly POLY_FLAT_DEG_TEXT		= 5	 FIELDS USED (X,Y,XT,YT,DEG)
; TypePoly POLY_MASK_FLAT_DEG_TEXT 	= 6	 FIELDS USED (X,Y,XT,YT,DEG)
; TypePoly POLY_DEG_TEXT			= 7	 FIELDS USED (X,Y,XT,YT,DEG)
; TypePoly POLY_MASK_DEG_TEXT		= 8	 FIELDS USED (X,Y,XT,YT,DEG)
; TypePoly POLY_EFF_FDEG			= 9	 FIELDS USED (X,Y,XT,YT,DEG)
; TypePoly POLY_EFF_DEG				= 10 FIELDS USED (X,Y,XT,YT,DEG)
; TypePoly POLY_EFF_COLCONV			= 11 FIELDS USED (X,Y)
;****************************************************************************
; FLAGS :
POLY_FLAG_DBL_SIDED	EQU	0x80000000
DEL_POLY_FLAG_DBL_SIDED	EQU	0x7FFFFFFF

;****************************************************************************
ALIGN 8
_Poly:
	ARG	PtrListPt, 4, SSurf, 4, TypePoly, 4, ColPoly, 4

		PUSH        ESI
		PUSH        EBX
		MOV			ESI,[EBP+PtrListPt]
		PUSH        EDI

		LODSD		; MOV EAX,[ESI];  ADD ESI,4
        MOV         [_LastPolyStatus], BYTE 'N' ; default no render
		MOV			[NbPPoly],EAX
		MOV			ECX,[ESI+8]
		MOV			EAX,[ESI]
		MOV			EBX,[ESI+4]
		MOVQ		mm0,[EAX] ; = XP1, YP1
		MOVQ		mm1,[EBX] ; = XP2, YP2
		MOVQ		mm2,[ECX] ; = XP3, YP3
		MOVQ		mm3,mm0 ; = XP1, YP1
		MOVQ		mm4,mm1 ; = XP2, YP2
		MOVQ		[XP1],mm0 ; XP1, YP1

;(XP2-XP1)*(YP3-YP2)-(XP3-XP2)*(YP2-YP1)
; s'assure que les points suive le sens inverse de l'aiguille d'une montre
.verifSens:
		PSUBD		mm1,mm0 ; = (XP2-XP1) | (YP2 - YP1)
		PSUBD		mm2,mm4 ; = (XP3-XP2) | (YP3 - YP2)
		MOVD		EAX,mm1 ; = (XP2-XP1)
		MOVD		EDX,mm2 ; = (XP3-XP2)
		PSRLQ		mm1,32
		PSRLQ		mm2,32
		MOVD		EDI,mm1 ; = (YP2-YP1)
		MOVD		EBX,mm2 ; = (YP3-YP2)
		IMUL		EDI,EDX
		IMUL		EAX,EBX
		CMP			EAX,EDI

		JL			.TstSiDblSide ; si <= 0 alors pas ok
		JZ			.PasDrawPoly ; ignore poly if first 3 points aligned

;****************
.DrawPoly:
		; Sauvegarde les parametre et libere EBP
		MOV			EAX,[EBP+TypePoly]
		MOV			EBX,[EBP+ColPoly]
		AND     	EAX,DEL_POLY_FLAG_DBL_SIDED
		MOV			ECX,[EBP+SSurf]
		MOV			[PType],EAX
		MOV			[clr],EBX
		MOV			[PPtrListPt],ESI
		MOV			EDI,[NbPPoly]
		MOV			[SSSurf],ECX
;-new born determination--------------
		MOV			EBP,EDI
		MOVQ		mm1,mm3 ; init min = XP1 | YP1
		MOVQ		mm2,mm3 ; init max = XP1 | YP1
		DEC			EBP ; = [NbPPoly] - 1
		DEC			EDI ; " "
.PBoucMnMxXY:
		MOV			EAX,[ESI+EBP*4] ; = XN, YN
		MOVQ		mm0,[EAX] ; = XN, YN
		MOVQ		mm3,mm1 ; = min (x|y)
		MOVQ		mm4,mm2 ; = max (x|y)
		PCMPGTD		mm3,mm0 ; mm3 = min(x|y) > (xn|yn)
		PCMPGTD		mm4,mm0 ; mm4 = max(x|y) > (xn|yn)
		MOVQ		mm5,mm3 ;
		MOVQ		mm6,mm4 ;
		PAND		mm3,mm0 ; mm3 = ((xn|yn) < min(x|y)) ? (xn|yn) : (0|0)
		PANDN		mm4,mm0 ; mm4 = ((xn|yn) > max(x|y)) ? (xn|yn) : (0|0)
		PANDN		mm5,mm1 ; mm5 = ((xn|yn) > min(x|y)) ? min (x|y) : (0|0)
		PAND		mm6,mm2 ; mm6 = ((xn|yn) < max(x|y)) ? max (x|y) : (0|0)
		MOVQ		mm1,mm3
		MOVQ		mm2,mm4
		DEC			EBP
		POR			mm1,mm5
		POR			mm2,mm6
		JNZ			.PBoucMnMxXY

		MOVD		EAX,mm2 ; maxx
		MOVD		ECX,mm1 ; minx
		PSRLQ		mm2,32
		PSRLQ		mm1,32
		MOVD		EBX,mm2 ; maxy
		MOVD		EDX,mm1 ; miny

; poly clipper ? dans l'ecran ? hors de l'ecran ?
; poly clipper ?
		CMP			EAX,[_MaxX]
		JG			.PolyClip
		CMP			EBX,[_MaxY]
		JG			.PolyClip
		CMP			ECX,[_MinX]
		JL			.PolyClip
		CMP			EDX,[_MinY]
		JL			.PolyClip

; trace Poly non Clipper  **************************************************
		;JMP		.PolyClip

		MOV			ECX,[_OrgY]	 ; calcule DebYPoly, FinYPoly
		MOV			EAX,[ESI+EDI*4]
		ADD			EDX,ECX
		ADD			EBX,ECX
		MOV			[DebYPoly],EDX
		MOV			[FinYPoly],EBX
; calcule les bornes horizontal du poly
		MOV			EDX,EDI	; EDX compteur de point = NbPPoly-1
		MOV 		ECX,[EAX]
		MOV 		EBP,[EAX+4]
		MOV			[XP2],ECX
		MOV			[YP2],EBP
		@InCalculerContour
		MOV			EAX,[PType]
		MOV         [_LastPolyStatus], BYTE 'I'; In render
		JMP			[InFillPolyProc+EAX*4]
		;JMP			.PasDrawPoly
.PolyClip:
; hors de l'ecran ? alors fin
		CMP			EAX,[_MinX]
		JL			.PasDrawPoly
		CMP			EBX,[_MinY]
		JL			.PasDrawPoly
		CMP			ECX,[_MaxX]
		JG			.PasDrawPoly
		CMP			EDX,[_MaxY]
		JG			.PasDrawPoly

; trace Poly Clipper  ******************************************************
		MOV			EAX,[_MaxY]	; determine DebYPoly, FinYPoly
		MOV			ECX,[_MinY]
		CMP			EBX,EAX
		JL			.PasSupMxY
		MOV			EBX,EAX
.PasSupMxY:
		CMP			EDX,ECX
		JG			.PasInfMnY
		MOV			EDX,ECX
.PasInfMnY:
		MOV			EBP,[_OrgY]	  ; Ajuste [DebYPoly],[FinYPoly]
		MOV			EAX,[ESI+EDI*4]
		ADD			EDX,EBP
		ADD			EBX,EBP
		MOV			[DebYPoly],EDX
		MOV			[FinYPoly],EBX
		MOV			EDX,EDI ; ; EDX compteur de point = NbPPoly-1
		MOV 		ECX,[EAX]
		MOV 		EBP,[EAX+4]
		MOV			[XP2],ECX
		MOV			[YP2],EBP
		MOVD		mm4,ECX
		MOVD		mm5,EBP		; sauvegarde xp2,yp2
		@ClipCalculerContour

		CMP			DWORD [DebYPoly],BYTE (-1)
		MOV			EAX,[PType]
		JE			.PasDrawPoly
        MOV         [_LastPolyStatus], BYTE 'C' ; Clip render
		JMP			[ClFillPolyProc+EAX*4]
.PasDrawPoly:

		POP         EDI
		POP         EBX
		POP         ESI

	MMX_RETURN

.TstSiDblSide:
		TEST		BYTE [EBP+TypePoly+3],POLY_FLAG_DBL_SIDED >> 24
		MOV			ECX,[NbPPoly]
		JZ			.PasDrawPoly
		; swap all points except P1 !
		MOV         EAX,[ESI]
		MOV         EDX,ReversedPtrListPt
		DEC         ECX
		MOV         [EDX],EAX

		LEA         EDI,[ESI+ECX*4]
		LEA         EBX,[EDX+4] ; P1 already copied
		MOV         ESI,EDX ; update [PPtrListPt] In ESI
.BcSwapPts:
		MOV         EAX,[EDI]
		MOV         [EBX],EAX
		SUB         EDI,BYTE 4
		DEC         ECX
		LEA         EBX,[EBX+4]
		JNZ         SHORT .BcSwapPts
		JMP         .DrawPoly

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

;* 8bpp poly proc****
InFillPolyProc:
					DD	InFillSOLID,InFillTEXT,InFillMASK_TEXT,InFillFLAT_DEG,InFillDEG
					DD	InFillFLAT_DEG_TEXT,InFillMASK_FLAT_DEG_TEXT
					DD	InFillDEG_TEXT,InFillMASK_DEG_TEXT,InFillEFF_FDEG
					DD	InFillEFF_DEG,InFillEFF_COLCONV
ClFillPolyProc:		DD	ClipFillSOLID,ClipFillTEXT,ClipFillMASK_TEXT,ClipFillFLAT_DEG,ClipFillDEG
					DD	ClipFillFLAT_DEG_TEXT,ClipFillMASK_FLAT_DEG_TEXT
					DD	ClipFillDEG_TEXT,ClipFillMASK_DEG_TEXT
					DD	ClipFillEFF_FDEG,ClipFillEFF_DEG,ClipFillEFF_COLCONV


; the main Surf 16bpp that DUGL will render to
;   user mostly has to set this as CurSurf unless other intermediate DgSurf
_RendSurf           DD    0
_RendFrontSurf      DD    0

SECTION .bss   ALIGN=32

_TbDegCol			RESB	256*64

; reversed PPtrListPt pointer
ReversedPtrListPt   RESD  MaxDblSidePolyPts

XP1					RESD   1
YP1					RESD   1
XP2					RESD   1
YP2					RESD   1
XP3					RESD   1
YP3					RESD   1
Plus  		      	RESD   1
clr					RESD   1;-----------------------
XT1					RESD   1
YT1					RESD   1
XT2					RESD   1
YT2					RESD   1
Col1				RESD   1
Col2				RESD   1
revCol				RESD   1
PutSurfMaxX     	RESD   1;-----------------------
PutSurfMaxY     	RESD   1
PutSurfMinX     	RESD   1
PutSurfMinY     	RESD   1
NbPPoly				RESD   1
DebYPoly			RESD   1
FinYPoly			RESD   1
PType				RESD   1
PType2				RESD   1;-----------------------
PPtrListPt			RESD   1
SSSurf				RESD   1
PntPlusX			RESD   1
PntPlusY			RESD   1
PlusX				RESD   1
PlusY				RESD   1
Plus2				RESD   1
Temp3               RESD   2;-----------------------
Temp				RESD   2
QMulSrcBlend		RESD   2
QMulDstBlend		RESD   2
PlusCol				RESD   1;-----------------------
ChPlus				RESD   1
_CurViewVSurf	    RESD   1
PtrTbDegCol 	    RESD   1
_PtrTbColConv		RESD	1

