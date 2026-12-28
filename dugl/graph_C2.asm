
; rename global functions and vars to allow multi-core!
; GLOBAL Functions
%define _DgSetCurSurf                _DgSetCurSurf_C2
%define _DgSetSrcSurf                _DgSetSrcSurf_C2
%define _DgGetCurSurf                _DgGetCurSurf_C2
%define _DgClear16                   _DgClear16_C2
%define _ClearSurf16                 _ClearSurf16_C2
%define _Bar16                       _Bar16_C2
%define _InBar16                     _InBar16_C2
%define _BarBlnd16                   _BarBlnd16_C2
%define _InBarBlnd16                 _InBarBlnd16_C2
%define _DgPutPixel16                _DgPutPixel16_C2
%define _DgCPutPixel16               _DgCPutPixel16_C2
%define _DgGetPixel16                _DgGetPixel16_C2
%define _DgCGetPixel16               _DgCGetPixel16_C2

%define _line16                      _line16_C2
%define _Line16                      _Line16_C2
%define _linemap16                   _linemap16_C2
%define _LineMap16                   _LineMap16_C2
%define _lineblnd16                  _lineblnd16_C2
%define _LineBlnd16                  _LineBlnd16_C2
%define _linemapblnd16               _linemapblnd16_C2
%define _LineMapBlnd16               _LineMapBlnd16_C2
%define _Poly16                      _Poly16_C2
%define _RePoly16                    _RePoly16_C2
%define _PutSurf16                   _PutSurf16_C2
%define _PutMaskSurf16               _PutMaskSurf16_C2
%define _PutSurfBlnd16               _PutSurfBlnd16_C2
%define _PutMaskSurfBlnd16           _PutMaskSurfBlnd16_C2
%define _PutSurfTrans16              _PutSurfTrans16_C2
%define _PutMaskSurfTrans16          _PutMaskSurfTrans16_C2
%define _ResizeViewSurf16            _ResizeViewSurf16_C2
%define _MaskResizeViewSurf16        _MaskResizeViewSurf16_C2
%define _TransResizeViewSurf16       _TransResizeViewSurf16_C2
%define _MaskTransResizeViewSurf16   _MaskTransResizeViewSurf16_C2
%define _BlndResizeViewSurf16        _BlndResizeViewSurf16_C2
%define _MaskBlndResizeViewSurf16    _MaskBlndResizeViewSurf16_C2
%define _SurfMaskCopyBlnd16          _SurfMaskCopyBlnd16_C2
%define _SurfMaskCopyTrans16         _SurfMaskCopyTrans16_C2
%define _SetCurBMFont                _SetCurBMFont_C2
%define _OutTextBM16                 _OutTextBM16_C2

; GLOBAL vars
%define _CurSurf                     _CurSurf_C2
%define _SrcSurf                     _SrcSurf_C2
%define _TPolyAdDeb                  _TPolyAdDeb_C2
%define _TPolyAdFin                  _TPolyAdFin_C2
%define _TexXDeb                     _TexXDeb_C2
%define _TexXFin                     _TexXFin_C2
%define _TexYDeb                     _TexYDeb_C2
%define _TexYFin                     _TexYFin_C2
%define _PColDeb                     _PColDeb_C2
%define _PColFin                     _PColFin_C2
%define _DebYPoly                    _DebYPoly_C2
%define _FinYPoly                    _FinYPoly_C2
%define _PolyMaxY                    _PolyMaxY_C2
%define _PolyMinY                    _PolyMinY_C2
%define _LastPolyStatus              _LastPolyStatus_C2
%define _PolyCheckCorners            _PolyCheckCorners_C2

%define _vlfb                        _vlfb_C2
%define _rlfb                        _rlfb_C2
%define _ResH                        _ResH_C2
%define _ResV                        _ResV_C2
%define _MaxX                        _MaxX_C2
%define _MaxY                        _MaxY_C2
%define _MinX                        _MinX_C2
%define _MinY                        _MinY_C2
%define _OrgY                        _OrgY_C2
%define _OrgX                        _OrgX_C2
%define _SizeSurf                    _SizeSurf_C2
%define _OffVMem                     _OffVMem_C2
%define _BitsPixel                   _BitsPixel_C2
%define _ScanLine                    _ScanLine_C2
%define _Mask                        _Mask_C2
%define _NegScanLine                 _NegScanLine_C2

%define Svlfb                       Svlfb_C2
%define Srlfb                       Srlfb_C2
%define SResH                       SResH_C2
%define SResV                       SResV_C2
%define SMaxX                       SMaxX_C2
%define SMaxY                       SMaxY_C2
%define SMinX                       SMinX_C2
%define SMinY                       SMinY_C2
%define SOrgY                       SOrgY_C2
%define SOrgX                       SOrgX_C2
%define SSizeSurf                   SSizeSurf_C2
%define SOffVMem                    SOffVMem_C2
%define SBitsPixel                  SBitsPixel_C2
%define SScanLine                   SScanLine_C2
%define SMask                       SMask_C2
%define SNegScanLine                SNegScanLine_C2

%define _CurDBMFONT                  _CurDBMFONT_C2
%define _SetCurBMFont                _SetCurBMFont_C2

; redefine FILLRET and some jumps as renaming fail to update them
%macro  FILLRET16_C2    0
    JMP _Poly16_C2.PasDrawPoly
%endmacro


%define FILLRET16                   FILLRET16_C2
%define _Line16.DoLine16             _Line16_C2.DoLine16
%define _LineMap16.DoLine16          _LineMap16_C2.DoLine16
%define _LineBlnd16.DoLine16         _LineBlnd16_C2.DoLine16
%define _LineMapBlnd16.DoLine16      _LineMapBlnd16_C2.DoLine16
%define _InBar16.CommonInBar16       _InBar16_C2.CommonInBar16
%define _InBar16.EndInBar            _InBar16_C2.EndInBar
%define _InBarBlnd16.EndInBlndBar    _InBarBlnd16_C2.EndInBlndBar
%define _InBarBlnd16.CommonInBar16   _InBarBlnd16_C2.CommonInBar16
%define _Poly16.PasDrawPoly          _Poly16_C2.PasDrawPoly

%include "graph.asm"
