#include "AP.HC"
#include "BENCH.HC"

U0 ApWorkers()
{
  I64 n;
  if (FileFind("WORKERS.DD")) {
    "Archive WORKERS.DD before testing again.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  for (n=1;n<=mp_cnt && n<=8;n*=2) {
    ApBench(n,TRUE);
    if (g_lin_active || g_lin_ncores!=1) {
      "Worker cleanup failed.\n";
      return;
    }
    Yield;
  }
  ApSave("WORKERS.DD");
}

ApWorkers;
ExeFile("READ.HC");
ExeFile("VERSES.HC");
ExeFile("EVAL.HC");
"Check WORKERS.DD, READ.DD, VERSES.BIN and ELVAL.DD.\n";
