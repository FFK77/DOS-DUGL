#include <stdio.h>
#include <stdbool.h>
#include <conio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
// ffmpeg
#ifdef __cplusplus
extern "C" {
#endif

// FFMPEG
#include <libavcodec/avcodec.h>
#include <libswscale/swscale.h>
#include <libavformat/avformat.h>
#include <libavutil/pixfmt.h>
#include <libavutil/frame.h>
#include <libavutil/imgutils.h>
#include <libavutil/cpu.h>
#include <libswresample/swresample.h>
#include <zlib.h>

#include <libavcodec/avcodec.h>
#include <libswscale/swscale.h>
#include <libavformat/avformat.h>
#include <libavutil/pixfmt.h>
#include <libavutil/frame.h>
#include <libavutil/imgutils.h>
#include <libavutil/cpu.h>
#include <libswresample/swresample.h>
#include <zlib.h>

#ifdef __cplusplus
        }
#endif

#include "AboutDlg.h"
// extern vars
extern bool BlurDisplay,
            SynchScreen,
            DropFrames,
            FitVideo,
            FullScrShowTime,
            FullScrShowFps,
            InterpolateUV,
            AboutDebugInfo,
            AudioEnabled,
            Audio16Bits,
            AudioStereo;
extern unsigned int screenX, screenY;
extern SoundDRV *SndDrv;
// FFMPEG Audio ######
extern AVFormatContext* pAudioFormatCtx;
extern int audioStreamIndex;
extern const AVCodec* pAudioCodec;
extern AVCodecContext* pAudioCodecCtx;
extern AVCodecParameters *pCodecAudioParam;
extern AVCodecParserContext *pAudioCodecParser;
extern AVStream *audio_stream;
extern DVoice **audioRing;
extern int  audioRingStart,
            audioRingCount,
            audioFrameSamples,
            audioLastAddIdx,
            audioLastQueueIdx,
            audioLastCurveIdx,
            countRingQueued,
            countRingAdd,
            countRingOverWritten,
            curVoicePos,
            AudioSamplingSpeed;
extern bool VidAudioEnded,
            VidVideoEnded;

// About DLG
bool bInitAboutDlg = true;
// dialog events
void BtOkAboutClick(),GphBDrawAbout(GraphBox *Me),OnGphBScanAbout(GraphBox *Me);

// dialog window / widgets
typedef struct {
    MainWin *MWAbout;
    GraphBox *GphBAbout;
    Button *BtOkAbout;
    NodeWin *LastCurWinNode;
} AboutDlg;

AboutDlg myAboutDlg;

// events
void BtOkAboutClick(),GphBDrawAbout(GraphBox *Me),OnGphBScanAbout(GraphBox *Me);
// internal
void InitAboutDlg(WinHandler *WH) {
    bool bRes = true;
    bzero(&myAboutDlg, sizeof(AboutDlg));
    myAboutDlg.MWAbout= new MainWin(screenX/2-200,screenY/2-130,400,290,"About",WH);
    if (myAboutDlg.MWAbout != NULL) {
        myAboutDlg.GphBAbout= new GraphBox(5,30,390,260,myAboutDlg.MWAbout,WH->m_GraphCtxt->WinGris);
        myAboutDlg.BtOkAbout=new Button(115,3,275,25,myAboutDlg.MWAbout,"Ok",1,0);
        if (myAboutDlg.GphBAbout == NULL || myAboutDlg.BtOkAbout == NULL) {
            bRes = false;
        }
    } else {
        bRes = false;
    }
    if (bRes) {
        myAboutDlg.GphBAbout->GraphBoxDraw=GphBDrawAbout;
        myAboutDlg.GphBAbout->Redraw();
        myAboutDlg.GphBAbout->ScanGraphBox=OnGphBScanAbout;
        myAboutDlg.BtOkAbout->Click=BtOkAboutClick;
    } else {
        bInitAboutDlg = true;
        if (myAboutDlg.MWAbout != NULL)
            delete myAboutDlg.MWAbout;
        if (myAboutDlg.GphBAbout != NULL)
            delete myAboutDlg.GphBAbout;
        if (myAboutDlg.BtOkAbout != NULL)
            delete myAboutDlg.BtOkAbout;
        bzero(&myAboutDlg, sizeof(AboutDlg));
        MessageBox(WH,"Warning", "Failure to create About Dialog!","Ok",NULL,NULL,NULL,NULL,NULL);
    }
}

void ShowAboutDialog(WinHandler *WH) {
    if (bInitAboutDlg) {
        bInitAboutDlg = false;
        InitAboutDlg(WH);
    }
    // init dialog successfull
    if (!bInitAboutDlg) {
        myAboutDlg.LastCurWinNode=WH->CurWinNode;
        myAboutDlg.MWAbout->Enable();
    }
}

