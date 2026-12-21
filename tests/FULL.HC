// Quality check for the framed model. Recompute each prefix through
// veriepicc's F64 trainer. This deliberately does not measure chat speed.
#include "AP.HC"
#include "TRAINMOD.HC"
#include "BIND.HC"

Bool ApFullReply(ElijahTrainModel *model,ElijahTrainAct *act,ElijahSess *s,
                 I32 *ids,U8 *question)
{
  I64 i,j,n;
  I32 id;
  ElijahAct sample;
  ElijahModel shape;
  shape.vocab=ELIJAH_VOCAB;
  if (s->pos+258+80>1024) return FALSE;
  n=ApFramePrompt(s->tok,question,ids+s->pos,s->pos!=0);
  if (n<1) return FALSE;
  for (j=0;j<n;j++) ElijahPushHist(s,ids[s->pos++]);
  "Question %s\nReply ",question;
  for (i=0;i<80;i++) {
    // Forward-only mode. The loss computed against dummy targets is ignored.
    ElijahTrainFwdBwd(model,NULL,act,ids,ids,s->pos,0,0);
    sample.logits=act->logits+(s->pos-1)*ELIJAH_VOCAB;
    id=ElijahSampleLogits(&shape,&sample,0.0,20,0.88,1.12,s->hist,s->hist_n,&s->rng);
    if (id==AP_END || id==AP_ASK || id==AP_SAY) break;
    for (j=0;j<s->tok->tok_len[id];j++) ApPrintByte(s->tok->tok_str[id][j]);
    ids[s->pos++]=id;
    ElijahPushHist(s,id);
    Yield;
  }
  "\n";
  return TRUE;
}

U0 ApFullTest()
{
  ElijahTrainModel m;
  ElijahTrainAct *act;
  ElijahSess s;
  I32 *ids;
  I64 bytes=0,v,rows=0,turns=0;
  U64 id=ApPairId(,,,&v);
  U8 *data,*row,*ask,*next,*end,*follow;
  if (!id || v!=2 || FileFind("FULL.DD") ||
      ApId("HELDOUT.TSV",2008)!=0xBB7820AE9EDCA4BF) return;
  data=FileRead("MODEL.BIN",&bytes);
  if (!ApFiniteModel(data,bytes)) {
    Free(data);
    return;
  }
  Free(data);
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  "F64 weights %X, BPE 438C6D9DA6454555, v2, greedy, repeat penalty 1.12.\n",id;
  MemSet(&s,0,sizeof(ElijahSess));
  s.tok=CAlloc(sizeof(BpeTok));
  if (BpeLoad(s.tok,"MODEL.BPE")>=0 && ElijahLoadTrainModel(&m,"MODEL.BIN",ELIJAH_SEQ)>=0) {
    ids=MAlloc(1024*sizeof(I32));
    act=ElijahAllocTrainAct(&m,1024);
    data=FileRead("HELDOUT.TSV");
    row=NULL;
    if (data) row=StrFirstOcc(data,"\n");
    while (row && row[1]) {
      row++;
      next=StrFirstOcc(row,"\n");
      if (next) *next=0;
      ask=StrFirstOcc(row,"\t");
      if (!ask) break;
      follow=StrFirstOcc(++ask,"\t");
      if (!follow) break;
      *follow++=0;
      end=StrFirstOcc(follow,"\t");
      if (!end) break;
      *end=0;
      ApReset(&s);
      rows++;
      "Row %d\n",rows;
      if (!ApFullReply(&m,act,&s,ids,ask)) break;
      turns++;
      if (StrCmp(follow,"-")) {
        if (!ApFullReply(&m,act,&s,ids,follow)) break;
        turns++;
      }
      row=next;
    }
    Free(data);
    ElijahFreeTrainAct(act,m.layers);
    Free(ids);
    ElijahFreeTrainModel(&m);
  }
  BpeFree(s.tok);
  Free(s.tok);
  "Finished %d rows and %d turns.\n",rows,turns;
  if (rows==16 && turns==25) ApSave("FULL.DD");
}
ApFullTest;
