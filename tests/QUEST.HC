// Run all three sets with the same verified pair and four workers.
#define AP_REPLAY
#include "PAIRTEST.HC"

Bool ApQuestions(U8 *path,U8 *raw,U8 *local,U64 id,I64 version)
{
  U8 *text=FileRead(path),*copy;
  Bool ok;
  if (!text) return FALSE;
  copy=StrNew(text);
  ok=ApEvalSet(copy,"MODEL.BIN","MODEL.BPE",id,FALSE,raw,4,version==2) &&
     ApEvalSet(text,"MODEL.BIN","MODEL.BPE",id,TRUE,local,4,version==2);
  Free(copy);
  Free(text);
  return ok;
}

U0 ApQuest()
{
  I64 v;
  U64 id=ApPairId(,,,&v);
  if (!id || mp_cnt<4 || FileFind("CAND.DD") || FileFind("ALONE.DD") ||
      FileFind("LOCAL.DD") || FileFind("RAW.DD") || FileFind("HELP.DD") ||
      FileFind("PLAIN.DD") || FileFind("EXTRA.DD") ||
      ApId("HELDOUT.TSV",2008)!=0xBB7820AE9EDCA4BF ||
      ApId("TRANSFER.TSV",2053)!=0xBB99E8C37E06DE43 ||
      ApId("NOVEL.TSV",2244)!=0x94A42579899AE0B7) {
    "Check the files, four CPUs and empty output paths.\n";
    return;
  }
  ApPairTest;
  if (FileFind("CAND.DD") && FileFind("ALONE.DD") && FileFind("LOCAL.DD") &&
      ApQuestions("TRANSFER.TSV","RAW.DD","HELP.DD",id,v) &&
      ApQuestions("NOVEL.TSV","PLAIN.DD","EXTRA.DD",id,v))
    "Saved the benchmark and six transcripts for %X.\n",id;
}
ApQuest;
