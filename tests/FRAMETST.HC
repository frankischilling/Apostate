#include "AP.HC"
#include "FRAMES.HC"

Bool RejectTurn(BpeTok *tok,U8 *bad)
{
  I64 line;
  ApSet s;
  MemSet(&s,0,sizeof(ApSet));
  if (ApReadTurns(&s,tok,bad,StrLen(bad),&line)) {
    ApReleaseSet(&s);
    return FALSE;
  }
  return !s.rows && !s.count;
}

Bool CheckTurns(ApSet *s,BpeTok *tok)
{
  I64 i,n,size=0,line,used=0;
  I32 *ids,*out,prompt[512];
  U8 *file=FileRead("DIALOG.TSV",&size),*decoded,*code;
  Bool ok=ApReadTurns(s,tok,file,size,&line);
  Free(file);
  if (!ok || s->count!=2 || s->longest<=128) {
    "Check the sample at line %d.\n",line;
    return FALSE;
  }
  "%d conversations, longest %d tokens, %d targets.\n",s->count,s->longest,s->targets;
  ids=s->rows[0].ids;
  n=s->rows[0].n;
  for (i=0;i<n && ids[i]!=AP_SAY;i++);
  if (i>=n-2 || ids[n-1]!=AP_END) return FALSE;
  if (ApFramePrompt(tok,"Reverse bytes in place and test it.",prompt,FALSE)!=i+1 ||
      MemCmp(prompt,ids,(i+1)*sizeof(I32))) return FALSE;
  "Initial prompt matches the training sequence.\n";
  decoded=MAlloc(AP_MSG_BYTES+1);
  code=FileRead("MULTI.HC",&size);
  ok=code && BpeDecode(tok,ids+i+1,n-i-2,decoded)==size && !MemCmp(decoded,code,size);
  if (ok) ok=FileWrite("DECODE.HC",decoded,size)!=0;
  Free(code);
  Free(decoded);
  if (!ok) return FALSE;
  "The decoded listing matches MULTI.HC.\n";
  ids=s->rows[1].ids;
  n=s->rows[1].n;
  for (i=0;i<n && ids[i]!=AP_END;i++);
  size=ApFramePrompt(tok,"Is this one conversation?",prompt,TRUE);
  if (size<1 || i+size>=n || MemCmp(prompt,ids+i,size*sizeof(I32))) return FALSE;
  "The follow-up prompt matches the training sequence.\n";
  out=MAlloc((s->targets+2*s->count)*sizeof(I32));
  for (i=0;i<s->count;i++) {
    n=s->rows[i].n;
    out[used++]=n;
    MemCpy(out+used,s->rows[i].ids,n*sizeof(I32));
    used+=n;
  }
  ok=FileWrite("FRAMES.BIN",out,used*sizeof(I32))!=0;
  Free(out);
  return ok;
}

Bool CheckBadTurns(BpeTok *tok)
{
  U8 bad[600];
  StrCpy(bad,"U\tq\nA\t");
  MemSet(bad+6,'~',513);
  bad[519]=0;
  if (!RejectTurn(tok,bad)) return FALSE;
  StrCpy(bad,"U\tq\nA\treply");
  bad[7]=AP_END;
  if (!RejectTurn(tok,bad)) return FALSE;
  if (!RejectTurn(tok,"A\tanswer") || !RejectTurn(tok,"U\tquestion") ||
      !RejectTurn(tok,"U\tq\nA\ta\n\nU\tq\nA\ta") ||
      !RejectTurn(tok,"U\tq\nA\ta\n\n+\torphan") ||
      !RejectTurn(tok,"U\tq\nU\tq") || !RejectTurn(tok,"U\t\nA\ta"))
    return FALSE;
  return TRUE;
}

U0 FrameTest()
{
  ApSet s;
  BpeTok *tok;
  if (FileFind("FRAMES.DD") || FileFind("FRAMES.BIN") || FileFind("DECODE.HC") ||
      !ApBpe("elijah_bpe.bin")) {
    "Check the BPE and use a fresh folder.\n";
    return;
  }
  DocClear(,1);
  MemSet(&s,0,sizeof(ApSet));
  tok=CAlloc(sizeof(BpeTok));
  if (BpeLoad(tok,"elijah_bpe.bin")>=0 && CheckTurns(&s,tok) && CheckBadTurns(tok))
    "Passed the round trip and eight rejection checks.\n";
  else "Frame check failed.\n";
  ApReleaseSet(&s);
  BpeFree(tok);
  Free(tok);
  ApSave("FRAMES.DD");
}
FrameTest;
