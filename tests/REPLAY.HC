#define AP_REPLAY
#include "PAIRTEST.HC"

I64 ApReports()
{
  I64 i,n=0;
  U8 *list="CAND.DD ALONE.DD LOCAL.DD CONTROL.DD ELMODEL.DD ELLOCAL.DD "
           "SOURCES.DD CODE.DD PLAN.DD POOL.DD VERSES.BIN BYTES.DD WINDOW.DD REOPEN.DD";
  U8 name[32],*p=list;
  while (*p) {
    i=0;
    while (*p && *p!=' ') name[i++]=*p++;
    name[i]=0;
    if (FileFind(name)) n++;
    if (*p) p++;
  }
  return n;
}

U0 ApReplay()
{
  I64 n;
  U64 id=0x9BA5E0CB0028ADC6;
  if (ApReports || ApCpuLimit<4 || !ApPairId ||
      !ApBpe("elijah_bpe.bin") || ApId("elijah_sft_2048.bin",12077624)!=id ||
      ApId("HELDOUT.TSV",2008)!=0xBB7820AE9EDCA4BF) {
    "Check the two pairs, frozen questions, CPUs and empty output paths.\n";
    return;
  }

  ApPairTest;
  if (ApReports!=3) {
    "Check the candidate reports.\n";
    return;
  }
  DocClear(,1);
  "Shipped F64 weights %X, BPE 438C6D9DA6454555, context 2048.\n",id;
  ApBench(4,TRUE);
  ApSave("CONTROL.DD");
  ApCompare("elijah_sft_2048.bin","elijah_bpe.bin",id,4,"ELMODEL.DD","ELLOCAL.DD");
  if (ApReports!=6) {
    "Check the control reports.\n";
    return;
  }

  ExeFile("SOURCES.HC");
  ExeFile("CODE.HC");
  ExeFile("PLAN.HC");
  ExeFile("POOL.HC");
  ExeFile("VERSES.HC");
  ExeFile("BYTES.HC");
  ExeFile("WINDOW.HC");
  n=ApReports;
  "Found %d of 14 reports. Keep this folder for verification.\n",n;
}

#ifndef AP_SEED
ApReplay;
#endif
