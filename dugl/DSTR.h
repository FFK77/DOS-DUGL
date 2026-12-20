#ifndef DSTR_H_INCLUDED
#define DSTR_H_INCLUDED

#ifdef __cplusplus
extern "C" {
#endif

char *DgStrCpy(char *dst, const char *src);
int  DgStrCmp(const char *s1, const char *s2);
int  DgStrLen(const char *s);
// those variants do not use asm EMMS instruction at the end of function!
// user need to use FREE_MMX() macro before using any floating point operation
char *DgStrCpyNOEMMS(char *dst, const char *src);
int  DgStrCmpNOEMMS(const char *s1, const char *s2);
int  DgStrLenNOEMMS(const char *s);

#ifdef __cplusplus
        }
#endif

#endif // DSTR_H_INCLUDED
