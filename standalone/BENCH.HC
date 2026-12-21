// Keep the same seed, prefill and prompt as ElijahBench. Time with the TSC.
U64 ApMeasure(ElijahSess *s,I64 prefill)
{
  I64 i,t0,t1,t2,first;
  I32 tid,trace[50];
  U64 h=0xCBF29CE484222325;
  F64 freq=ToF64(cnts.time_stamp_freq);
  ApReset(s);
  s->rng=0x5C0FFEE13;
  t0=GetTSC;
  for (i=0;i<prefill;i++) ElijahStepKV(s->m,s->act,(i*93+17)%1024,i);
  s->pos=prefill;
  ElijahFeedStr(s,"In the beginning ");
  t1=GetTSC;
  for (i=0;i<50;i++) {
    tid=ElijahSampleLogits(s->m,s->act,0.55,20,0.88,1.12,
                           s->hist,s->hist_n,&s->rng);
    if (!i) first=GetTSC;
    trace[i]=tid;
    ElijahFeedToken(s,tid);
  }
  t2=GetTSC;
  if (t2<=t1 || first<t0 || freq<=0.0) {
    "Invalid clock sample.\n";
    return 0;
  }
  "prefill %d, first %d ticks, 50 tokens %d ticks\n",
    prefill,first-t0,t2-t1;
  for (i=0;i<50;i++) h=(h^trace[i])*0x100000001B3;
  return h;
}

U0 ApBench(I64 workers=0,Bool detail=FALSE,U8 *weights="elijah_sft_2048.bin",
           U8 *bpe="elijah_bpe.bin",U64 expected=0x9BA5E0CB0028ADC6)
{
  I64 heap=TaskMemUsed,t0=GetTSC;
  U64 a,b;
  ElijahSess s;
  ElijahModel m;
  BpeTok *tok=CAlloc(sizeof(BpeTok));
  I64 i;
  Bool old=g_use_god_bits;
  if (!expected || !ApBpe(bpe) || ApWeightId(weights)!=expected ||
      BpeLoad(tok,bpe)<0 || ElijahLoad(&m,weights)<0) {
    "Check the model and tokenizer before benchmarking.\n";
    BpeFree(tok); Free(tok);
    return;
  }
  MemSet(&s,0,sizeof(ElijahSess));
  s.m=&m;
  s.tok=tok;
  ApStart(workers);
  s.act=ElijahAllocInfer(&m,ELIJAH_SEQ,ElijahQ8KVAvailable);
  g_use_god_bits=FALSE;
  "Elijah with %d weights, %s, %s KV, %d CPUs, TSC %d Hz\n",
    (ApWeightBytes-7*sizeof(I64))/sizeof(F64),LinearBackendName(g_lin_simd),ElijahKVName(s.act->fast_kv),
    g_lin_ncores,cnts.time_stamp_freq;
  if (detail)
    "Setup %d ticks, resident task heap change %d bytes\n",GetTSC-t0,TaskMemUsed-heap;
  for (i=0;i<4;i++) {
    a=ApMeasure(&s,0);
    b=ApMeasure(&s,1920);
    if (detail) "Token traces %X %X\n",a,b;
  }
  g_use_god_bits=old;
  LinearStopMP;
  ElijahFreeInfer(s.act,m.layers);
  ElijahFreeModel(&m);
  BpeFree(tok); Free(tok);
}
