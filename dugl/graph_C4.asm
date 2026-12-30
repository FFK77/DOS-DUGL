
; rename global functions and vars to allow multi-core!
; GLOBAL Functions
%define _DgSetCurSurf                _DgSetCurSurf_C4
%define _DgSetSrcSurf                _DgSetSrcSurf_C4
%define _DgGetCurSurf                _DgGetCurSurf_C4
%define _DgClear16                   _DgClear16_C4
%define _ClearSurf16                 _ClearSurf16_C4
%define _Bar16                       _Bar16_C4
%define _InBar16                     _InBar16_C4
%define _BarBlnd16                   _BarBlnd16_C4
%define _InBarBlnd16                 _InBarBlnd16_C4
%define _DgPutPixel16                _DgPutPixel16_C4
%define _DgCPutPixel16               _DgCPutPixel16_C4
%define _DgGetPixel16                _DgGetPixel16_C4
%define _DgCGetPixel16               _DgCGetPixel16_C4

%define _line16                      _line16_C4
%define _Line16                      _Line16_C4
%define _linemap16                   _linemap16_C4
%define _LineMap16                   _LineMap16_C4
%define _lineblnd16                  _lineblnd16_C4
%define _LineBlnd16                  _LineBlnd16_C4
%define _linemapblnd16               _linemapblnd16_C4
%define _LineMapBlnd16               _LineMapBlnd16_C4
%define _Poly16                      _Poly16_C4
%define _RePoly16                    _RePoly16_C4
%define _PutSurf16                   _PutSurf16_C4
%define _PutMaskSurf16               _PutMaskSurf16_C4
%define _PutSurfBlnd16               _PutSurfBlnd16_C4
%define _PutMaskSurfBlnd16           _PutMaskSurfBlnd16_C4
%define _PutSurfTrans16              _PutSurfTrans16_C4
%define _PutMaskSurfTrans16          _PutMaskSurfTrans16_C4
%define _ResizeViewSurf16            _ResizeViewSurf16_C4
%define _MaskResizeViewSurf16        _MaskResizeViewSurf16_C4
%define _TransResizeViewSurf16       _TransResizeViewSurf16_C4
%define _MaskTransResizeViewSurf16   _MaskTransResizeViewSurf16_C4
%define _BlndResizeViewSurf16        _BlndResizeViewSurf16_C4
%define _MaskBlndResizeViewSurf16    _MaskBlndResizeViewSurf16_C4
%define _SurfMaskCopyBlnd16          _SurfMaskCopyBlnd16_C4
%define _SurfMaskCopyTrans16         _SurfMaskCopyTrans16_C4
%define _SetCurBMFont                _SetCurBMFont_C4
%define _OutTextBM16                 _OutTextBM16_C4

; GLOBAL vars
%define _CurSurf                     _CurSurf_C4
%define _SrcSurf                     _SrcSurf_C4
%define _TPolyAdDeb                  _TPolyAdDeb_C4
%define _TPolyAdFin                  _TPolyAdFin_C4
%define _TexXDeb                     _TexXDeb_C4
%define _TexXFin                     _TexXFin_C4
%define _TexYDeb                     _TexYDeb_C4
%define _TexYFin                     _TexYFin_C4
%define _PColDeb                     _PColDeb_C4
%define _PColFin                     _PColFin_C4
%define _DebYPoly                    _DebYPoly_C4
%define _FinYPoly                    _FinYPoly_C4
%define _PolyMaxY                    _PolyMaxY_C4
%define _PolyMinY                    _PolyMinY_C4
%define _LastPolyStatus              _LastPolyStatus_C4
%define _PolyCheckCorners            _PolyCheckCorners_C4

%define _vlfb                        _vlfb_C4
%define _rlfb                        _rlfb_C4
%define _ResH                        _ResH_C4
%define _ResV                        _ResV_C4
%define _MaxX                        _MaxX_C4
%define _MaxY                        _MaxY_C4
%define _MinX                        _MinX_C4
%define _MinY                        _MinY_C4
%define _OrgY                        _OrgY_C4
%define _OrgX                        _OrgX_C4
%define _SizeSurf                    _SizeSurf_C4
%define _OffVMem                     _OffVMem_C4
%define _BitsPixel                   _BitsPixel_C4
%define _ScanLine                    _ScanLine_C4
%define _Mask                        _Mask_C4
%define _NegScanLine                 _NegScanLine_C4

%define Svlfb                       Svlfb_C4
%define Srlfb                       Srlfb_C4
%define SResH                       SResH_C4
%define SResV                       SResV_C4
%define SMaxX                       SMaxX_C4
%define SMaxY                       SMaxY_C4
%define SMinX                       SMinX_C4
%define SMinY                       SMinY_C4
%define SOrgY                       SOrgY_C4
%define SOrgX                       SOrgX_C4
%define SSizeSurf                   SSizeSurf_C4
%define SOffVMem                    SOffVMem_C4
%define SBitsPixel                  SBitsPixel_C4
%define SScanLine                   SScanLine_C4
%define SMask                       SMask_C4
%define SNegScanLine                SNegScanLine_C4

%define _CurDBMFONT                  _CurDBMFONT_C4
%define _SetCurBMFont                _SetCurBMFont_C4

; redefine FILLRET and some jumps as renaming fail to update them
%macro  FILLRET16_C4    0
    JMP _Poly16_C4.PasDrawPoly
%endmacro


%define FILLRET16                   FILLRET16_C4
%define _Line16.DoLine16             _Line16_C4.DoLine16
%define _LineMap16.DoLine16          _LineMap16_C4.DoLine16
%define _LineBlnd16.DoLine16         _LineBlnd16_C4.DoLine16
%define _LineMapBlnd16.DoLine16      _LineMapBlnd16_C4.DoLine16
%define _InBar16.CommonInBar16       _InBar16_C4.CommonInBar16
%define _InBar16.EndInBar            _InBar16_C4.EndInBar
%define _InBarBlnd16.EndInBlndBar    _InBarBlnd16_C4.EndInBlndBar
%define _InBarBlnd16.CommonInBar16   _InBarBlnd16_C4.CommonInBar16
%define _Poly16.PasDrawPoly          _Poly16_C4.PasDrawPoly

%include "graph.asm"
