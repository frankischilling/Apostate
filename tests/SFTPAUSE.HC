#include "SFT.HC"
#include "AP.HC"

U0 ApSftPauseCheck()
{
  if (mp_cnt<2 || FileFind("CHECK.DD") || FileFind("REF.BIN")) return;
  WinMax;
  AutoComplete(OFF);
  ap_train64=TRUE;
  ElijahSft(3,3,2,0.003,"INIT.BIN","elijah_bpe.bin","QNA.TXT","REF.BIN");
  if (FileFind("REF.BIN") && ApSftSegment("PART",1,3,3,2,0.003,"INIT.BIN") &&
      ApSftSegment("WHOLE",3,3,3,2,0.003,"INIT.BIN"))
    "Saved the three fine-tuning runs.\n";
  else "Fine-tuning comparison failed.\n";
  ApSave("CHECK.DD");
}

ApSftPauseCheck;
