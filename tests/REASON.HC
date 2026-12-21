#include "COMPARE.HC"
#ifndef AP_REASON
#define AP_REASON
U0 ApReason(U8 *path="REASON.TSV",U8 *report="REASON.DD",
            I64 size=3259,U64 fingerprint=0x30C5116AF36A93EE)
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *prompts;
  if (!id || mp_cnt<4 || FileFind(report) || ApId(path,size)!=fingerprint) return;
  prompts=FileRead(path);
  if (prompts)
    ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,FALSE,report,4,version==2);
  Free(prompts);
}
#endif

#ifndef AP_REASON_MANUAL
ApReason;
#endif
