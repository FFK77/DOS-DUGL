/*  DUGL Dos Ultimate Game Library - lights Sample */
/*  demonstrate how to draw lightned polygones on 8bpp video mode */
/*  History : */
/*  6 september 2006 : first release */
/*  nov 2006 : corrected a bug computing light matrice */
/*  mar 2007 : better fps computing */
/*  12 December 2026: Updates according to last DOS-DUGL changes
    Disable VRAM rendering as not anymore possible
    Add capability to Toggle VSync with keyboard F8  */

#include <dos.h>
#include <stdio.h>
#include <stdlib.h>
#include <conio.h>
#include <unistd.h>
#include <bios.h>
#include <math.h>
#include <string.h>
#include <sys/movedata.h>
#include <sys/segments.h>
#include <dugl.h>

typedef struct {
  int x,  // pos x
      y,  // pos y
      z;  // pos z
  int xt, // x inside the texture
      yt; // y inside the texture
  int light; // 0 to 63 light value : 0 black .. 63 white
} PolyPt;

typedef struct {
  int NbPt;
  PolyPt *P1,*P2,*P3,*P4;
} QuadPoly;

#define MAX_POINTS 2500
#define MAX_POLYS  2000
int NbPolys = 0, NbPts = 0;
int ShowGrid = 1;
int GridNbCols=10,GridNbRows=10;
PolyPt ListPts[MAX_POINTS*2];
QuadPoly ListPolys[MAX_POLYS*2];

FILE *Pal;
DFONT F1;
unsigned char Pal3d[1024], // used palette
              palette[1024]; // where to store sprites loaded palette
unsigned char rouge,bleu,jaune,noir,blanc; // index of needed colors

int ScrResH = 640, ScrResV = 480;
//int ScrResH = 1280, ScrResV = 1024;
int i,j; // counters
bool VSync = true;

// used view *******
DgView GridView = { 0,0,ScrResH-40,ScrResV-30,40,50 },
       TextView = { 0,0,ScrResH-1,39,0,0 },
       AllView = { 0,0,ScrResH-1,ScrResV-1,0,0 };

// *** memory suface of the Sprites ****************************
DgSurf *MsPtr,  // mouse pointer
       *LightImg; // image to apply lights over

// *** memory surf rendering
DgSurf *rendSurf;

// synch buffer
char SynchBuff[SIZE_SYNCH_BUFF];

// proc and function
void BuildPtsPolys(); // fill table of points and and polys
void DrawGrid(); // draw the poly grid

