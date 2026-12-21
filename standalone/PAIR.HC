#ifndef AP_PAIR
#define AP_PAIR
#include "ELIJAH.HC"

I64 ApWeightBytes()
{
  I64 d=ELIJAH_DIM;
  I64 layer=2*d*d+2*ELIJAH_KV_DIM*d+3*ELIJAH_MLP_HID*d+2*d+2*ELIJAH_HEAD_DIM;
  return 7*sizeof(I64)+(ELIJAH_VOCAB*d+d+ELIJAH_LAYERS*layer)*sizeof(F64);
}

Bool ApWeightHeader(U64 *words,I64 bytes)
{
  return words && bytes==ApWeightBytes && words[0]==0x484A494C45 &&
    words[1]==ELIJAH_VOCAB && words[2]==ELIJAH_LAYERS && words[3]==ELIJAH_DIM &&
    words[4]==ELIJAH_Q_HEADS && words[5]==ELIJAH_KV_HEADS && words[6]==ELIJAH_MLP_HID;
}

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

U64 ApWeightId(U8 *path)
{
  I64 bytes=0;
  U8 *buf=FileRead(path,&bytes);
  U64 id=0;
  if (ApWeightHeader(buf,bytes)) id=ApHash(buf,bytes);
  Free(buf);
  return id;
}

Bool ApBpe(U8 *path)
{
  return ApId(path,9232)==0x438C6D9DA6454555;
}

// MODEL.AP v1 uses Elijah text markers. V2 stores separate role IDs.
// A zero result never selects a fallback file.
U64 ApPairId(U8 *manifest="MODEL.AP",U8 *weights="MODEL.BIN",U8 *bpe="MODEL.BPE",
             I64 *version=NULL)
{
  I64 size=0;
  U64 id=0,*fields=FileRead(manifest,&size);
  Bool v1=fields && size==32 && fields[0]==0x0134364635315041;
  Bool v2=fields && size==40 && fields[0]==0x0234364635315041 &&
    fields[4]==ApHash(fields,32);
  if (version) *version=0;
  if ((v1 || v2) &&
      fields[1] && fields[2]==0x438C6D9DA6454555 && fields[3]==2048 &&
      ApBpe(bpe) && ApWeightId(weights)==fields[1]) {
    id=fields[1];
    if (version) *version=1+v2;
  }
  Free(fields);
  if (!id) "Check MODEL.AP, MODEL.BIN and MODEL.BPE. I cannot use this pair.\n";
  return id;
}
#endif
