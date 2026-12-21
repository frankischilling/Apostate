#include "BIND.HC"
#include "AP.HC"

Bool CheckBinding()
{
  U64 *w;
  I64 size=0,last;
  Bool ok;
  w=FileRead("TUNED.BIN",&size);
  if (!ApFiniteModel(w,size)) {
    Free(w);
    return FALSE;
  }
  last=size/8-1;
  w[0]=0;
  ok=!ApFiniteModel(w,size);
  w[0]=0x484A494C45;
  w[last]=0x7FF0000000000000;
  ok=ok && !ApFiniteModel(w,size);
  w[last]=0xFFF8000000000001;
  ok=ok && !ApFiniteModel(w,size);
  Free(w);
  if (!ok) return FALSE;
  "Rejected bad magic, infinity and NaN in memory.\n";
  if (BindModel("TRY.BPE","TRY.BPE") || BindModel("TUNED.BIN","TUNED.BIN") ||
      FileFind("MODEL.AP") || FileFind("MODEL.BIN") || FileFind("MODEL.BPE"))
    return FALSE;
  if (!BindModel("TUNED.BIN","TRY.BPE") ||
      BindModel("elijah_sft_2048.bin","elijah_bpe.bin")) return FALSE;
  return ApPairId==ApId("TUNED.BIN",12077624);
}

U0 CheckBindFiles()
{
  if (FileFind("BIND.DD") || FileFind("MODEL.AP") ||
      FileFind("MODEL.BIN") || FileFind("MODEL.BPE")) {
    "Use a fresh directory for the test.\n";
    return;
  }
  DocClear(,1);
  if (CheckBinding) "Pair checks passed.\n";
  else "Pair checks failed.\n";
  ApSave("BIND.DD");
}
CheckBindFiles;
