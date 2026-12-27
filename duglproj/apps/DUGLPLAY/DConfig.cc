#include <stdio.h>
#include <conio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <dir.h>
#include <math.h>
#include <dpmi.h>

#include <DUGL.h>
#include <DUGLPLUS.H>

#include "DConfig.h"

// extern vars
extern bool BlurDisplay,
            SynchScreen,
            DropFrames,
            FitVideo,
            FullScrShowTime,
            FullScrShowFps,
            InterpolateUV,
            AboutDebugInfo,
            SoundEnabled,
            Audio16Bits,
            AudioStereo,
            WarnIfNoSoundDevice;

extern bool closeOnVidEnded,
            videoRotate180,
            videoFlipHorizontally,
            videoTransluent,
            WarnIfNoSoundDevice,
            PlayLooping,
            UseOldFFMPEGResampler,
            DisplaySoundCurve,
            HighQVideoDecoder,
            VideoForceBanked;
extern int  ProgressTimeMode;
extern int  DisplaySoundBackCol,
            DisplaySoundCurveCol,
            DisplaySoundMode,
            DisplaySoundModeTransLevel;

extern bool DisplaySoundCurve,
            HighQVideoDecoder,
            VideoForceBanked;

extern int  AudioSamplingSpeed,
            VoiceSampleSize,
            MasterAudioVolume,
            VoiceAudioVolume,
            OutGainAudioVolume;

#define DEFAULT_COUNT_ARATIO_LIST 6
extern ARatio TDefaultARatios[DEFAULT_COUNT_ARATIO_LIST];
extern ARatio *CurrentARatiosList; // could be overwritten by config file
extern int countARatioList;
extern int CurrentAspectRatioIdx;


extern unsigned int screenX, screenY;
extern float DefMsPosX, DefMsPosY;
extern int AUDIO_RING_SIZE;
extern int MaxVoicesRingCount;
extern char keybMapFileName[256];
extern char soundDriverFileName[256];

// utils funcs
bool StringToBool(char *str);
bool IsFileExist(const char *fname);

