#define AP_PAIR_CLOCK
#include "CLOCK.HC"
U0 ApMeasurePair()
{
  U64 id=ApPairId;
  if (id && !FileFind("TIME.DD")) ApTimed("Answer training comparison","TIME.DD","MODEL.BIN",id);
}
ApMeasurePair;
