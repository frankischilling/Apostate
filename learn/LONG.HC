#ifndef AP_LONG_SFT
#define AP_LONG_SFT
#include "SFT.HC"
#include "BIND.HC"
#include "FRAMES.HC"

// Adapted from veriepicc's train/SFT.HC. Keep the same seeds, sample
// weighting, reduction order, Terry optimizer and cosine schedule.
ApSet *ap_batch_set=NULL;

U0 ApTrainBatch(SftWorkerArg *w)
{
  I64 j;
  U64 count=ap_batch_set->count,index;
  ApExample *row;
  ElijahZeroTrainModel(w->grad);
  w->loss_sum=0.0;
  w->count=w->toks_done=0;
  for (j=w->tid;j<w->batch;j+=w->num_threads) {
    index=XorShift64(&w->rng)%count;
    row=&ap_batch_set->rows[index];
    w->loss_sum+=ElijahTrainFwdBwd(w->model,w->grad,w->act,
                                    row->ids,row->ids+1,row->n-1,1,0);
    w->count++;
    w->toks_done+=row->n-1;
  }
}

U0 ApTrainWorker(I64 c)
{
  while (!g_sft_quit) {
    if (g_sft_go[c]) {
      if (g_sft_mode==1) ApTrainBatch(&g_sft_args[c]);
      else if (g_sft_mode==2) RunOptLayer(c-1,c-1);
      else if (g_sft_mode==3)
        ZeroAndAccumLayer(g_acc_dst,g_acc_srcs,g_acc_nsrcs,c-1,g_acc_scale);
      g_sft_go[c]=0;
    }
    PAUSE;
  }
}

Bool ApTrainStart(I64 cores)
{
  I64 c;
  g_sft_ncores=1;
  g_sft_quit=0;
  for (c=1;c<cores;c++) {
    g_sft_go[c]=0;
    g_sft_tasks[c]=Spawn(&ApTrainWorker,c,"ApTrain",c);
    if (!g_sft_tasks[c]) return FALSE;
    g_sft_ncores++;
  }
  return TRUE;
}

U0 ApReduce(ElijahTrainModel *grad,I64 cores)
{
  I64 i,n=MinI64(cores-1,ELIJAH_LAYERS);
  g_sft_mode=3;
  for (i=1;i<=n;i++) g_sft_go[i]=1;
  ZeroAndAccumHead(grad,g_acc_srcs,cores,g_acc_scale);
  for (i=n;i<ELIJAH_LAYERS;i++)
    ZeroAndAccumLayer(grad,g_acc_srcs,cores,i,g_acc_scale);
  for (i=1;i<=n;i++) while (g_sft_go[i]) PAUSE;
}

U64 ApCheckpoint(U8 *path)
{
  I64 size=0;
  U64 id=0;
  U8 *bytes=FileRead(path,&size);
  if (ApFiniteModel(bytes,size)) id=ApHash(bytes,size);
  Free(bytes);
  return id;
}

#include "RESUME.HC"

