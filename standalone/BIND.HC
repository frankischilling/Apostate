#ifndef AP_BIND
#define AP_BIND
#include "PAIR.HC"

Bool ApFiniteModel(U64 *w,I64 size)
{
  I64 i;
  if (!w || size!=12077624 || w[0]!=0x484A494C45 || w[1]!=1024 ||
      w[2]!=7 || w[3]!=128 || w[4]!=4 || w[5]!=2 || w[6]!=384) return FALSE;
  // Inspect the exponent directly. Never load a possible NaN into the FPU.
  for (i=7;i<size/8;i++) {
    if (((w[i]>>52)&0x7FF)==0x7FF) return FALSE;
    if (!(i&65535)) Yield;
  }
  return TRUE;
}

Bool ApCopyPairFile(U8 *path,U8 *data,I64 size)
{
  I64 actual=0;
  U8 *copy;
  Bool ok;
  if (FileFind(path) || !FileWrite(path,data,size)) return FALSE;
  copy=FileRead(path,&actual);
  ok=copy && actual==size && !MemCmp(copy,data,size);
  Free(copy);
  return ok;
}

// Bind only a checkpoint trained with this tokenizer. The legacy header
// carries no BPE ID. Supply both files from the same run.
Bool BindModel(U8 *checkpoint,U8 *tokenizer,Bool framed=FALSE)
{
  I64 size=0,n=0;
  U64 fields[5];
  I64 version=0;
  U8 *model,*bpe;
  Bool ok=FALSE;
  if (FileFind("MODEL.AP") || FileFind("MODEL.BIN") || FileFind("MODEL.BPE")) {
    "Preserve the earlier pair. Choose a fresh directory.\n";
    return FALSE;
  }
  bpe=FileRead(tokenizer,&n);
  if (!bpe || n!=9232 || ApHash(bpe,n)!=0x438C6D9DA6454555) {
    "Expected the original Elijah BPE.\n";
    Free(bpe);
    return FALSE;
  }
  model=FileRead(checkpoint,&size);
  if (ApFiniteModel(model,size)) {
    fields[0]=0x0134364635315041;
    if (framed) fields[0]=0x0234364635315041;
    fields[1]=ApHash(model,size);
    fields[2]=0x438C6D9DA6454555;
    fields[3]=2048;
    fields[4]=ApHash(fields,32);
    if (fields[1] && ApCopyPairFile("MODEL.BIN",model,size) &&
        ApCopyPairFile("MODEL.BPE",bpe,n) &&
        ApCopyPairFile("MODEL.AP",fields,32+8*framed) &&
        ApPairId(,,,&version)==fields[1] && version==1+framed) {
      "Verified MODEL.AP v%d. Checkpoint %X, tokenizer %X.\n",version,fields[1],fields[2];
      ok=TRUE;
    } else "Pair write failed. Check the disk and preserve partial files.\n";
  } else "Expected a complete, finite Elijah 1.5M F64 checkpoint.\n";
  Free(model);
  Free(bpe);
  return ok;
}
#endif
