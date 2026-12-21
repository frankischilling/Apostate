// Measure next-token recall on the training examples. Supply the same
// correct prefix to every path. No predictions enter the next prefix.
#include "AP.HC"
#include "BIND.HC"
#include "FRAMES.HC"
#include "TRAINMOD.HC"

I32 ApGreedy(ElijahSess *s,ElijahAct *act,F64 penalty)
{
  return ElijahSampleLogits(s->m,act,0.0,20,0.88,penalty,s->hist,s->hist_n,&s->rng);
}

Bool ApRecall(ApSet *data,ElijahModel *q,ElijahTrainModel *m)
{
  I64 i,t,j,n=0,who=0,responses=0,targets=0,correct[4],first[4],exact[4],errors[4];
  I32 *out=CAlloc(data->targets*8*sizeof(I32)),*record,tid;
  ElijahSess s;
  ElijahAct full;
  ApExample *ex;
  ElijahTrainAct *a=ElijahAllocTrainAct(m,data->longest);
  Bool ok;
  MemSet(&s,0,sizeof(ElijahSess));
  MemSet(correct,0,sizeof(correct));
  MemSet(first,0,sizeof(first));
  MemSet(exact,0,sizeof(exact));
  s.m=q;
  s.act=ElijahAllocInfer(q,ELIJAH_SEQ,ElijahQ8KVAvailable);
  "%s, %s KV, %d CPUs. %d conversations, %d targets.\n",
    LinearBackendName(g_lin_simd),ElijahKVName(s.act->fast_kv),g_lin_ncores,data->count,data->targets;
  for (i=0;i<data->count;i++) {
    ex=&data->rows[i];
    ApReset(&s);
    ElijahTrainFwdBwd(m,NULL,a,ex->ids,ex->ids+1,ex->n-1,0,0);
    for (t=0;t<ex->n-1;t++) {
      tid=ex->ids[t];
      if (tid==AP_ASK || tid==AP_SAY) who=tid;
      if (tid==AP_END) who=0;
      if (tid==AP_SAY) {
        MemSet(errors,0,sizeof(errors));
        responses++;
      }
      ElijahFeedToken(&s,tid);
      full.logits=a->logits+t*ELIJAH_VOCAB;
      record=out+8*n++;
      record[0]=i;
      record[1]=t;
      record[2]=who;
      record[3]=ex->ids[t+1];
      record[4]=ApGreedy(&s,&full,1.0);
      record[5]=ApGreedy(&s,&full,1.12);
      record[6]=ApGreedy(&s,s.act,1.0);
      record[7]=ApGreedy(&s,s.act,1.12);
      if (who==AP_SAY) {
        targets++;
        for (j=0;j<4;j++) {
          if (record[j+4]==record[3]) {
            correct[j]++;
            if (tid==AP_SAY) first[j]++;
          } else errors[j]++;
          if (record[3]==AP_END && !errors[j]) exact[j]++;
        }
      }
    }
    Yield;
  }
  "Reply tokens include the end marker. Each prefix uses the reference text.\n";
  "Paths 0-3 are F64, F64 with penalty, Q8, Q8 with penalty.\n";
  for (j=0;j<4;j++)
    "Path %d, tokens %d/%d, starts %d/%d, complete %d/%d.\n",j,
       correct[j],targets,first[j],responses,exact[j],responses;
  ok=n==data->targets && ApCopyPairFile("RECALL.BIN",out,n*8*sizeof(I32));
  Free(out);
  ElijahFreeInfer(s.act,q->layers);
  ElijahFreeTrainAct(a,m->layers);
  return ok;
}

U0 ApRecallTest(Bool wide=FALSE)
{
  I64 size=0,v,line;
  U64 id=ApPairId(,,,&v);
  U8 *raw,*path="TRAIN.TSV";
  I64 expected=13349;
  U64 key=0x969898779514AD4F;
  ElijahTrainModel m;
  ElijahModel q;
  BpeTok *tok;
  ApSet data;
  if (wide) {
    path="WIDE.TSV";
    expected=28800;
    key=0x43F4B809459FC0D4;
  }
  if (!id || v!=2 || mp_cnt<4 || FileFind("RECALL.DD") || FileFind("RECALL.BIN") ||
      ApId(path,expected)!=key) return;
  raw=FileRead("MODEL.BIN",&size);
  if (!ApFiniteModel(raw,size)) {
    Free(raw);
    return;
  }
  Free(raw);
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  "MODEL.AP v2, F64 weights %X, BPE 438C6D9DA6454555, training data %X.\n",id,key;
  MemSet(&data,0,sizeof(ApSet));
  raw=FileRead(path,&size);
  tok=CAlloc(sizeof(BpeTok));
  ApStart(4);
  if (BpeLoad(tok,"MODEL.BPE")>=0 && ApReadTurns(&data,tok,raw,size,&line) &&
      ElijahLoadTrainModel(&m,"MODEL.BIN",ELIJAH_SEQ)>=0) {
    if (ElijahLoad(&q,"MODEL.BIN")>=0) {
      if (ApRecall(&data,&q,&m)) "Verified RECALL.BIN.\n";
      ElijahFreeModel(&q);
    }
    ElijahFreeTrainModel(&m);
  }
  LinearStopMP;
  Free(raw);
  ApReleaseSet(&data);
  BpeFree(tok);
  Free(tok);
  ApSave("RECALL.DD");
}
#ifdef AP_WIDE_RECALL
ApRecallTest(TRUE);
#else
ApRecallTest;
#endif