void LoadConfig()
{
    char infoName[256]="";
    DFileBuffer *fileBuffer = CreateDFileBuffer(0);
    float tempFloat = 0.0f;
    int tempInt = 0;
    int vwidth = 0, vheight = 0, vbpp = 0, vrefreshRate = 0;
    DSplitString *ListInfoLine = CreateDSplitString(0, 0);
    DSplitString *ListInfoIndexCmnt = CreateDSplitString(0, 0);
    DSplitString *ListInfoIndex = CreateDSplitString(0, 0);
    DSplitString *ListInfoAspect = CreateDSplitString(0, 0);
    bool videoModeFound = false;
    if (fileBuffer == NULL || ListInfoLine == NULL || ListInfoIndexCmnt == NULL || ListInfoIndex == NULL) {
        return;
    }
    if (!OpenFileDFileBuffer(fileBuffer, "DUGLPLAY.CFG", "rt"))
    {
        if (fileBuffer != NULL)
            DestroyDFileBuffer(fileBuffer);
        if (ListInfoLine != NULL)
            DestroyDSplitString(ListInfoLine);
        if (ListInfoIndex != NULL)
            DestroyDSplitString(ListInfoIndex);
        if (ListInfoAspect != NULL)
            DestroyDSplitString(ListInfoAspect);
        return;
    }
	for(;!IsEndOfFileDFileBuffer(fileBuffer);) {
		if ((ListInfoLine->globLen = GetLineDFileBuffer(fileBuffer, ListInfoLine->globStr, ListInfoLine->maxGlobLength)) == 0 &&
            IsEndOfFileDFileBuffer(fileBuffer)) {
                break;
		}
		TrimGlobStringDSplitString(ListInfoLine);
		// ignore if empty or contain comments only
		if (ListInfoLine->globStr[0] == '\0' || ListInfoLine->globStr[0] == ';')
			continue;
        // remove any middle comment
		if (splitDSplitString(ListInfoLine, NULL, ';', false) > 0) {
		    TrimStringsDSplitString(ListInfoLine);
		    unsigned int lenInfo = DgStrLen(ListInfoLine->ListStrings[0]);
		    // check if it start with '[' and end with ']'
		    if (lenInfo <=2 || ListInfoLine->ListStrings[0][0]!='[' || ListInfoLine->ListStrings[0][lenInfo-1]!=']') {
                break; // failure
		    }
		    strncpy(infoName, &ListInfoLine->ListStrings[0][1], lenInfo-2);
		    infoName[lenInfo-2] = '\0';
		    // search for informations
            if ((ListInfoIndexCmnt->globLen = GetLineDFileBuffer(fileBuffer, ListInfoIndexCmnt->globStr, ListInfoIndexCmnt->maxGlobLength)) == 0 && IsEndOfFileDFileBuffer(fileBuffer)) break;
            TrimGlobStringDSplitString(ListInfoIndexCmnt);
            // remove any middle comment
            if (splitDSplitString(ListInfoIndexCmnt, NULL, ';', true) > 0) {
                TrimStringsDSplitString(ListInfoIndexCmnt);
                // empty ? ignore
                if (ListInfoIndexCmnt->ListStrings[0][0] == '\0')
                    break;
                if (splitDSplitString(ListInfoIndex, ListInfoIndexCmnt->ListStrings[0], ',', true) > 0) {
                    TrimStringsDSplitString(ListInfoIndex);

                    if(DgStrCmp(infoName,"VideoMode") == 0 && ListInfoIndex->countStrings >= 2) {
                      screenX = atoi(ListInfoIndex->ListStrings[0]);
                      screenY = atoi(ListInfoIndex->ListStrings[1]);

                      DgGetFirstDisplayMode(&vwidth, &vheight, &vbpp, &vrefreshRate);
                      videoModeFound = (vwidth == screenX && vheight == screenY && vbpp == 16);
                      while (!videoModeFound && DgGetNextDisplayMode(&vwidth, &vheight, &vbpp, &vrefreshRate)) {
                        videoModeFound = (vwidth == screenX && vheight == screenY && vbpp == 16);
                      }
                      // video mode not found, switch to default 640x480
                      if (!videoModeFound) {
                        screenX = 640;
                        screenY = 480;
                      }
                    }
                    else if(DgStrCmp(infoName,"VideoForceBanked") == 0  && ListInfoIndex->countStrings >= 1) {
                      VideoForceBanked = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"WarnIfNoSoundDevice") == 0  && ListInfoIndex->countStrings >= 1) {
                      WarnIfNoSoundDevice = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"KeyboardMap") == 0  && ListInfoIndex->countStrings >= 1) {
                      if (IsFileExist(ListInfoIndex->ListStrings[0])) {
                        DgStrCpy(keybMapFileName, ListInfoIndex->ListStrings[0]);
                      }
                    }
                    else if(DgStrCmp(infoName,"MousePosition") == 0  && ListInfoIndex->countStrings >= 2) {
                      DefMsPosX = atof(ListInfoIndex->ListStrings[0]);
                      if(DefMsPosX<0.0 || DefMsPosX>1.0) DefMsPosX = 0.5;
                      DefMsPosY = atof(ListInfoIndex->ListStrings[1]);
                      if(DefMsPosY<0.0 || DefMsPosY>1.0) DefMsPosY = 0.5;
                    }
                    else if(DgStrCmp(infoName,"VerticalSynch") == 0  && ListInfoIndex->countStrings >= 1) {
                      SynchScreen = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"DropFrames") == 0  && ListInfoIndex->countStrings >= 1) {
                      DropFrames = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"InterpolateUV") == 0  && ListInfoIndex->countStrings >= 1) {
                      InterpolateUV = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"HighQVideoDecoder") == 0  && ListInfoIndex->countStrings >= 1) {
                      HighQVideoDecoder = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"FitScreen") == 0  && ListInfoIndex->countStrings >= 1) {
                      FitVideo = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"FullScrSmooth") == 0  && ListInfoIndex->countStrings >= 1) {
                      BlurDisplay = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"FullScrShowTime") == 0  && ListInfoIndex->countStrings >= 1) {
                      FullScrShowTime = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"FullScrShowFps") == 0  && ListInfoIndex->countStrings >= 1) {
                      FullScrShowFps = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"ProgressTimeMode") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempInt = atoi(ListInfoIndex->ListStrings[0]);
                      if (tempInt >= 0 && tempInt <= 2)
                        ProgressTimeMode = tempInt;
                      else
                        ProgressTimeMode = 0;
                    }
                    else if(DgStrCmp(infoName,"EnableSound") == 0  && ListInfoIndex->countStrings >= 1) {
                      SoundEnabled = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"UseOldFFMPEGResampler") == 0  && ListInfoIndex->countStrings >= 1) {
                      UseOldFFMPEGResampler = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"SoundDriver") == 0  && ListInfoIndex->countStrings >= 1) {
                      if (IsFileExist(ListInfoIndex->ListStrings[0])) {
                        DgStrCpy(soundDriverFileName, ListInfoIndex->ListStrings[0]);
                      }
                    }
                    else if(DgStrCmp(infoName,"SoundSampling") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempInt = atoi(ListInfoIndex->ListStrings[0]);
                      if (tempInt >= 8000 && tempInt <= 44100)
                        AudioSamplingSpeed = tempInt;
                    }
                    else if(DgStrCmp(infoName,"VoicesRingSize") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempInt = atoi(ListInfoIndex->ListStrings[0]);
                      if (tempInt >= 3)
                        AUDIO_RING_SIZE = tempInt;
                    }
                    else if(DgStrCmp(infoName,"MaxVoicesRingCount") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempInt = atoi(ListInfoIndex->ListStrings[0]);
                      if (tempInt >= 1 && tempInt < AUDIO_RING_SIZE)
                        MaxVoicesRingCount = tempInt;
                    }
                    else if(DgStrCmp(infoName,"VoiceSampleSize") == 0  && ListInfoIndex->countStrings >= 1) {
                      VoiceSampleSize = atoi(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"SoundStereo") == 0  && ListInfoIndex->countStrings >= 1) {
                      AudioStereo = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"Sound16Bits") == 0  && ListInfoIndex->countStrings >= 1) {
                      Audio16Bits = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"MasterSoundVolume") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempFloat = atof(ListInfoIndex->ListStrings[0]);
                      if (tempFloat >= 0.0f && tempFloat <= 1.0f)
                        MasterAudioVolume = (int)(255.0f * tempFloat);
                    }
                    else if(DgStrCmp(infoName,"VoiceSoundVolume") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempFloat = atof(ListInfoIndex->ListStrings[0]);
                      if (tempFloat >= 0.0f && tempFloat <= 1.0f)
                        VoiceAudioVolume = (int)(255.0f * tempFloat);
                    }
                    else if(DgStrCmp(infoName,"OutputGain") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempFloat = atof(ListInfoIndex->ListStrings[0]);
                      if (tempFloat >= 0.0f && tempFloat <= 1.0f)
                        OutGainAudioVolume = (int)(255.0f * tempFloat);
                    }
                    else if(DgStrCmp(infoName,"DisplaySoundCurve") == 0  && ListInfoIndex->countStrings >= 1) {
                      DisplaySoundCurve = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"DisplaySoundBackCol") == 0  && ListInfoIndex->countStrings >= 3) {
                      DisplaySoundBackCol = RGB16(atoi(ListInfoIndex->ListStrings[0])&0xff,
                                      atoi(ListInfoIndex->ListStrings[1])&0xff,
                                      atoi(ListInfoIndex->ListStrings[2])&0xff);

                    }
                    else if(DgStrCmp(infoName,"DisplaySoundCurveCol") == 0  && ListInfoIndex->countStrings >= 3) {
                      DisplaySoundCurveCol = RGB16(atoi(ListInfoIndex->ListStrings[0])&0xff,
                                      atoi(ListInfoIndex->ListStrings[1])&0xff,
                                      atoi(ListInfoIndex->ListStrings[2])&0xff);
                    }
                    else if(DgStrCmp(infoName,"DisplaySoundMode") == 0  && ListInfoIndex->countStrings >= 2) {
                      tempInt = atoi(ListInfoIndex->ListStrings[0]);
                      if (tempInt >= 0 && tempInt <= 1) // accept only 0 or 1
                        DisplaySoundMode = tempInt;
                      tempInt = atoi(ListInfoIndex->ListStrings[1]);
                      if (tempInt >= 0 && tempInt <= 31) // [ 0, 31 ] transparency
                        DisplaySoundModeTransLevel = tempInt;
                    }
                    else if(DgStrCmp(infoName,"AboutDebugInfo") == 0  && ListInfoIndex->countStrings >= 1) {
                      AboutDebugInfo = StringToBool(ListInfoIndex->ListStrings[0]);
                    }
                    else if(DgStrCmp(infoName,"AspectRatioList") == 0  && ListInfoIndex->countStrings >= 1) {
                      int countValidRatio = 0;
                      int idxValid = 0;
                      int aw = 0, ah = 0;
                      bool validRatio[ListInfoIndex->countStrings];
                      // check for count of valid ratios
                      for (int i =0; i < ListInfoIndex->countStrings; i++) {
                        validRatio[i] = false;
                        if (splitDSplitString(ListInfoAspect, ListInfoIndex->ListStrings[i], ':', true) == 3) {
                            TrimStringsDSplitString(ListInfoAspect);
                            aw = atoi(ListInfoAspect->ListStrings[0]);
                            ah = atoi(ListInfoAspect->ListStrings[1]);
                            if (aw >=1 && aw <=99 && ah >=1 && ah <= 99) {
                                validRatio[i] = true;
                                countValidRatio++;
                            }
                        }
                      }
                      // allocate new ratio table if any valid and store valid ARatio
                      if (countValidRatio > 0 && (CurrentARatiosList = (ARatio*) malloc(sizeof(ARatio)*countValidRatio)) != NULL) {
                          for (int i =0, idxValid =0; i < ListInfoIndex->countStrings && idxValid < countValidRatio; i++) {
                            if (validRatio[i]) {
                                splitDSplitString(ListInfoAspect, ListInfoIndex->ListStrings[i], ':', true);
                                TrimStringsDSplitString(ListInfoAspect);
                                CurrentARatiosList[idxValid].w = atoi(ListInfoAspect->ListStrings[0]);
                                CurrentARatiosList[idxValid].h = atoi(ListInfoAspect->ListStrings[1]);
                                CurrentARatiosList[idxValid].Name = strdup(ListInfoAspect->ListStrings[2]);
                                idxValid++;
                            }
                          }
                          countARatioList = countValidRatio;
                      } else {
                          CurrentARatiosList = TDefaultARatios;
                          countARatioList = DEFAULT_COUNT_ARATIO_LIST;
                      }
                    }
                    else if(DgStrCmp(infoName,"DefaultAspectRatio") == 0  && ListInfoIndex->countStrings >= 1) {
                      tempInt = atoi(ListInfoIndex->ListStrings[0]);
                      if (tempInt >= 0 && tempInt < countARatioList)
                        CurrentAspectRatioIdx = tempInt;
                    }

                }
            }
		}
	}
	CloseFileDFileBuffer(fileBuffer);
	DestroyDFileBuffer(fileBuffer);
	DestroyDSplitString(ListInfoLine);
	DestroyDSplitString(ListInfoIndexCmnt);
	DestroyDSplitString(ListInfoIndex);
	DestroyDSplitString(ListInfoAspect);
}

