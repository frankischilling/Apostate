// Run in a fresh standalone folder with the three earlier pairs.
#define AP_PAIR_CLOCK
#include "CLOCK.HC"
#include "BIND.HC"

U0 ApWideComparison()
{
  U64 id=0xCC683F940849ABD1;
  if (mp_cnt<4 || FileFind("TIME.DD") || FileFind("CAND.DD") ||
      FileFind("NEAR.DD") || FileFind("RECALL.BIN") ||
      ApId("WIDE.BIN",12077624)!=id || ApId("WIDE.TSV",28800)!=0x43F4B809459FC0D4 ||
      !BindModel("WIDE.BIN","elijah_bpe.bin",TRUE)) return;
  WinMax;
  AutoComplete(OFF);
  ApTimed("Wide","TIME.DD","MODEL.BIN",id);
  ApClockTest;
  if (!FileFind("TIME.DD") || !FileFind("SECOND.DD")) return;
  ExeFile("QUEST.HC");
  if (!FileFind("EXTRA.DD")) return;
  ExeFile("MORECALL.HC");
  if (!FileFind("RECALL.DD")) return;
  ExeFile("RELATED.HC");
  if (FileFind("GUIDED.DD")) "Saved comparison.\n";
}
ApWideComparison;
