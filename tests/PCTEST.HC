#include "AP.HC"
#define AP_DESKTOP_LIB
#include "DESKTOP.HC"

U0 ApPcCheck()
{
  I64 left=Fs->win_left,right=Fs->win_right;
  I64 top=Fs->win_top,bottom=Fs->win_bottom,version;
  if (mp_cnt<4 || ApPairId(,,,&version)!=0x9BA5E0CB0028ADC6 || version!=1 ||
      ApWeightId("elijah_sft_2048.bin")!=0x9BA5E0CB0028ADC6 || !ApBpe("elijah_bpe.bin") ||
      !FileFind("ORDERCHK.HC") || !FileFind("GUIDETEST.HC") ||
      ApId("ORDERING.TSV",2871)!=0x40C0EEA05A15DB96 ||
      FileFind("GUIDES.DD") || FileFind("STALE.DD") || FileFind("ORDRAW.DD") ||
      FileFind("ORDCHAT.DD") || FileFind("ORDCTX.DD") ||
      FileFind("DESKTOP.DD") || FileFind("PC.DD")) {
    "Use the original Elijah pair, four CPUs and a fresh test folder.\n";
    return;
  }
  ExeFile("ORDERCHK.HC");
  ExeFile("GUIDETEST.HC");
  WinHorz(left,right);
  WinVert(top,bottom);
  DocClear(,1);
  "Guide report %d. Comparison reports %d.\n",FileFind("GUIDES.DD")!=0,
    FileFind("ORDRAW.DD") && FileFind("ORDCHAT.DD") && FileFind("ORDCTX.DD");
  ApDesktopTest(TRUE);
  ApSave("PC.DD");
}

ApPcCheck;
