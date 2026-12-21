U0 ReverseBytes(U8 *p,I64 size)
{
  I64 left=0,right=size-1;
  I64 tmp;
  while (left<right) {
    tmp=p[left];
    p[left++]=p[right];
    p[right--]=tmp;
  }
}

U0 TestReverse()
{
  U8 bytes[6];
  StrCpy(bytes,"abcde");
  ReverseBytes(bytes,5);
  if (StrCmp(bytes,"edcba")) "Odd length failed.\n";
  else {
    ReverseBytes(bytes,0);
    ReverseBytes(bytes+1,4);
    if (StrCmp(bytes,"eabcd")) "Empty or even length failed.\n";
    else "Reverse passed.\n";
  }
}
TestReverse;