int main(int argc,char *argv[])
{   // init the lib
    if (!DgInit()) {
        printf("DUGL Init error %i\n", DgGetLastErr());
        exit(-1);
    }
    // load the sound driver
    // load the BGRA 256 color palette
	if ((Pal=fopen("3dpal.pal","rb"))==NULL) {
        printf("3dpal.pal error\n");
        DgQuit();
        exit(-1);
    }
	fread(&Pal3d,1024,1,Pal);
	fclose(Pal);
        // load GFX
	if (!LoadGIF(&MsPtr,"mouseimg.gif",&palette)) {
        printf("msptr.gif error\n");
        DgQuit();
        exit(-1);
    }
	if (!LoadGIF(&LightImg,"jeux1.gif",&palette)) {
        printf("jeux1.gif error\n");
        DgQuit();
        exit(-1);
    }

	rouge=PrFindCol(0,255,0,0,255,&palette,0.2); // red
	jaune=PrFindCol(0,255,0,255,0,&palette,0.2); // yellow
	bleu=PrFindCol(0,255,255,0,0,&palette,0.2); // blue
	noir=PrFindCol(0,255,0,0,0,&palette,0.2); // black
	blanc=PrFindCol(0,255,255,255,255,&palette,0.2);  // white
        // load the font
	if (!LoadDFONT(&F1,"hello.chr")) {
	  printf("hello.chr not found\n");
	  DgQuit();
	  exit(-1);
    }

        // Inits
	if (!InstallMouse()) {
        DgQuit();
        printf("Mouse error\n");
        exit(-1);
    }
	if (!DgInstallTimer(500)) {
        UninstallMouse();
        DgQuit();
        printf("Timer error\n");
        exit(-1);
    }
	if (!InstallKeyboard()) {
        DgQuit();
        DgUninstallTimer();
        UninstallMouse();
	    printf("Keyboard error\n");
	    exit(-1);
    }

    // create mem Surf
    if (!CreateSurf(&rendSurf, ScrResH,ScrResV,8)) {
       DgQuit(); DgUninstallTimer(); UninstallKeyboard();
       printf("no mem\n"); exit(-1);
    }
    DgSetCurSurf(rendSurf);
    Clear(0);

    // build the light table of each color
    PrBuildTbDegCol(&palette,0.6);

    // init the video mode with 3 video pages
    if (!InitVesaMode(ScrResH,ScrResV,8,3)) {
        printf("Init VESA mode error\n");
        DgQuit(); DgUninstallTimer(); UninstallKeyboard();
        exit(-1);
    }

    // set the used FONT
    SetDFONT(&F1);

    // set the used palette
    SetPalette(0,256,&palette);
    // mouse init
    // change the origin of the surf of the mouse pointer
    DgView MsView;
    SetOrgSurf(MsPtr,0,MsPtr->ResV-1);
    GetSurfView(rendSurf,&MsView);
    SetMouseView(&MsView);
    // set Ms pointer on the middle
    SetMousePos((MsView.MaxX+MsView.MinX)/2, (MsView.MaxY+MsView.MinY)/2);

    int PosSynch;
    InitSynch(SynchBuff,&PosSynch,CurModeVtFreq);
    // start the main loop
    for (j=0;;j++) {
       // synchronise
       Synch(SynchBuff,NULL);
       // average time
       float avgFps=SynchAverageTime(SynchBuff),
             lastFps=SynchLastTime(SynchBuff);
       // set the index of the visible video surf
       // wait retrace if fps is greater than the screen refresh /*(1.0/avgFps)>=CurModeVtFreq*/
       if (VSync && (lastFps==0.0 || (1.0/lastFps)>=CurModeVtFreq)) {
            // use VGA registers if available (better compatiblity)
            if (CurDgfxMode->VModeFlag|VMODE_VGA) {
                ViewSurf(j%3);
                DgWaitVSync(); // VGA wait retrace
            }
            else
                ViewSurfWaitVR(j%3);
        }
        else
            ViewSurf(j%3);


       // set the current active surface for drawing
       DgSetCurSurf(rendSurf);

       // clear all the current Surf, does not care of any view
       Clear(noir); // clear with black
       // create a screenshot
       // tab + ctrl + shift
       if (IsKeyDown(KB_KEY_TAB) && (KbFLAG&KB_SHIFT_PR) && (KbFLAG&KB_CTRL_PR))
//              SavePCX(&VSurf[j%3],"lights.pcx",&Pal3d);
          SaveBMP(rendSurf,"lights.bmp",&palette);

       // set the view of the sprites for the current drawing surf
       SetSurfView(&CurSurf, &GridView);

       // build points, polygones and compute lightening of each point
       BuildPtsPolys();

       // draw lighted polygones
       for (i=0;i<NbPolys;i++)
          Poly(&ListPolys[i], LightImg, POLY_DEG_TEXT, rouge);
       // draw the grid
       if (ShowGrid) DrawGrid();
       // display text
       SetSurfView(&CurSurf, &TextView);
       ClearText(); // clear test position to upper left
       SetTextCol(blanc);
       char text[100];

       OutTextModeFormat(AJ_MID, text, 100, "igrid size %02ix%02i, fps %03i, screen refresh %03i",GridNbCols,
         GridNbRows,(int)((avgFps>0.0)?(1.0/(avgFps)):-1),CurModeVtFreq);
       OutTextMode("RAM rendering\n",AJ_RIGHT);
       OutTextModeFormat(AJ_RIGHT,text, 100,"F8 Toggle VSync('%s')|space show/hide grid|NumPad +/- grid size|Esc exit", (VSync)?"ON":"OFF");
       // set a full view to draw the mouse pointer
       SetSurfView(&CurSurf, &AllView);
       PutMaskSurf(MsPtr,MsX,MsY,0);

       // copy mem Surf surf to vmem Surf
       SurfCopy(&VSurf[(j+1)%3], rendSurf);
       // check keyboard keys
       unsigned char keyCode;
       unsigned int keyFLAG;
       GetKey(&keyCode,&keyFLAG);
       switch (keyCode) {
          case KB_KEY_SPACE : // space pressed (hide or show) grid
            ShowGrid = (ShowGrid)?0:1;
            break;
          case KB_KEY_F8 : // F8 toggle VSync
            VSync = !VSync;
            break;
          case KB_KEY_NUMPAD_MINUS : // 0x4a "NumPad -" grid size -
            if (GridNbCols>5) {
               GridNbCols=GridNbCols/2;
               GridNbRows=GridNbRows/2;
            }
            break;
          case KB_KEY_NUMPAD_PLUS : // 0x4e "NumPad +" grid size +
            if (GridNbCols<40) {
               GridNbCols=GridNbCols*2;
               GridNbRows=GridNbRows*2;
            }
            break;
       }
       // exit if esc pressed
       if (IsKeyDown(KB_KEY_ESC)) break;
    }
    DestroySurf(rendSurf);
    DgQuit();

    UninstallKeyboard();
    UninstallMouse();
    DgUninstallTimer();
    TextMode();
    return 0;
}

