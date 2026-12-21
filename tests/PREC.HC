// Compare the F64 teacher and Q8 chat logits at identical prefix lengths.
// TRAINMOD.HC writes logits in forward-only mode. No gradient step runs.
#include "AP.HC"
#include "TRAINMOD.HC"
#include "BIND.HC"

class ApDrift
{
  I64 tokens,agree,turns,last;
  F64 sum,largest;
};

I64 ApWinner(F64 *logits)
{
  I64 k,best=0;
  for (k=1;k<ELIJAH_VOCAB;k++)
    if (logits[k]>logits[best]) best=k;
  return best;
}

Bool ApDriftTest(ApDrift *d,ElijahTrainModel *m,ElijahModel *q,BpeTok *tok,
                 U8 *data,I64 version)
{
  I64 i,j,n,t,hits,teacher,chat,rows=0;
  I32 ids[512];
  U8 *row=StrFirstOcc(data,"\n"),*ask,*end,*next,buf[512];
  F64 *f,*b,delta;
  ElijahTrainAct *a=ElijahAllocTrainAct(m,512);
  ElijahAct *act=ElijahAllocInfer(q,ELIJAH_SEQ,ElijahQ8KVAvailable);
  "Checking %s, %s KV on %d CPUs.\n",
    LinearBackendName(g_lin_simd),ElijahKVName(act->fast_kv),g_lin_ncores;
  while (row && row[1]) {
    row++;
    next=StrFirstOcc(row,"\n");
    if (next) *next=0;
    ask=StrFirstOcc(row,"\t");
    if (!ask) break;
    end=StrFirstOcc(++ask,"\t");
    if (!end) break;
    *end=0;
    if (StrLen(ask)>255) break;
    if (version==2) n=ApFramePrompt(tok,ask,ids,FALSE);
    else {
      StrCpy(buf,"System: Speak as God.\n");
      i=BpeEncode(tok,buf,StrLen(buf),ids);
      StrPrint(buf,"User: %s\nGod:",ask);
      n=i+BpeEncode(tok,buf,StrLen(buf),ids+i);
    }
    if (n<1 || n>512) break;
    // The loss is unused. Supplying valid target IDs keeps its reads in bounds.
    ElijahTrainFwdBwd(m,NULL,a,ids,ids,n,0,0);
    hits=0;
    for (t=0;t<n;t++) {
      ElijahStepKV(q,act,ids[t],t);
      f=a->logits+t*ELIJAH_VOCAB;
      b=act->logits;
      teacher=ApWinner(f);
      chat=ApWinner(b);
      if (teacher==chat) hits++;
      for (j=0;j<ELIJAH_VOCAB;j++) {
        delta=Abs(f[j]-b[j]);
        d->sum+=delta;
        if (delta>d->largest) d->largest=delta;
      }
    }
    rows++;
    d->tokens+=n;
    d->agree+=hits;
    d->turns++;
    if (teacher==chat) d->last++;
    "Row %d, matched %d of %d prefixes, first reply IDs %d and %d.\n",
      rows,hits,n,teacher,chat;
    row=next;
    Yield;
  }
  ElijahFreeInfer(act,q->layers);
  ElijahFreeTrainAct(a,m->layers);
  return rows==16;
}

U0 ApPrecision()
{
  ApDrift d;
  ElijahTrainModel full;
  ElijahModel q;
  BpeTok *tok;
  U8 *data;
  I64 v,bytes=0;
  U64 id=ApPairId(,,,&v);
  if (!id || FileFind("PREC.DD") || ApCpuLimit<4 ||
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
  MemSet(&d,0,sizeof(ApDrift));
  tok=CAlloc(sizeof(BpeTok));
  ApStart(4);
  "MODEL.AP v%d, F64 weights %X, BPE 438C6D9DA6454555, context 2048.\n",v,id;
  if (BpeLoad(tok,"MODEL.BPE")>=0 && ElijahLoadTrainModel(&full,"MODEL.BIN",ELIJAH_SEQ)>=0) {
    if (ElijahLoad(&q,"MODEL.BIN")>=0) {
      data=FileRead("HELDOUT.TSV");
      if (data && ApDriftTest(&d,&full,&q,tok,data,v))
        "Top ID agreed at %d of %d prefixes and %d of %d prompt ends. Mean absolute logit error %.6f, max %.6f.\n",
          d.agree,d.tokens,d.last,d.turns,d.sum/ToF64(d.tokens*ELIJAH_VOCAB),d.largest;
      Free(data);
      ElijahFreeModel(&q);
    }
    ElijahFreeTrainModel(&full);
  }
  LinearStopMP;
  BpeFree(tok);
  Free(tok);
  ApSave("PREC.DD");
}
ApPrecision;
