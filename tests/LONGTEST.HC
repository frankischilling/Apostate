#include "LONG.HC"
#include "AP.HC"

Bool LegacyStep(BpeTok *tok)
{
  ApSet s;
  I32 ids[4096];
  QAPair *rows;
  I64 size=0,i,n,count;
  U8 *text;
  Bool ok=FALSE;
  if (ApId("QNA.TXT",58091)!=0x558EE48891FF8ABF) return FALSE;
  MemSet(&s,0,sizeof(ApSet));
  text=FileRead("QNA.TXT",&size);
  if (!text) return FALSE;
  rows=MAlloc((size/4+8)*sizeof(QAPair));
  count=ParseQA(text,size,rows);
  s.rows=CAlloc(AP_FT_ROWS*sizeof(ApExample));
  for (i=0;i<count;i++) {
    if (rows[i].len>=4096) break;
    n=BpeEncode(tok,text+rows[i].off,rows[i].len,ids);
    if (!ApStoreExample(&s,ids,n)) break;
  }
  Free(rows);
  Free(text);
  if (s.count==337 && s.longest==108)
    ok=ApFit(&s,"LONG.BIN","MATCH.BIN",1,2,2,0.003)==152 &&
       ApCheckpoint("MATCH.BIN")==0x500B64375E7B15F0;
  ApReleaseSet(&s);
  return ok;
}

Bool CheckFrameBinding()
{
  I64 size=0,v=0;
  U8 *bytes;
  Bool ok=FALSE;
  if (FileFind("BAD.AP") || FileFind("SHORT.AP") ||
      !BindModel("FRAME.BIN","elijah_bpe.bin",TRUE)) return FALSE;
  bytes=FileRead("MODEL.AP",&size);
  if (bytes && size==40) {
    bytes[32]^=1;
    ok=FileWrite("BAD.AP",bytes,40) && FileWrite("SHORT.AP",bytes,32) &&
       !ApPairId("BAD.AP",,,&v) && v==0 &&
       !ApPairId("SHORT.AP",,,&v) && v==0 &&
       !ApPairId(,"MATCH.BIN",,&v) && v==0 &&
       ApPairId(,,,&v)==0x7842AFA6AD24031B && v==2;
  }
  Free(bytes);
  return ok;
}

U0 LongTest()
{
  BpeTok *tok;
  I64 total;
  if (FileFind("LONG.DD") || FileFind("MATCH.BIN") || FileFind("FRAME.BIN") ||
      !ApBpe("elijah_bpe.bin") || mp_cnt<4) {
    "Check the BPE, four CPUs and unused output files.\n";
    return;
  }
  DocClear(,1);
  tok=CAlloc(sizeof(BpeTok));
  if (BpeLoad(tok,"elijah_bpe.bin")>=0 && LegacyStep(tok))
    "Original one-step checkpoint matched.\n";
  else "Original step failed.\n";
  BpeFree(tok); Free(tok);
  total=ApFineTune("DIALOG.TSV","LONG.BIN","FRAME.BIN",1,4,4,0.003);
  if (total==1202 && ApCheckpoint("FRAME.BIN")!=ApCheckpoint("LONG.BIN") &&
      !ApFineTune("DIALOG.TSV","LONG.BIN","FRAME.BIN",1,4,4,0.003))
    "Long sample and overwrite checks passed.\n";
  else "Check target count and output.\n";
  if (total==1202 && CheckFrameBinding())
    "Rejected a changed checksum, a short manifest and the wrong weights.\n";
  else "Pair checks failed.\n";
  ApSave("LONG.DD");
}
LongTest;
