#include "COMPARE.HC"
#include "BENCH.HC"

// Use the same CPU count in the VM and on the W541.
U0 ApPairTest()
{
  I64 version=0;
  U64 id=ApPairId(,,,&version);
  if (!id) return;
  if (ApCpuLimit<4 || FileFind("CAND.DD") || FileFind("ALONE.DD") ||
      FileFind("LOCAL.DD") || ApId("HELDOUT.TSV",2008)!=0xBB7820AE9EDCA4BF) {
    "Use a fresh folder with the frozen questions and at least four CPUs.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  "MODEL.AP v%d, F64 weights %X, BPE 438C6D9DA6454555, context 2048.\n",version,id;
  ApBench(4,TRUE,"MODEL.BIN","MODEL.BPE",id);
  if (!ApPoolIdle) {
    "Check the worker pool.\n";
    return;
  }
  ApSave("CAND.DD");
  ApCompare("MODEL.BIN","MODEL.BPE",id,4,,,version==2);
}
#ifndef AP_REPLAY
ApPairTest;
#endif
