#ifndef DERRS_H_INCLUDED
#define DERRS_H_INCLUDED

#define DG_ERRS_OK                                  0
#define DG_ERRS_SYSTEM_INIT_FAIL                    1
#define DG_ERSS_DWORKERS_INIT_FAIL                  2
#define DG_ERSS_EVENT_MUTEX_INIT_FAIL               3
#define DG_ERSS_NO_MEM                              4
#define DG_ERSS_FAIL_CREATE_SYSTEM_RGB_SURF         5
#define DG_ERSS_FAIL_QUERY_DISPLAY_MODE             6
#define DG_ERSS_WINDOW_CREATION_FAIL                7
#define DG_ERSS_WINDOW_SURFACE_CREATION_FAIL        8
#define DG_ERSS_INVALID_DGSURF_FORMAT               9
#define DG_ERSS_FILE_NOT_FOUND                      10
#define DG_ERSS_INVALID_BMFONT_DESC_FORMAT          11

#define DG_ERSS_DOS_VESA_BIOS_NOT_DETECTED          10001
#define DG_ERSS_DOS_VESA_BIOS_LOW_VERSION           10002
#define DG_ERSS_DOS_VESA_BIOS_FAILED_GETTING_INF    10003
#define DG_ERSS_DOS_VESA_BIOS_FAILED_VRAM_DPMI_MAP  10004
#define DG_ERSS_DOS_NO_MMX_DETECTED                 10005
#define DG_ERSS_DOS_FAILED_DWORKER_INIT             10006
#define DG_ERSS_DOS_VESA_BIOS_CALL_FAILED           10007

#ifdef __cplusplus
extern "C" {
#endif

extern int              dgLastErrID;

// Get Last DUGL Errors ID, 0 if none
int DgGetLastErr();

#ifdef __cplusplus
}
#endif


#endif // DERRS_H_INCLUDED
