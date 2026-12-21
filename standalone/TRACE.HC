#ifndef AP_TRACE
#define AP_TRACE

U8 *ApCondition(U8 *op)
{
  if (!StrCmp(op,"CountNegative")) return "<0";
  if (!StrCmp(op,"CountPositive")) return ">0";
  if (!StrCmp(op,"CountZero")) return "==0";
  if (!StrCmp(op,"CountEven")) return "%2==0";
  if (!StrCmp(op,"CountOdd")) return "%2!=0";
  if (!StrCmp(op,"CountNonzero")) return "!=0";
  return NULL;
}

Bool ApMatches(U8 *op,I64 v)
{
  if (!StrCmp(op,"CountNegative")) return v<0;
  if (!StrCmp(op,"CountPositive")) return v>0;
  if (!StrCmp(op,"CountZero")) return v==0;
  if (!StrCmp(op,"CountEven")) return !(v&1);
  if (!StrCmp(op,"CountOdd")) return v&1;
  return v!=0;
}

// Only trace decimal integers. The running bound keeps every product
// below 10^14, including when the lesson uses F64.
Bool ApSmallList(U8 *p,U8 *type,I64 *values,I64 *n)
{
  I64 v;
  Bool minus;
  *n=0;
  while (*p==' ') p++;
  if (*p!='}') while (TRUE) {
    if (*n>=16) return FALSE;
    minus=*p=='-';
    if (minus || *p=='+') p++;
    if (!ApDigit(*p)) return FALSE;
    v=0;
    while (ApDigit(*p)) {
      v=v*10+*p++-'0';
      if (v>9999) return FALSE;
    }
    if (minus) v=-v;
    if ((*type=='U' && v<0) || (!StrCmp(type,"U8") && v>255) ||
        (!StrCmp(type,"I8") && (v< -128 || v>127))) return FALSE;
    values[(*n)++]=v;
    while (*p==' ') p++;
    if (*p=='}') break;
    if (*p!=',') return FALSE;
    p++;
    while (*p==' ') p++;
  }
  p++;
  while (*p==' ' || *p=='?' || *p=='.') p++;
  return !*p;
}

Bool ApTrace(ApLesson *lesson,U8 *line)
{
  U8 *p=StrFirstOcc(line,"{"),*op=lesson->operation,*condition;
  I64 values[16],n,i,result=0;
  Bool product;
  if (!p || !op || !lesson->type) return FALSE;
  if (!ApSmallList(p+1,lesson->type,values,&n)) {
    " Give up to 16 whole numbers in braces, like {1,0,3}. Each must fit %s and lie between -9999 and 9999.\n",
      lesson->type;
    return TRUE;
  }
  product=!StrCmp(op,"Product");
  condition=ApCondition(op);
  if (product) result=1;
  for (i=0;i<n;i++) {
    if (condition) result+=ApMatches(op,values[i]);
    else if (product) result*=values[i];
    else result+=values[i];
    if (result>9999999999 || result< -9999999999) {
      " The running product is too large for this example. Try smaller values.\n";
      return TRUE;
    }
  }
  " %s%s returns %d for %d elements.\n",op,lesson->type,result,n;
  if (condition && result) {
    "Matches";
    for (i=0;i<n;i++) if (ApMatches(op,values[i])) " values[%d]",i;
    ".\n";
  } else if (!n) "The loop never reads the array.\n";
  else if (condition) "No element passed the test.\n";
  "I worked through the values here. I did not run your code.\n";
  return TRUE;
}

// Locate a pair of adjacent scalar declarations with decimal initializers.
// Restrict the suggested edit to the one missing semicolon.
U8 *ApScalarEnd(U8 *p)
{
  U8 word[8],*q=p;
  I64 n;
  while (ApFold(*p)!=' ') p++;
  n=p-q;
  if (n<2 || n>3 || *p!=' ') return NULL;
  word[0]=' ';
  MemCpy(word+1,q,n);
  word[n+1]=' ';
  word[n+2]=0;
  if (!StrMatch(word," I8 I16 I32 I64 U8 U16 U32 U64 F64 ")) return NULL;
  while (*p==' ') p++;
  if (ApFold(*p)<'a' && *p!='_') return NULL;
  while (ApFold(*p)!=' ' || *p=='_') p++;
  while (*p==' ') p++;
  if (*p!='=') return NULL;
  p++;
  while (*p==' ') p++;
  if (*p=='+' || *p=='-') p++;
  if (!ApDigit(*p)) return NULL;
  while (ApDigit(*p)) p++;
  return p;
}

Bool ApDelimiter(U8 *line)
{
  U8 *p=line,*first,*next,*end;
  if (!StrFirstOcc(line,"=")) return FALSE;
  for (;*p;p++) {
    if (*p!='I' && *p!='U' && *p!='F') goto scan_next;
    if (p!=line && (ApFold(p[-1])!=' ' || p[-1]=='_')) goto scan_next;
    first=ApScalarEnd(p);
    if (!first || *first!=' ') goto scan_next;
    next=first;
    while (*next==' ') next++;
    end=ApScalarEnd(next);
    if (!end) goto scan_next;
    while (*end==' ') end++;
    if (*end!=';') goto scan_next;
    " End the first declaration with a semicolon before the next type.\n";
    "Failing line\n";
    ElijahPrintToken(p,end+1-p);
    "\nChange it to\n";
    ElijahPrintToken(p,first-p);
    ";\n";
    ElijahPrintToken(next,end+1-next);
    "\n";
    return TRUE;
scan_next:
    ;
  }
  return FALSE;
}
#endif
