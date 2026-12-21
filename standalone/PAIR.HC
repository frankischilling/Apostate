#ifndef AP_PAIR
#define AP_PAIR

// FNV-1a identifies the bytes in this experiment. Keep SHA-256 in the run log.
U64 ApHash(U8 *buf,I64 size)
{
  I64 i;
  U64 h=0xCBF29CE484222325;
  for (i=0;i<size;i++) h=(h^buf[i])*0x100000001B3;
  return h;
}

U64 ApId(U8 *path,I64 expected)
{
  I64 size=0;
  U8 *buf=FileRead(path,&size);
  U64 h=0;
  if (buf && size==expected) h=ApHash(buf,size);
  Free(buf);
  return h;
}

Bool ApBpe(U8 *path)
{
  return ApId(path,9232)==0x438C6D9DA6454555;
}

// MODEL.AP v1 pairs the original BPE with a full-size F64 Elijah save.
// A zero result never selects a fallback file.
U64 ApPairId(U8 *manifest="MODEL.AP",U8 *weights="MODEL.BIN",U8 *bpe="MODEL.BPE")
{
  I64 size=0;
  U64 id=0,*fields=FileRead(manifest,&size);
  if (fields && size==32 && fields[0]==0x0134364635315041 &&
      fields[1] && fields[2]==0x438C6D9DA6454555 && fields[3]==2048 &&
      ApBpe(bpe) && ApId(weights,12077624)==fields[1])
    id=fields[1];
  Free(fields);
  if (!id) "Check MODEL.AP v1, MODEL.BIN and MODEL.BPE. I cannot use this pair.\n";
  return id;
}
#endif