// fill table of points and and polys
void BuildPtsPolys() {
     int countcol, xstep, xtstep;
     int countrow, ystep, ytstep;
     int idx;

     FREE_MMX();
     if (GridNbCols>1 && GridNbRows>1) {
        xstep = (CurSurf.MaxX - CurSurf.MinX)/GridNbCols;
        ystep = (CurSurf.MaxY - CurSurf.MinY)/GridNbRows;
        xtstep = (LightImg->MaxX - LightImg->MinX)/GridNbCols;
        ytstep = (LightImg->MaxY - LightImg->MinY)/GridNbRows;

        // build points
        //NbPts = 0;
        for (countrow=0;countrow<GridNbRows+1;countrow++) {
           for (countcol=0;countcol<GridNbCols+1;countcol++) {
              idx=countrow*(GridNbCols+1)+countcol;
              //idx=NbPts;
              ListPts[idx].x = CurSurf.MinX+countcol*xstep;
              ListPts[idx].y = CurSurf.MinY+countrow*ystep;
              ListPts[idx].xt = LightImg->MinX+countcol*xtstep;
              ListPts[idx].yt = LightImg->MinY+countrow*ytstep;
              ListPts[idx].light = 0;
              //NbPts++;
           }
        }
        // build polygones
        NbPolys = 0;
        for (countrow=0;countrow<GridNbRows;countrow++) {
           for (countcol=0;countcol<GridNbCols;countcol++) {
              idx=countrow*(GridNbCols+1)+countcol;
              ListPolys[NbPolys].NbPt = 4;
              ListPolys[NbPolys].P1 = &ListPts[idx];
              ListPolys[NbPolys].P2 = &ListPts[idx+1];
              ListPolys[NbPolys].P3 = &ListPts[idx+GridNbCols+1+1];
              ListPolys[NbPolys].P4 = &ListPts[idx+GridNbCols+1];
              NbPolys++;
           }
        }
        int lightDist=100*100;
        // calc lights
        int dist;
        for (countrow=0;countrow<GridNbRows+1;countrow++) {
           for (countcol=0;countcol<GridNbCols+1;countcol++) {
              idx=countrow*(GridNbCols+1)+countcol;
              dist = (MsX-ListPts[idx].x)*(MsX-ListPts[idx].x)+
                abs(MsY-ListPts[idx].y)*abs(MsY-ListPts[idx].y);
              if (dist>=lightDist)
                //ListPts[idx].light= 3;
                ListPts[idx].light= 1;
              else
                ListPts[idx].light=(int)(30.0-((float)(dist)/(float)(lightDist))*30.0)+1;
           }
        }
     }
}

void DrawGrid() {
     // draw the grid
     linemap(CurSurf.MinX,CurSurf.MinY,CurSurf.MinX,CurSurf.MaxY,blanc,0xf0f0f0f0);
     linemap(CurSurf.MinX,CurSurf.MaxY,CurSurf.MaxX,CurSurf.MaxY,blanc,0xf0f0f0f0);
     linemap(CurSurf.MaxX,CurSurf.MaxY,CurSurf.MaxX,CurSurf.MinY,blanc,0xf0f0f0f0);
     linemap(CurSurf.MaxX,CurSurf.MinY,CurSurf.MinX,CurSurf.MinY,blanc,0xf0f0f0f0);
     // cut the rect into columns
     int countcol, xstep;
     if (GridNbCols>1) {
        xstep = (CurSurf.MaxX - CurSurf.MinX)/GridNbCols;
        for (countcol=1;countcol<GridNbCols;countcol++)
           linemap(CurSurf.MinX+countcol*xstep,CurSurf.MinY,
              CurSurf.MinX+countcol*xstep,CurSurf.MaxY,blanc,0xf0f0f0f0);
     }
     // cut the rect into rows
     int countrow, ystep;
     if (GridNbRows>1) {
        ystep = (CurSurf.MaxY - CurSurf.MinY)/GridNbRows;
        for (countrow=1;countrow<GridNbRows;countrow++)
           linemap(CurSurf.MinX,CurSurf.MinY+countrow*ystep,
              CurSurf.MaxX,CurSurf.MinY+countrow*ystep,blanc,0xf0f0f0f0);
     }
}


