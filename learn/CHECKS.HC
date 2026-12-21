I64 Square(I64 x)
{
  return x*x;
}

Bool Even(I64 n)
{
  return !(n&1);
}

I64 BoundTen(I64 n)
{
  if (n<0) return 0;
  if (n>10) return 10;
  return n;
}

I64 Lesser(I64 a,I64 b)
{
  if (a<b) return a;
  return b;
}

I64 ToMinutes(I64 hours)
{
  return hours*60;
}

I64 LastDigit(I64 n)
{
  return n%10;
}

Bool IsDecByte(U8 ch)
{
  return ch>='0' && ch<='9';
}

I64 FlipLow(I64 x)
{
  return x^1;
}

I64 Triangle(I64 n)
{
  I64 i,total=0;
  for (i=1;i<=n;i++) total+=i;
  return total;
}

I64 DigitCount(I64 n)
{
  I64 k=1;
  while (n>=10) {
    n/=10;
    k++;
  }
  return k;
}

U0 SwapPair(I64 *x,I64 *y)
{
  I64 t=*x;
  *x=*y;
  *y=t;
}

U0 AddTwo(I64 *p)
{
  *p+=2;
}

U0 CheckLessons()
{
  I64 a=3,b=7,c=8,x=37,saved=x,i=0,h=0;
  U8 top[1];
  F64 half=0.5;
  top[0]=255;
  SwapPair(&a,&b);
  AddTwo(&c);
  x/=10;
  if (sizeof(I64)!=8 || sizeof(U8)!=1 || sizeof(F64)!=8 || top[0]!=255 ||
      half+half!=1.0 || x!=3 || saved!=37 || i++!=0 || ++i!=2) {
    "Type or expression check failed.\n";
    return;
  }
  for (i=0;i<4;i++) h++;
  while (h) {
    if (h==4) break;
    h--;
  }
  if (h!=4) return;
  if (!(Square(-3)==9 && Square(0)==0)) {
    "Listing 1 failed.\n";
    return;
  }
  if (!(Even(-2) && !Even(3) && Even(0))) {
    "Listing 2 failed.\n";
    return;
  }
  if (!(BoundTen(-1)==0 && BoundTen(8)==8 && BoundTen(11)==10)) {
    "Listing 3 failed.\n";
    return;
  }
  if (!(Lesser(2,3)==2 && Lesser(-1,-1)==-1 && Lesser(7,2)==2)) {
    "Listing 4 failed.\n";
    return;
  }
  if (!(ToMinutes(2)==120 && ToMinutes(0)==0)) {
    "Listing 5 failed.\n";
    return;
  }
  if (!(LastDigit(123)==3 && LastDigit(50)==0)) {
    "Listing 6 failed.\n";
    return;
  }
  if (!(IsDecByte('0') && IsDecByte('9') && !IsDecByte('a'))) {
    "Listing 7 failed.\n";
    return;
  }
  if (!(FlipLow(5)==4 && FlipLow(4)==5)) {
    "Listing 8 failed.\n";
    return;
  }
  if (!(Triangle(4)==10 && Triangle(0)==0)) {
    "Listing 9 failed.\n";
    return;
  }
  if (!(DigitCount(0)==1 && DigitCount(99)==2 && DigitCount(102)==3)) {
    "Listing 10 failed.\n";
    return;
  }
  if (!(a==7 && b==3)) {
    "Listing 11 failed.\n";
    return;
  }
  if (!(c==10)) {
    "Listing 12 failed.\n";
    return;
  }
  "Passed 12 listings and the value checks.\n";
}
CheckLessons;
