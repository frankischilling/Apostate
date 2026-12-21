#ifndef AP_COUNT
#define AP_COUNT
#include "TIME.HC"

#define AP_COUNT_UNIT 24

class ApCount
{
  U8 unit[AP_COUNT_UNIT];
  I64 total;
};

I64 ApCountNumber(U8 *word)
{
  if (ApDigit(*word) && StrLen(word)>4) return -1;
  return ApTimeWord(word);
}

Bool ApCountUnit(ApCount *a,U8 *word)
{
  I64 n=StrLen(a->unit),size=StrLen(word);
  if (!n) return FALSE;
  return !StrCmp(word,a->unit) ||
         (size==n+1 && word[n]=='s' && !StrNCmp(word,a->unit,n)) ||
         (size+1==n && a->unit[size]=='s' && !StrNCmp(word,a->unit,size));
}

I64 ApCountWords(U8 *text,U8 **word)
{
  U8 *p=text,*q;
  I64 n=0;
  for (;*p;p++) {
    if (*p==' ' || *p=='\t') *p=' ';
    else if (ApFold(*p)==' ') return 0;
    else *p=ApFold(*p);
  }
  p=text;
  while (TRUE) {
    while (*p==' ') p++;
    if (!*p) break;
    if (n==12) return 0;
    word[n++]=p;
    q=StrFirstOcc(p," ");
    if (!q) break;
    *q=0;
    p=q+1;
  }
  return n;
}

Bool ApCountGroup(ApCount *a,U8 **word,I64 n,I64 *groups,I64 *each)
{
  I64 x,y;
  U8 *p;
  if (n>=7 && (!StrCmp(word[0],"i") || !StrCmp(word[0],"we")) &&
      !StrCmp(word[1],"have")) {
    word+=2;
    n-=2;
  }
  if (n!=5 && n!=6) return FALSE;
  x=ApCountNumber(word[0]);
  y=ApCountNumber(word[3]);
  if (x<0 || y<0 || StrLen(word[4])>=AP_COUNT_UNIT) return FALSE;
  for (p=word[1];*p;p++) if (*p<'a' || *p>'z') return FALSE;
  for (p=word[4];*p;p++) if (*p<'a' || *p>'z') return FALSE;
  if (StrCmp(word[2],"of") && StrCmp(word[2],"hold") &&
      StrCmp(word[2],"contain") && StrCmp(word[2],"with")) return FALSE;
  if (n==5 && StrCmp(word[2],"of")) return FALSE;
  if (n==6 && StrCmp(word[5],"each") && StrCmp(word[5],"apiece")) return FALSE;
  StrCpy(a->unit,word[4]);
  a->total=x*y;
  *groups=x;
  *each=y;
  return TRUE;
}

Bool ApCountChange(ApCount *a,U8 **word,I64 n,I64 *change)
{
  I64 i=0,end=n,sign=1,amount;
  if (n<3) return FALSE;
  if (!StrCmp(word[0],"i") || !StrCmp(word[0],"we")) {
    i=2;
    if (!StrCmp(word[1],"use") || !StrCmp(word[1],"remove") || !StrCmp(word[1],"lose"))
      sign=-1;
    else if (!StrCmp(word[1],"give") && !StrCmp(word[2],"away")) {
      sign=-1;
      i=3;
    } else if (StrCmp(word[1],"add") && StrCmp(word[1],"receive")) return FALSE;
  } else {
    if ((StrCmp(word[n-2],"come") && StrCmp(word[n-2],"comes")) ||
        StrCmp(word[n-1],"back")) {
      if ((StrCmp(word[n-2],"are") && StrCmp(word[n-2],"is")) ||
          StrCmp(word[n-1],"returned")) return FALSE;
    }
    end-=2;
  }
  if (i>=end) return FALSE;
  amount=ApCountNumber(word[i++]);
  if (amount<0) return FALSE;
  if (end==i+1) {
    if (!ApCountUnit(a,word[i])) return FALSE;
  } else if (end==i+2) {
    if (StrCmp(word[i],"of") || (StrCmp(word[i+1],"them") && StrCmp(word[i+1],"those")))
      return FALSE;
  } else if (i!=end) return FALSE;
  *change=amount*sign;
  return TRUE;
}

Bool ApCountQuestion(ApCount *a,U8 **word,I64 n)
{
  if (n && !StrCmp(*word,"now")) {
    word++;
    n--;
  }
  if (n<2) return FALSE;
  if (StrCmp(word[0],"how") || StrCmp(word[1],"many")) return FALSE;
  if (n>2 && ApCountUnit(a,word[2])) {
    word++;
    n--;
  }
  if (n==2) return TRUE;
  if (n==3) return !StrCmp(word[2],"remain") || !StrCmp(word[2],"now");
  if (n!=4) return FALSE;
  return !StrCmp(word[2],"are") && !StrCmp(word[3],"left");
}

// Commit the total only after every sentence belongs to this count.
Bool ApCountChat(ApCount *saved,U8 *line,Bool reply=TRUE)
{
  ApCount a;
  U8 copy[256],*p=copy,*end,*word[12];
  I64 len=StrLen(line),n,groups=0,each=0,change=0,parts=0;
  Bool group=FALSE,changed=FALSE,ask=FALSE,question;
  if (!len || len>255) return FALSE;
  MemCpy(&a,saved,sizeof(ApCount));
  StrCpy(copy,line);
  while (*p && ++parts<=3) {
    end=StrFirstOcc(p,".");
    if (end && end[1] && end[1]!=' ' && end[1]!='\t') return FALSE;
    if (end) *end=0;
    n=StrLen(p);
    if (!n) return FALSE;
    question=p[n-1]=='?';
    if (question) p[n-1]=0;
    n=ApCountWords(p,word);
    if (!n || ask) return FALSE;
    if (!question && !group && !changed && ApCountGroup(&a,word,n,&groups,&each)) group=TRUE;
    else if (!question && !changed && ApCountChange(&a,word,n,&change)) changed=TRUE;
    else if (ApCountQuestion(&a,word,n)) ask=TRUE;
    else return FALSE;
    if (!end) break;
    p=end+1;
    while (*p==' ' || *p=='\t') p++;
  }
  if (parts>3) return FALSE;
  if (!a.unit[0]) {
    if (reply) " How many did you start with?\n";
    return TRUE;
  }
  if (change<0 && a.total+change<0) {
    if (reply) " Only %d remain. How many should I take away?\n",a.total;
    return TRUE;
  }
  if (change>0 && a.total>0x7FFFFFFFFFFFFFFF-change) {
    if (reply) " That exceeds the count I can keep.\n";
    return TRUE;
  }
  if (reply) {
    if (group) " %d x %d",groups,each;
    else " %d",a.total;
    if (change<0) " - %d",-change;
    if (change>0) " + %d",change;
    if (group || changed) " = %d",a.total+change;
    ".\n";
  }
  a.total+=change;
  MemCpy(saved,&a,sizeof(ApCount));
  return TRUE;
}
#endif
