#include "LONG.HC"
#include "AP.HC"

U0 ApPauseTest()
{
  I64 n,k;
  if (mp_cnt<4 || FileFind("PAUSE.DD") ||
      ApId("elijah_yarn.bin",12077624)!=0x7092892D3FE18BB6 ||
      ApId("TRAIN.TSV",13349)!=0x969898779514AD4F) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  n=ApSegment("WHOLE",12,12,5,4,0.003);
  if (!n) return;
  k=ApSegment("PART",11,12,5,4,0.003);
  if (!k || k>=n) return;
  "Saved both runs. Keep PART.BIN, PART.MOM and PART.RST together.\n";
  ApSave("PAUSE.DD");
}
ApPauseTest;
