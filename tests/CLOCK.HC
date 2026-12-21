// Bracket each benchmark with two independent samples of the TSC
// against the guest timer. Do not change the OS calibration.
#include "AP.HC"
#include "BENCH.HC"

U0 ApTimer(U8 *label)
{
  I64 t0,t1;
  F64 start=tS,elapsed;
  t0=GetTSC;
  Sleep(750);
  t1=GetTSC;
  elapsed=tS-start;
  "%s %d ticks in %.6f seconds\n",label,t1-t0,elapsed;
}

U0 ApTimed(U8 *label,U8 *path,U8 *model,U64 id)
{
  I64 t0,t1;
  F64 start,elapsed;
  DocClear(,1);
  "Clock check %s, F64 file %X, BPE 438C6D9DA6454555.\n",label,id;
  ApTimer("Before");
  start=tS;
  t0=GetTSC;
  ApBench(4,TRUE,model,"elijah_bpe.bin",id);
  t1=GetTSC;
  elapsed=tS-start;
  "During %d ticks in %.6f seconds\n",t1-t0,elapsed;
  ApTimer("After");
  if (ApPoolIdle) ApSave(path);
}

U0 ApClockTest()
{
  I64 version;
  U64 seed=ApPairId("SEED.AP","SEED.BIN","elijah_bpe.bin",&version),candidate;
  if (mp_cnt<4 || version!=2 || seed!=0x4B2D2F7E59DD66EC ||
      ApId("elijah_sft_2048.bin",12077624)!=0x9BA5E0CB0028ADC6 ||
      FileFind("ORIGINAL.DD") || FileFind("FIRST.DD") || FileFind("SECOND.DD"))
    return;
  candidate=ApPairId("TWICE.AP","TWICE.BIN","elijah_bpe.bin",&version);
  if (version!=2 || !candidate || candidate==seed) return;
  WinMax;
  AutoComplete(OFF);
  ApTimed("Elijah","ORIGINAL.DD","elijah_sft_2048.bin",0x9BA5E0CB0028ADC6);
  ApTimed("Seed","FIRST.DD","SEED.BIN",seed);
  ApTimed("Twice","SECOND.DD","TWICE.BIN",candidate);
  if (FileFind("ORIGINAL.DD") && FileFind("FIRST.DD") && FileFind("SECOND.DD"))
    "Saved three clock reports.\n";
}
#ifndef AP_PAIR_CLOCK
ApClockTest;
#endif