bool StringToBool(char *str) {
    int lenStr = DgStrLen(str);
    if (lenStr == 1 && isdigit(str[0])) {
        return (bool)atoi(str);
    } else if (lenStr >=4) {
        // to lower
        for (int i =0;i<lenStr;i++)
            str[i] = tolower(str[i]);
        if (DgStrCmp(str, "true") == 0)
            return true;
    }
    return false;
}

bool IsFileExist(const char *fname) {
    struct ffblk f;
    if (findfirst(fname, &f, FA_HIDDEN | FA_SYSTEM)==0)
       return true;
    return false;
}

// Config Dialog
// dialog window / widgets
typedef struct {
    MainWin *MWConfig;
    ContBox *FrameConfig;
       Label *LabScreenRes;
       ComBox *CmBScreenRes;
    VtScrollBar *VtScrLScroll;
    CocheBox *CheckBxWaitSynch;
    CocheBox *CheckBxFullScrTime;
    CocheBox *CheckBxFullScrFPS;

    Button *BtOkAbout;
    NodeWin *LastCurWinNode;
} ConfigDlg;

ConfigDlg myConfigDlg;
bool bInitConfigDlg = true;
// Util functions
void ConfigDlgRefreshIn();
void ConfigDlgRefreshOut();

// events
void BtOkConfigClick(), VtScrollChanged(int);

