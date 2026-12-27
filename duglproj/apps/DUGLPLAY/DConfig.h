#ifndef DCONFIG_H_INCLUDED
#define DCONFIG_H_INCLUDED

typedef struct {
  int   w;
  int   h;
  char *Name;
} ARatio;

void LoadConfig();
void ShowConfigDialog(WinHandler *WH);

#endif // DCONFIG_H_INCLUDED
