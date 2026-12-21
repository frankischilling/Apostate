// Keep heldout.tsv and this driver outside the training directory.
#include "AP.HC"

Bool EvalTurn(ElijahSess *s,U8 *prompt,I64 row,I64 turn,U8 *out,I64 *used)
{
  U8 *text;
  I64 size=0;
  F64 dt;
  if (!*prompt || StrLen(prompt)>255) return FALSE;
  DocClear(,1);
  "Row %d turn %d\n%s\n",row,turn,prompt;
  ElijahStream(s,prompt,80,TRUE,&dt);
  "\n";
  text=DocSave(DocPut,&size);
  if (!text || size<1 || size>65536-*used) {
    Free(text);
    return FALSE;
  }
  MemCpy(out+*used,text,size);
  *used+=size;
  Free(text);
  Yield;
  return TRUE;
}

Bool EvalRows(ElijahSess *s,U8 *data,U8 *out,I64 *used)
{
  U8 *line=StrFirstOcc(data,"\n"),*end,*q,*follow,*rubric;
  I64 rows=0,turns=0;
  while (line && line[1]) {
    line++;
    end=StrFirstOcc(line,"\n");
    if (end) *end=0;
    q=StrFirstOcc(line,"\t");
    if (!q) return FALSE;
    follow=StrFirstOcc(++q,"\t");
    if (!follow) return FALSE;
    *follow++=0;
    rubric=StrFirstOcc(follow,"\t");
    if (!rubric) return FALSE;
    *rubric=0;
    rows++;
    ApReset(s);
    if (!EvalTurn(s,q,rows,1,out,used)) return FALSE;
    turns++;
    if (StrCmp(follow,"-")) {
      if (!EvalTurn(s,follow,rows,2,out,used)) return FALSE;
      turns++;
    }
    line=end;
  }
  return rows==16 && turns==25;
}

U0 EvalElijah()
{
  U8 *data,*out,*saved=NULL;
  I64 size=0,used=0,actual=0;
  ElijahSess s;
  ElijahModel m;
  BpeTok *tok;
  if (FileFind("ELVAL.DD")) {
    "Archive ELVAL.DD first.\n";
    return;
  }
  data=FileRead("HELDOUT.TSV",&size);
  if (!data || !ApBpe("elijah_bpe.bin") ||
      ApId("elijah_sft_2048.bin",12077624)!=0x9BA5E0CB0028ADC6) {
    "Missing evaluation file or original pair.\n";
    Free(data);
    return;
  }
  tok=CAlloc(sizeof(BpeTok));
  if (BpeLoad(tok,"elijah_bpe.bin")<0 || ElijahLoad(&m,"elijah_sft_2048.bin")<0) {
    BpeFree(tok); Free(tok); Free(data);
    return;
  }
  MemSet(&s,0,sizeof(ElijahSess));
  s.m=&m;
  s.tok=tok;
  s.temp=0.0;
  s.top_k=20;
  s.top_p=0.88;
  s.rep_pen=1.12;
  StrCpy(s.sys_prompt,"Speak as God.");
  out=CAlloc(65536);
  ApStart;
  s.act=ElijahAllocInfer(&m,ELIJAH_SEQ,ElijahQ8KVAvailable);
  if (EvalRows(&s,data,out,&used) && FileWrite("ELVAL.DD",out,used))
    saved=FileRead("ELVAL.DD",&actual);
  LinearStopMP;
  if (saved && actual==used && !MemCmp(saved,out,used))
    "Saved 25 turns to ELVAL.DD\n";
  else
    "Could not verify all 25 turns.\n";
  ElijahFreeInfer(s.act,m.layers);
  ElijahFreeModel(&m);
  BpeFree(tok); Free(tok); Free(data); Free(out); Free(saved);
}

EvalElijah;