// Dialog Events implementation
void BtOkAboutClick() {
  myAboutDlg.MWAbout->Hide();
  myAboutDlg.LastCurWinNode->Item->Enable();
}

void OnGphBScanAbout(GraphBox *Me) {
  // synchronise
  Me->Redraw();
  myAboutDlg.LastCurWinNode->Item->Redraw();
}

void GphBDrawAbout(GraphBox *Me) {
    char midText[256] = "";

    ClearSurf16(RGB16(0,0,0));
    ClearText();
    SetTextCol(myAboutDlg.MWAbout->MWWinHand->m_GraphCtxt->WinBlanc);
    if (!AboutDebugInfo) OutText16Mode("\n", AJ_MID);
    FntCol=RGB16(0,255,0); // green
    OutText16Mode("DUGL Player 1.0 Alpha7 - DOS Audio/Video Player\n", AJ_MID);
    FntCol=RGB16(255,255,255); // white
    OutText16Mode("(C) By FFK 29 November 2026\n\n", AJ_MID);
    OutText16Mode("Developped using :\n", AJ_MID);
    FntCol=RGB16(255,255,0); // yellow
    OutText16ModeFormat(AJ_MID, midText, 255,"DUGL %s\n",DUGL_VERSION);
    FntCol=RGB16(0,255,255); // white
    OutText16Mode("https://github.com/FFK77/DOS-DUGL\n", AJ_MID);
    FntCol=RGB16(255,255,0); // yellow
    OutText16ModeFormat(AJ_MID, midText, 255, "FFMPEG %s\n", av_version_info());
    FntCol=RGB16(255,255,255); // white
    OutText16Mode("https://ffmpeg.org/\n", AJ_MID);

    FntCol=0xFFFF; // white
    sprintf(midText,"VSynch(%s) Smoothing(%s) Interpolate UV(%s)\n",
        SynchScreen?"ON":"OFF",BlurDisplay?"ON":"OFF",
        InterpolateUV?"ON":"OFF" );
   //OutText16Mode("\n", AJ_MID);
    OutText16Mode(midText, AJ_MID);
    sprintf(midText,"Frame dropping(%s) Fit Screen(%s)\n",
        DropFrames?"ON":"OFF", FitVideo?"ON":"OFF" );
    OutText16Mode(midText, AJ_MID);
    OutText16ModeFormat(AJ_MID, midText, 255, "Audio %s%s%s\n",
        (AudioEnabled)?"ON":"OFF",
        (AudioEnabled)?": ":"",
        (AudioEnabled)?SndDrv->CardName:"");
    if (AudioEnabled) {
        OutText16ModeFormat(AJ_MID, midText, 255, "%sbits | %s | %iHz\n",
            (Audio16Bits) ? "16":"8",
            (AudioStereo) ? "STEREO":"MONO",
            AudioSamplingSpeed);
        if (AboutDebugInfo) {
            //OutText16ModeFormat(AJ_MID, midText, 255, "video %i audio %i/ret %i\n", VidOpenHasVideo, VidOpenHasAudio,retOpenAudio);
            //char errV[256] = "";
            //av_strerror(audioFrameSamples, errV, 255);
            if (pAudioCodecCtx != NULL) {
                OutText16ModeFormat(AJ_MID, midText, 255, "pos %i fs %i af %i,chnls %i,rate %i,f \n cnt %i strt %i qued %i add %i C %i %i/%i END %i/%i", curVoicePos, audioFrameSamples,
                                    pAudioCodecCtx->frame_size, pAudioCodecCtx->ch_layout.nb_channels, pAudioCodecCtx->sample_rate, audioRingCount, audioRingStart, countRingQueued, countRingAdd, SndDrv->GetCountVoices(), audioLastAddIdx, audioLastQueueIdx, VidVideoEnded, VidAudioEnded);
                if (audioLastAddIdx != -1 && SndDrv->IsPlayingVoice(audioRing[audioLastAddIdx]))
                    OutText16("P-|>");

            } else {
                OutText16ModeFormat(AJ_MID, midText, 255, "NO AUDIO STREAM\n");
            }
        }
    }
    // Display Graphic/display info
    OutText16ModeFormat(AJ_MID, midText, 255, "Graphic VESA %i.%i %iMb VRAM, PMI %s\n", VesaHiVers, VesaLoVers, SizeVMem >> 20, (VesaPMIOk)?"Yes":"No");
    OutText16ModeFormat(AJ_MID, midText, 255, "Display %ix%i %ibpp %s\n",
                         CurDgfxMode->ResHz, CurDgfxMode->ResVt, CurDgfxMode->BitsPixel, (curVideoBanked) ? "BANKED":"LFB");

}
