#define AP_PAIR_CLOCK
#include "CLOCK.HC"

U0 ApPairClock()
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  if (!id || mp_cnt<4 || FileFind("TIME.DD")) return;
  WinMax;
  AutoComplete(OFF);
  ApTimed("Candidate","TIME.DD","MODEL.BIN",id);
}
ApPairClock;
