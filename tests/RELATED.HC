// This set shares topics with MORE.TSV. Score it separately.
#include "COMPARE.HC"

U0 ApRelated()
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *text,*copy;
  if (!id || mp_cnt<4 || FileFind("NEAR.DD") || FileFind("GUIDED.DD") ||
      ApId("RELATED.TSV",2086)!=0x12B73C16AAB86E97) return;
  WinMax;
  AutoComplete(OFF);
  text=FileRead("RELATED.TSV");
  if (!text) return;
  copy=StrNew(text);
  if (ApEvalSet(copy,"MODEL.BIN","MODEL.BPE",id,FALSE,"NEAR.DD",4,version==2))
    ApEvalSet(text,"MODEL.BIN","MODEL.BPE",id,TRUE,"GUIDED.DD",4,version==2);
  Free(copy);
  Free(text);
}
ApRelated;
