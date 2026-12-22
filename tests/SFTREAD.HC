#include "SFT.HC"
#include "AP.HC"

Bool ApRejectSftResume()
{
  I64 size=0;
  U8 *qna=FileRead("QNA.TXT",&size);
  Bool good=qna && size>1 && ApCopyPairFile("SHORT.TXT",qna,size-1);
  Free(qna);
  if (!good) return FALSE;

  U8 *record=FileRead("PART.RST",&size);
  good=record && size==sizeof(ApState) && ApCopyPairFile("CUT.RST",record,size-1);
  Free(record);
  if (!good) return FALSE;

  if (ApSftSegment("PART",3,3,3,2,0.003,"INIT.BIN","PART") ||
      ApSftSegment("NO",1,3,3,2,0.003,"INIT.BIN","PART") ||
      ApSftSegment("NO",3,4,3,2,0.003,"INIT.BIN","PART") ||
      ApSftSegment("NO",3,3,4,2,0.003,"INIT.BIN","PART") ||
      ApSftSegment("NO",3,3,3,1,0.003,"INIT.BIN","PART") ||
      ApSftSegment("NO",3,3,3,2,0.002,"INIT.BIN","PART") ||
      ApSftSegment("NO",3,3,3,2,0.003,"INIT.BIN","PART","SHORT.TXT") ||
      ApSftSegment("NO",3,3,3,2,0.003,"INIT.BIN","CUT"))
    return FALSE;
  ap_train64=FALSE;
  good=!ApSftSegment("NO",3,3,3,2,0.003,"INIT.BIN","PART");
  ap_train64=TRUE;
  return good && !FileFind("NO.BIN") && !FileFind("NO.MOM") && !FileFind("NO.RST");
}

U0 ApSftResumeCheck()
{
  if (mp_cnt<2 || FileFind("CHECK.DD") || FileFind("WHOLE.BIN") || FileFind("REF.BIN")) return;
  WinMax;
  AutoComplete(OFF);
  ap_train64=TRUE;
  if (ApRejectSftResume && ApSftSegment("NEXT",3,3,3,2,0.003,"INIT.BIN","PART"))
    "Rejected the bad requests and resumed fine-tuning.\n";
  else "Fine-tuning restart comparison failed.\n";
  ApSave("CHECK.DD");
}

ApSftResumeCheck;
