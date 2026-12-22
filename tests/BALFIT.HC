#include "WIDE.HC"
#include "MIXDATA.HC"

U0 ApMixTrial(Bool balanced)
{
  if (mp_cnt<8 || ApWeightId("elijah_sft_2048.bin")!=0x9BA5E0CB0028ADC6 ||
      FileFind("MID.BIN") || FileFind("FIN.BIN")) return;
  ap_balance_mix=balanced;
  "Mixed lessons, balanced sampling %d.\n",balanced;
  if (ApSegment("MID",96,192,15,8,0.003,NULL,"MIX.TSV","elijah_sft_2048.bin") &&
      ApSegment("FIN",192,192,15,8,0.003,"MID","MIX.TSV","elijah_sft_2048.bin"))
    "Saved both mixed-lesson segments.\n";
}