I64 ApFit(ApSet *s,U8 *input,U8 *output,I64 steps,I64 batch,I64 cores,F64 peak,
          ApRun *run=NULL)
{
  I64 c,i,step,draws,total=0,heap=0,t,used,first=0,stop=steps;
  F64 start,sec,loss,lr;
  ElijahTrainModel m,grad,mom;
  TerryOpt opt;
  SftWorkerArg *w;
  U64 id=0;
  Bool ok;
  if (ap_batch_set || !s->count || s->longest>AP_FT_LIMIT ||
      steps<1 || batch<1 || cores<1 || cores>batch || cores>mp_cnt ||
      cores>ELIJAH_MAX_CORES || peak<=0.0 || FileFind(output) || !ApCheckpoint(input)) {
    "Check the inputs, worker count and unused output path.\n";
    return 0;
  }
  if (ElijahLoadTrainModel(&m,input,ELIJAH_SEQ)<0) return 0;
  t=s->longest-1;
  ApSetOpt(&opt,steps,peak);
  if (run) stop=run->stop;
  if (run && run->previous) {
    if (ElijahLoadTrainModel(&mom,run->old_momentum,t)<0) {
      ElijahFreeTrainModel(&m);
      return 0;
    }
    first=opt.step_count=run->state.completed;
    total=run->state.targets;
    "Restored %d updates and %d targets.\n",first,total;
  } else ElijahAllocTrainModel(&mom,t);
  ElijahAllocTrainModel(&grad,t);
  opt.m=&mom;
  opt.ns_scratch=AllocF64(1024*1024);
  for (i=0;i<ELIJAH_LAYERS;i++) g_opt_scr[i]=AllocF64(1024*1024);
  for (i=0;i<cores;i++) {
    w=&g_sft_args[i];
    MemSet(w,0,sizeof(SftWorkerArg));
    w->tid=i;
    w->num_threads=cores;
    w->batch=batch;
    w->model=&m;
    w->grad=CAlloc(sizeof(ElijahTrainModel));
    ElijahAllocTrainModel(w->grad,t);
    w->act=ElijahAllocTrainAct(&m,t);
    w->rng=424242+i*999983;
    if (first) w->rng=run->state.rng[i];
    g_acc_srcs[i]=w->grad;
  }
  g_acc_dst=&grad;
  g_acc_nsrcs=cores;
  g_acc_scale=1.0/ToF64(batch);
  ap_batch_set=s;
  ok=ApTrainStart(cores);
  "Fine-tune %d samples, longest %d tokens, batch %d on %d CPUs.\n",
    s->count,s->longest,batch,cores;
  start=tS;
  for (step=first;ok && step<stop;step++) {
    g_sft_mode=1;
    for (c=1;c<cores;c++) g_sft_go[c]=1;
    ApTrainBatch(&g_sft_args[0]);
    for (c=1;c<cores;c++) while (g_sft_go[c]) PAUSE;
    ApReduce(&grad,cores);
    draws=0;
    loss=0.0;
    for (i=0;i<cores;i++) {
      loss+=g_sft_args[i].loss_sum;
      draws+=g_sft_args[i].count;
      total+=g_sft_args[i].toks_done;
    }
    if (draws!=batch) {
      ok=FALSE;
      break;
    }
    lr=CosineLr(step,steps,peak,peak*0.1,opt.warmup_steps);
    TerryStepSftMP(&opt,&m,&grad,lr,cores);
    used=TaskMemUsed;
    if (used>heap) heap=used;
    if (!(step%5) || step==stop-1) {
      sec=tS-start;
      "Step %d/%d, loss %.4f, %d targets, %.2fs, task heap high %d.\n",
        step,steps,loss/ToF64(batch),total,sec,heap;
    }
    Sleep(1);
  }
  SftStopPool;
  ap_batch_set=NULL;
  if (ok && !FileFind(output)) {
    ElijahSaveTrainModel(&m,output);
    id=ApCheckpoint(output);
    if (run && !ApSaveRun(run,&opt,id,total)) id=0;
  }
  for (i=0;i<cores;i++) {
    w=&g_sft_args[i];
    ElijahFreeTrainModel(w->grad);
    Free(w->grad);
    ElijahFreeTrainAct(w->act,m.layers);
    MemSet(w,0,sizeof(SftWorkerArg));
    g_acc_srcs[i]=NULL;
  }
  g_acc_dst=NULL;
  g_opt_ptr=NULL;
  g_opt_m=NULL;
  g_opt_g=NULL;
  for (i=0;i<ELIJAH_LAYERS;i++) {
    Free(g_opt_scr[i]);
    g_opt_scr[i]=NULL;
  }
  Free(opt.ns_scratch);
  ElijahFreeTrainModel(&mom);
  ElijahFreeTrainModel(&grad);
  ElijahFreeTrainModel(&m);
  if (!id) {
    "Training or checkpoint verification failed.\n";
    return 0;
  }
  "Saved %s, FNV64 %X.\n",output,id;
  return total;
}

I64 ApTrainFile(U8 *examples,U8 *input,U8 *output,I64 steps,I64 batch,
               I64 cores,F64 peak,U8 *bpe,ApRun *run)
{
  ApSet s;
  I64 size=0,line=0,total=0;
  U8 *data;
  BpeTok *tok;
  if (!ApBpe(bpe) || FileFind(output)) {
    "Check the BPE and use a new output path.\n";
    return 0;
  }
  MemSet(&s,0,sizeof(ApSet));
  tok=CAlloc(sizeof(BpeTok));
  data=FileRead(examples,&size);
  if (data && BpeLoad(tok,bpe)>=0 && ApReadTurns(&s,tok,data,size,&line)) {
    if (run && !ApRestore(run,ApCheckpoint(input),ApHash(data,size),steps,batch,cores,peak))
      "Check the run settings, inputs, completed step and saved files.\n";
    else {
      if (run && run->previous) input=run->old_weights;
      total=ApFit(&s,input,output,steps,batch,cores,peak,run);
    }
  } else "Rejected the dataset near line %d. No update ran.\n",line;
  Free(data);
  BpeFree(tok); Free(tok);
  ApReleaseSet(&s);
  return total;
}

I64 ApFineTune(U8 *examples,U8 *input,U8 *output,I64 steps,I64 batch,
               I64 cores,F64 peak,U8 *bpe="elijah_bpe.bin")
{
  return ApTrainFile(examples,input,output,steps,batch,cores,peak,bpe,NULL);
}

// Stop after this many updates across all segments of the same schedule.
I64 ApSegment(U8 *prefix,I64 stop,I64 steps,I64 batch,I64 cores,F64 peak,
              U8 *previous=NULL,U8 *examples="TRAIN.TSV",
              U8 *input="elijah_yarn.bin",U8 *bpe="elijah_bpe.bin")
{
  ApRun run;
  MemSet(&run,0,sizeof(ApRun));
  if (!ApRunNames(prefix,run.weights,run.momentum,run.record) ||
      FileFind(run.weights) || FileFind(run.momentum) || FileFind(run.record)) {
    "Choose a new name with one to eight letters or digits.\n";
    return 0;
  }
  run.stop=stop;
  run.previous=previous;
  return ApTrainFile(examples,input,run.weights,steps,batch,cores,peak,bpe,&run);
}
#endif
