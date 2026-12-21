#include "SFT.HC"
#include "AP.HC"

// Replay only the original sample choices. Do not touch the trained model.
Bool CountTargets(BpeTok *tok,U8 *text,I64 size)
{
  QAPair *rows=MAlloc((size/4+8)*sizeof(QAPair));
  I32 ids[4096];
  I64 count=ParseQA(text,size,rows),i,j,t,n,total=0,draws=0,longest=0;
  U64 rng[15],samples=count;
  if (count!=337) {
    Free(rows);
    return FALSE;
  }
  for (i=0;i<count;i++) {
    if (rows[i].len>=4096) {
      Free(rows);
      return FALSE;
    }
    n=BpeEncode(tok,text+rows[i].off,rows[i].len,ids);
    if (n<2 || n>SFT_MAX_T) {
      Free(rows);
      return FALSE;
    }
    if (n>longest) longest=n;
    rows[i].len=n-1;
  }
  "Encoded %d pairs, longest %d tokens.\n",count,longest;
  for (i=0;i<15;i++) rng[i]=424242+i*999983;
  for (t=0;t<150;t++) {
    for (i=0;i<15;i++)
      for (j=i;j<30;j+=15) {
        n=XorShift64(&rng[i])%samples;
        total+=rows[n].len;
        draws++;
      }
    if (!(t%5) || t==149)
      "After step %d, %d draws, %d targets.\n",t,draws,total;
    Yield;
  }
  Free(rows);
  return draws==4500 && total==345532;
}

U0 TargetTest()
{
  I64 size=0;
  U8 *text;
  BpeTok *tok;
  if (FileFind("TARGETS.DD") || !ApBpe("elijah_bpe.bin") ||
      ApId("QNA.TXT",58091)!=0x558EE48891FF8ABF) {
    "Check the original BPE, QNA.TXT and output path.\n";
    return;
  }
  DocClear(,1);
  tok=CAlloc(sizeof(BpeTok));
  text=FileRead("QNA.TXT",&size);
  if (text && BpeLoad(tok,"elijah_bpe.bin")>=0 && CountTargets(tok,text,size))
    "Native replay matches the independent count.\n";
  else "Check the sample stream.\n";
  BpeFree(tok);
  Free(tok);
  Free(text);
  ApSave("TARGETS.DD");
}
TargetTest;
