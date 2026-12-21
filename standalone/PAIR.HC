#ifndef AP_PAIR
#define AP_PAIR

// FNV-1a identifies the bytes in this experiment. Keep SHA-256 in the run log.
U64 ApId(U8 *path,I64 expected)
{
  I64 size=0,i;
  U8 *buf=FileRead(path,&size);
  U64 h=0xCBF29CE484222325;
  if (!buf || size!=expected) h=0;
  else for (i=0;i<size;i++) h=(h^buf[i])*0x100000001B3;
  Free(buf);
  return h;
}

Bool ApBpe(U8 *path)
{
  return ApId(path,9232)==0x438C6D9DA6454555;
}
#endif