// internal
void InitConfigDlg(WinHandler *WH) {
    bool bRes = true;
    bzero(&myConfigDlg, sizeof(ConfigDlg));
    myConfigDlg.MWConfig= new MainWin(screenX/2-280,screenY/2-190,560,400,"Settings",WH);
    if (myConfigDlg.MWConfig != NULL) {

        myConfigDlg.FrameConfig= new ContBox(5, 30, 530, 370, myConfigDlg.MWConfig, "");
        if (myConfigDlg.FrameConfig != NULL) {
            myConfigDlg.FrameConfig->SetShowContour(false);
            myConfigDlg.LabScreenRes= new Label(10, 300, 200, 320, myConfigDlg.MWConfig,"Screen Resolution",AJ_DST,myConfigDlg.FrameConfig);
            myConfigDlg.CmBScreenRes = new ComBox(210, 300, 200, 18, myConfigDlg.MWConfig, NULL, -1, myConfigDlg.FrameConfig);
            myConfigDlg.CheckBxWaitSynch = new CocheBox(190, 298-22*1, 390, 298-22*0, myConfigDlg.MWConfig, myConfigDlg.FrameConfig, "Wait Vertical Synch", (char)SynchScreen);
            myConfigDlg.CheckBxFullScrTime = new CocheBox(190, 298-22*2, 390, 298-22*1, myConfigDlg.MWConfig, myConfigDlg.FrameConfig, "Full Screen Time", (char)FullScrShowTime);
            myConfigDlg.CheckBxFullScrFPS = new CocheBox(190, 298-22*3, 390, 298-22*2, myConfigDlg.MWConfig, myConfigDlg.FrameConfig, "Full Screen FPS", (char)FullScrShowFps);

        }
        myConfigDlg.VtScrLScroll = new VtScrollBar(535, 30, 370, myConfigDlg.MWConfig, 0, 1000);


        myConfigDlg.BtOkAbout=new Button(115,3,275,25,myConfigDlg.MWConfig,"Ok",1,0);
        if (myConfigDlg.FrameConfig == NULL || myConfigDlg.BtOkAbout == NULL) {
            bRes = false;
        }
    } else {
        bRes = false;
    }
    if (bRes) {
        myConfigDlg.BtOkAbout->Click=BtOkConfigClick;
        myConfigDlg.VtScrLScroll->Changed=VtScrollChanged;
    } else {
        bInitConfigDlg = true;
        if (myConfigDlg.FrameConfig != NULL)
            delete myConfigDlg.FrameConfig;
        if (myConfigDlg.BtOkAbout != NULL)
            delete myConfigDlg.BtOkAbout;
        if (myConfigDlg.MWConfig != NULL)
            delete myConfigDlg.MWConfig;
        bzero(&myConfigDlg, sizeof(ConfigDlg));
        MessageBox(WH,"Warning", "Failure to create Config Dialog!","Ok",NULL,NULL,NULL,NULL,NULL);
    }
}

