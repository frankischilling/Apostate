// Run the eight new lessons in an empty UnholyOS task.
I64 TextBytes(U8 *s)
{
  I64 n=0;
  while (s[n]) n++;
  return n;
}

U8 FirstByte(U8 *s)
{
  return *s;
}

U8 TailByte(U8 *s)
{
  if (!*s) return 0;
  while (s[1]) s++;
  return *s;
}

Bool HasByte(U8 *s,U8 key)
{
  while (*s) {
    if (*s==key) return TRUE;
    s++;
  }
  return FALSE;
}

Bool InSpan(I64 x,I64 left,I64 width)
{
  return x>=left && x<left+width;
}

I64 TileColumn(I64 x)
{
  return x/8;
}

I64 PixelIndex(I64 x,I64 y,I64 stride)
{
  return y*stride+x;
}

I64 MirrorX(I64 x,I64 width)
{
  return width-1-x;
}

U0 MoreChecks()
{
  U8 word[4];
  word[0]=65;
  word[1]=0;
  word[2]=66;
  word[3]=0;
  if (TextBytes(word)!=1 || TextBytes("") || TextBytes("rain")!=4) return;
  if (FirstByte("sun")!=115 || FirstByte("") || FirstByte(word)!=65) return;
  if (TailByte("rain")!=110 || TailByte("") || TailByte("m")!=109) return;
  if (!HasByte("rain",105) || HasByte("",65) || HasByte(word,66) || HasByte("a",0)) return;
  if (!InSpan(4,4,3) || !InSpan(6,4,3) || InSpan(7,4,3) || InSpan(4,4,0)) return;
  if (TileColumn(7)!=0 || TileColumn(8)!=1 || TileColumn(23)!=2) return;
  if (PixelIndex(3,2,16)!=35 || PixelIndex(0,0,16)!=0 || PixelIndex(0,1,20)!=20) return;
  if (MirrorX(0,10)!=9 || MirrorX(9,10)!=0 || MirrorX(2,10)!=7) return;
  "Passed eight text and coordinate functions.\n";
}
MoreChecks;
