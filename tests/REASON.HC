#include "COMPARE.HC"
U0 ApReason()
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *prompts;
  if (!id || mp_cnt<4 || FileFind("REASON.DD") ||
      ApId("REASON.TSV",3259)!=0x30C5116AF36A93EE) return;
  prompts=FileRead("REASON.TSV");
  if (prompts)
    ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,FALSE,"REASON.DD",4,version==2);
  Free(prompts);
}
ApReason;
