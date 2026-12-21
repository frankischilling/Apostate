#ifndef AP_LESSON
#define AP_LESSON
#include "KJV.HC"

class ApLesson
{
  U8 *type,*operation;
  Bool guard;
};

U8 *ApType(U8 *w)
{
  if (StrMatch(" i64 ",w)) return "I64";
  if (StrMatch(" i32 ",w)) return "I32";
  if (StrMatch(" i16 ",w)) return "I16";
  if (StrMatch(" i8 ",w)) return "I8";
  if (StrMatch(" u32 ",w)) return "U32";
  if (StrMatch(" u16 ",w)) return "U16";
  if (StrMatch(" u8 ",w) || StrMatch(" byte ",w)) return "U8";
  if (StrMatch(" f64 ",w)) return "F64";
  return NULL;
}

U8 *ApOperation(U8 *w)
{
  if (StrMatch(" product ",w) || StrMatch(" multiply ",w) ||
      StrMatch(" multiplies ",w)) return "Product";
  if (StrMatch(" nonzero ",w) || StrMatch(" non zero ",w)) return "CountNonzero";
  if (StrMatch(" sum ",w) || StrMatch(" sums ",w) ||
      StrMatch(" add ",w) || StrMatch(" total ",w)) return "Sum";
  return NULL;
}

// Only types and operators selected above enter the listing. The chat task
// displays the text and never passes it to ExeFile, ExePrint or XTalk.
U0 ApArrayCode(ApLesson *lesson)
{
  U8 *op=lesson->operation,*type=lesson->type,*ret="I64",*initial="0";
  Bool product=!StrCmp(op,"Product"),count=!StrCmp(op,"CountNonzero");
  if (!StrCmp(type,"F64") && !count) {
    ret="F64";
    if (product) initial="1.0";
    else initial="0.0";
  } else if (product) initial="1";
  " Put this function in your .HC file.\n";
  "%s %s%s(%s *values,I64 count)\n",ret,op,type,type;
  "{\n  I64 i;\n";
  "  %s result=%s;\n",ret,initial;
  if (lesson->guard)
    "  if (count<=0) return %s;\n",initial;
  "  for (i=0;i<count;i++)\n";
  if (count) "    if (values[i]!=0) result++;\n";
  else if (product) "    result*=values[i];\n";
  else "    result+=values[i];\n";
  "  return result;\n}\n";
  if (lesson->guard)
    "An empty array returns %s before the first read. Pass NULL with a count of zero.\n",initial;
  else
    "Pass the number of elements as count. The loop skips an empty array.\n";
  "For a positive count, values must point to that many elements. The caller owns the array.\n";
  if (!count && !StrCmp(ret,"I64"))
    "Keep the result within the I64 range. This function does not check for overflow.\n";
}

// Recognize a local initializer only when each item is a numeric literal.
// The rewrite never copies an arbitrary expression into the code block.
Bool ApLocalArray(U8 *line,U8 *type)
{
  U8 *p,*q,*start,*end,name[32],literal[8][32];
  I64 count,i,n;
  if (!type || !StrMatch("{",line) || !StrMatch("[",line)) return FALSE;
  start=StrMatch(type,line);
  if (!start) return FALSE;
  p=start+StrLen(type);
  if (*p!=' ') return FALSE;
  while (*p==' ') p++;
  if (ApFold(*p)<'a') return FALSE;
  q=p;
  while (ApFold(*p)!=' ' || *p=='_') p++;
  n=p-q;
  if (n>=32 || *p!='[') return FALSE;
  MemCpy(name,q,n);
  name[n]=0;
  p++;
  count=ApNum(&p);
  if (count<1 || count>8 || *p++!=']') return FALSE;
  while (*p==' ') p++;
  if (*p++!='=') return FALSE;
  while (*p==' ') p++;
  if (*p++!='{') return FALSE;
  for (i=0;i<count;i++) {
    while (*p==' ') p++;
    q=p;
    if (*p=='-') p++;
    if (!ApDigit(*p)) return FALSE;
    while (ApDigit(*p)) p++;
    if (*p=='.' && !StrCmp(type,"F64")) {
      p++;
      if (!ApDigit(*p)) return FALSE;
      while (ApDigit(*p)) p++;
    }
    n=p-q;
    if (n>=32) return FALSE;
    MemCpy(literal[i],q,n);
    literal[i][n]=0;
    while (*p==' ') p++;
    if (i<count-1 && *p++!=',') return FALSE;
  }
  if (*p++!='}' || *p++!=';') return FALSE;
  end=p;
  " This build rejects the opening brace in a local array initializer.\n";
  "Failing line\n";
  ElijahPrintToken(start,end-start);
  "\nInside the function, declare the array first. Then assign each element.\n";
  "%s %s[%d];\n",type,name,count;
  for (i=0;i<count;i++) "%s[%d]=%s;\n",name,i,literal[i];
  return TRUE;
}

Bool ApTeach(ApLesson *lesson,U8 *line)
{
  U8 w[260],*type,*op;
  Bool array,guard,related;
  if (StrLen(line)>255) return FALSE;
  ApWords(w,line);
  type=ApType(w);
  if (ApLocalArray(line,type)) {
    MemSet(lesson,0,sizeof(ApLesson));
    return TRUE;
  }
  op=ApOperation(w);
  array=StrMatch(" array ",w) || StrMatch(" arrays ",w);
  guard=StrMatch(" empty ",w) || StrMatch(" zero length ",w) ||
        StrMatch(" no elements ",w);
  related=lesson->operation && (array || guard || StrMatch(" it ",w) ||
          StrMatch(" instead ",w) || StrMatch(" that function ",w) ||
          StrMatch(" count ",w) || StrMatch(" values ",w) || type);
  if (related && (StrMatch(" free ",w) || StrMatch(" owns ",w))) {
    " The caller owns values. If the caller allocated it, free it once after the last use.\n"
    "Never pass a local array to Free.\n";
    return TRUE;
  }
  if (related && StrMatch(" explain ",w)) {
    " The array starts at values[0]. values[i] reads element i.\n"
    "The loop visits indices 0 through count minus one, then returns the accumulated result.\n";
    return TRUE;
  }
  if (related && lesson->type && StrMatch(" bytes ",w) && !type) {
    " Pass the element count. Convert a byte size with bytes/sizeof(%s) only for whole elements.\n",
      lesson->type;
    return TRUE;
  }
  if (!related && (!array || !op)) return FALSE;
  if (StrMatch(" u64 ",w) || StrMatch(" string ",w) ||
      StrMatch(" float ",w) || StrMatch(" matrix ",w)) {
    " I can show a flat array of I8, I16, I32, I64, U8, U16, U32 or F64. Which do you use?\n";
    return TRUE;
  }
  if (related && !type && !op && !guard) return FALSE;
  if (type) lesson->type=type;
  if (op) lesson->operation=op;
  if (!lesson->type) {
    " What type of element does your array hold?\n";
    return TRUE;
  }
  if (guard) lesson->guard=TRUE;
  ApArrayCode(lesson);
  return TRUE;
}
#endif
