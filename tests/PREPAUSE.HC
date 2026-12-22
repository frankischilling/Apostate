#include "TRAIN.HC"
#include "AP.HC"

U0 ApPretrainPauseCheck()
{
  if (mp_cnt<2 || FileFind("CHECK.DD")) return;
  WinMax;
  AutoComplete(OFF);
#ifdef AP_TRAIN64_HC
  ap_train64=TRUE;
#endif
  if (ApPretrainSegment("PART",1,3,3,2,0.015,128,"INIT.BIN") &&
      ApPretrainSegment("WHOLE",3,3,3,2,0.015,128,"INIT.BIN"))
    "Saved the partial and uninterrupted runs.\n";
  else "Pretraining comparison failed.\n";
  ApSave("CHECK.DD");
}

ApPretrainPauseCheck;
