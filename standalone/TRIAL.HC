#include "ROUND.HC"
#include "AP.HC"

U0 ApTrial()
{
  U64 id;
  if (FileFind("TRIAL.DD") || !ApRound) return;
  id=ApId("TUNED.BIN",12077624);
  "Trial FNV64 %X\n",id;
  XTalk(Fs,"/temp 0\n/len 8\nWhat is love?\n/stats\n/quit\n");
  ApChat("TUNED.BIN","TRY.BPE",id);
  ApSave("TRIAL.DD");
}

ApTrial;
