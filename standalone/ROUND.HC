#include "SFT.HC"
#include "PAIR.HC"

// Keep the fork's tokenizer and checkpoint out of the training output paths.
Bool ApSameFile(U8 *a,U8 *b,I64 size)
{
  I64 na=0,nb=0;
  U8 *x=FileRead(a,&na),*y=FileRead(b,&nb);
  Bool same=x && y && na==size && nb==size && !MemCmp(x,y,size);
  Free(x); Free(y);
  return same;
}

Bool ApWeights(U8 *path)
{
  I64 size=0;
  U8 *buf=FileRead(path,&size);
  I64 *h=buf;
  Bool ok=buf && size==12077624 && h[0]==0x484A494C45 &&
    h[1]==1024 && h[2]==7 && h[3]==128 && h[4]==4 && h[5]==2 && h[6]==384;
  Free(buf);
  return ok;
}

Bool ApRound()
{
  F64 start=tS;
  if (FileFind("TRY.BPE") || FileFind("BASE.BIN") || FileFind("LONG.BIN") ||
      FileFind("TUNED.BIN")) {
    "Use a fresh directory. A trial file already exists.\n";
    return FALSE;
  }
  if (!ApBpe("elijah_bpe.bin") ||
      ApId("BIBLE.TXT",4164671)!=0x9873834EB32DF872 ||
      ApId("QNA.TXT",58091)!=0x558EE48891FF8ABF) {
    "Expected the original Elijah training files.\n";
    return FALSE;
  }
  ElijahTrain(1,2,2,0.015,128,NULL,"BIBLE.TXT","BASE.BIN","TRY.BPE");
  if (!ApSameFile("TRY.BPE","elijah_bpe.bin",9232) || !ApWeights("BASE.BIN")) {
    "Check the tokenizer and base checkpoint.\n";
    return FALSE;
  }
  ElijahTrain(1,1,1,0.002,2048,"BASE.BIN","BIBLE.TXT","LONG.BIN","TRY.BPE");
  if (!ApWeights("LONG.BIN") || ApSameFile("BASE.BIN","LONG.BIN",12077624)) {
    "Context extension failed to write new weights.\n";
    return FALSE;
  }
  ElijahSft(1,2,2,0.003,"LONG.BIN","TRY.BPE","QNA.TXT","TUNED.BIN");
  if (!ApWeights("TUNED.BIN") || ApSameFile("LONG.BIN","TUNED.BIN",12077624)) {
    "Fine-tuning failed to write new weights.\n";
    return FALSE;
  }
  "Trial weights saved in %.2fs. Use TUNED.BIN with TRY.BPE.\n",tS-start;
  return TRUE;
}
