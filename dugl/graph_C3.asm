
; rename global functions and vars to allow multi-core!
; GLOBAL Functions
%define _DgSetCurSurf                _DgSetCurSurf_C3
%define _DgSetSrcSurf                _DgSetSrcSurf_C3
%define _DgGetCurSurf                _DgGetCurSurf_C3
%define _DgClear16                   _DgClear16_C3
%define _ClearSurf16                 _ClearSurf16_C3
%define _Bar16                       _Bar16_C3
%define _InBar16                     _InBar16_C3
%define _BarBlnd16                   _BarBlnd16_C3
%define _InBarBlnd16                 _InBarBlnd16_C3
%define _DgPutPixel16                _DgPutPixel16_C3
%define _DgCPutPixel16               _DgCPutPixel16_C3
%define _DgGetPixel16                _DgGetPixel16_C3
%define _DgCGetPixel16               _DgCGetPixel16_C3

%define _line16                      _line16_C3
%define _Line16                      _Line16_C3
%define _linemap16                   _linemap16_C3
%define _LineMap16                   _LineMap16_C3
%define _lineblnd16                  _lineblnd16_C3
%define _LineBlnd16                  _LineBlnd16_C3
%define _linemapblnd16               _linemapblnd16_C3
%define _LineMapBlnd16               _LineMapBlnd16_C3
%define _Poly16                      _Poly16_C3
%define _RePoly16                    _RePoly16_C3
%define _PutSurf16                   _PutSurf16_C3
%define _PutMaskSurf16               _PutMaskSurf16_C3
%define _PutSurfBlnd16               _PutSurfBlnd16_C3
%define _PutMaskSurfBlnd16           _PutMaskSurfBlnd16_C3
%define _PutSurfTrans16              _PutSurfTrans16_C3
%define _PutMaskSurfTrans16          _PutMaskSurfTrans16_C3
%define _ResizeViewSurf16            _ResizeViewSurf16_C3
%define _MaskResizeViewSurf16        _MaskResizeViewSurf16_C3
%define _TransResizeViewSurf16       _TransResizeViewSurf16_C3
%define _MaskTransResizeViewSurf16   _MaskTransResizeViewSurf16_C3
%define _BlndResizeViewSurf16        _BlndResizeViewSurf16_C3
%define _MaskBlndResizeViewSurf16    _MaskBlndResizeViewSurf16_C3
%define _SurfMaskCopyBlnd16          _SurfMaskCopyBlnd16_C3
%define _SurfMaskCopyTrans16         _SurfMaskCopyTrans16_C3
%define _SetCurBMFont                _SetCurBMFont_C3
%define _OutTextBM16                 _OutTextBM16_C3

; GLOBAL vars
%define _CurSurf                     _CurSurf_C3
%define _SrcSurf                     _SrcSurf_C3
%define _TPolyAdDeb                  _TPolyAdDeb_C3
%define _TPolyAdFin                  _TPolyAdFin_C3
%define _TexXDeb                     _TexXDeb_C3
%define _TexXFin                     _TexXFin_C3
%define _TexYDeb                     _TexYDeb_C3
%define _TexYFin                     _TexYFin_C3
%define _PColDeb                     _PColDeb_C3
%define _PColFin                     _PColFin_C3
%define _DebYPoly                    _DebYPoly_C3
%define _FinYPoly                    _FinYPoly_C3
%define _PolyMaxY                    _PolyMaxY_C3
%define _PolyMinY                    _PolyMinY_C3
%define _LastPolyStatus              _LastPolyStatus_C3
%define _PolyCheckCorners            _PolyCheckCorners_C3

%define _vlfb                        _vlfb_C3
%define _rlfb                        _rlfb_C3
%define _ResH                        _ResH_C3
%define _ResV                        _ResV_C3
%define _MaxX                        _MaxX_C3
%define _MaxY                        _MaxY_C3
%define _MinX                        _MinX_C3
%define _MinY                        _MinY_C3
%define _OrgY                        _OrgY_C3
%define _OrgX                        _OrgX_C3
%define _SizeSurf                    _SizeSurf_C3
%define _OffVMem                     _OffVMem_C3
%define _BitsPixel                   _BitsPixel_C3
%define _ScanLine                    _ScanLine_C3
%define _Mask                        _Mask_C3
%define _NegScanLine                 _NegScanLine_C3

%define Svlfb                       Svlfb_C3
%define Srlfb                       Srlfb_C3
%define SResH                       SResH_C3
%define SResV                       SResV_C3
%define SMaxX                       SMaxX_C3
%define SMaxY                       SMaxY_C3
%define SMinX                       SMinX_C3
%define SMinY                       SMinY_C3
%define SOrgY                       SOrgY_C3
%define SOrgX                       SOrgX_C3
%define SSizeSurf                   SSizeSurf_C3
%define SOffVMem                    SOffVMem_C3
%define SBitsPixel                  SBitsPixel_C3
%define SScanLine                   SScanLine_C3
%define SMask                       SMask_C3
%define SNegScanLine                SNegScanLine_C3

%define _CurDBMFONT                  _CurDBMFONT_C3
%define _SetCurBMFont                _SetCurBMFont_C3

; redefine FILLRET and some jumps as renaming fail to update them
%macro  FILLRET16_C3    0
    JMP _Poly16_C3.PasDrawPoly
%endmacro


%define FILLRET16                   FILLRET16_C3
%define _Line16.DoLine16             _Line16_C3.DoLine16
%define _LineMap16.DoLine16          _LineMap16_C3.DoLine16
%define _LineBlnd16.DoLine16         _LineBlnd16_C3.DoLine16
%define _LineMapBlnd16.DoLine16      _LineMapBlnd16_C3.DoLine16
%define _InBar16.CommonInBar16       _InBar16_C3.CommonInBar16
%define _InBar16.EndInBar            _InBar16_C3.EndInBar
%define _InBarBlnd16.EndInBlndBar    _InBarBlnd16_C3.EndInBlndBar
%define _InBarBlnd16.CommonInBar16   _InBarBlnd16_C3.CommonInBar16
%define _Poly16.PasDrawPoly          _Poly16_C3.PasDrawPoly

%include "graph.asm"
