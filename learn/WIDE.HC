#include "LONG.HC"

// Preserve the first experiment. Insert one blank line between the sets.
Bool ApCombine()
{
  I64 n=0,m=0;
  U8 *base,*more,*both;
  Bool ok=FALSE;
  if (FileFind("WIDE.TSV")) return FALSE;
  base=FileRead("TRAIN.TSV",&n);
  more=FileRead("MORE.TSV",&m);
  if (base && more && n==13349 && m==15450 &&
      ApHash(base,n)==0x969898779514AD4F &&
      ApHash(more,m)==0x0963E6E4C1EA1256) {
    both=MAlloc(n+1+m);
    if (both) {
      MemCpy(both,base,n);
      both[n]=10;
      MemCpy(both+n+1,more,m);
      ok=FileWrite("WIDE.TSV",both,n+1+m) &&
        ApId("WIDE.TSV",28800)==0x43F4B809459FC0D4;
      Free(both);
    }
  }
  Free(base);
  Free(more);
  return ok;
}

if (ApCombine) "Saved and verified WIDE.TSV.\n";
else "Check the lesson files and use an empty output path.\n";