void ShowConfigDialog(WinHandler *WH) {
    if (bInitConfigDlg) {
        bInitConfigDlg = false;
        InitConfigDlg(WH);
    }
    // init dialog successfull
    if (!bInitConfigDlg) {
        ConfigDlgRefreshIn();
        myConfigDlg.LastCurWinNode=WH->CurWinNode;
        myConfigDlg.MWConfig->Enable();
    }
}

// Dialog Events implementation
void BtOkConfigClick() {
  ConfigDlgRefreshOut();
  myConfigDlg.MWConfig->Hide();
  myConfigDlg.LastCurWinNode->Item->Enable();
}

void VtScrollChanged(int newVal) {
    int orgx = 0, orgy = 0;
    myConfigDlg.FrameConfig->GetOrg(&orgx, &orgy);
    myConfigDlg.FrameConfig->ChgOrg(orgx, newVal);
    myConfigDlg.FrameConfig->Redraw();
}

// util functions

void ConfigDlgRefreshIn() {
    *myConfigDlg.CheckBxWaitSynch =  (char)SynchScreen;
    *myConfigDlg.CheckBxFullScrTime = (char)FullScrShowTime;
    *myConfigDlg.CheckBxFullScrFPS = (char)FullScrShowFps;
}

void ConfigDlgRefreshOut() {
    SynchScreen = (bool)myConfigDlg.CheckBxWaitSynch->True;
    FullScrShowTime = (bool)myConfigDlg.CheckBxFullScrTime->True;
    FullScrShowFps = (bool)myConfigDlg.CheckBxFullScrFPS->True;
}
