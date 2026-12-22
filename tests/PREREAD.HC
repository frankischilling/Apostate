#include "TRAIN.HC"
#include "AP.HC"

Bool ApRejectPretrain()
{
  I64 size=0;
  U8 *record=FileRead("PART.RST",&size);
  Bool good=record && size==sizeof(ApState) &&
            ApCopyPairFile("CUT.RST",record,size-1);
  Free(record);
  if (!good) return FALSE;

  if (ApPretrainSegment("PART",3,3,3,2,0.015,128,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",1,3,3,2,0.015,128,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",3,4,3,2,0.015,128,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",3,3,4,2,0.015,128,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",3,3,3,1,0.015,128,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",3,3,3,2,0.002,128,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",3,3,3,2,0.015,256,"INIT.BIN","PART") ||
      ApPretrainSegment("NO",3,3,3,2,0.015,128,"INIT.BIN","CUT"))
    return FALSE;
#ifdef AP_TRAIN64_HC
  ap_train64=FALSE;
  good=!ApPretrainSegment("NO",3,3,3,2,0.015,128,"INIT.BIN","PART");
  ap_train64=TRUE;
#endif
  return good && !FileFind("NO.BIN") && !FileFind("NO.MOM") && !FileFind("NO.RST");
}

U0 ApPretrainResumeCheck()
{
  if (mp_cnt<2 || FileFind("CHECK.DD") || FileFind("WHOLE.BIN")) return;
  WinMax;
  AutoComplete(OFF);
#ifdef AP_TRAIN64_HC
  ap_train64=TRUE;
#endif
  if (ApRejectPretrain && ApPretrainSegment("NEXT",3,3,3,2,0.015,128,"INIT.BIN","PART"))
    "Rejected the bad requests and resumed the original schedule.\n";
  else "Pretraining restart comparison failed.\n";
  ApSave("CHECK.DD");
}

ApPretrainResumeCheck;
