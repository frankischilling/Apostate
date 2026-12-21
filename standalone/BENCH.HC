// Keep the same seed, prefill and prompt as ElijahBench. Time with the TSC.
U0 ApMeasure(ElijahSess *s,I64 prefill)
{
  I64 i,t0,t1,t2,first;
  I32 tid;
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
    ElijahFeedToken(s,tid);
  }
  t2=GetTSC;
  if (t2<=t1 || first<t0 || freq<=0.0) {
    "Invalid clock sample.\n";
    return;
  }
  "prefill %d, first %d ticks, 50 tokens %d ticks\n",
    prefill,first-t0,t2-t1;
}

U0 ApBench()
{
  ElijahSess s;
  ElijahModel m;
  BpeTok *tok=CAlloc(sizeof(BpeTok));
  I64 i;
  Bool old=g_use_god_bits;
  if (!ApBpe("elijah_bpe.bin") ||
      ApId("elijah_sft_2048.bin",12077624)!=0x9BA5E0CB0028ADC6 ||
      BpeLoad(tok,"elijah_bpe.bin")<0 || ElijahLoad(&m,"elijah_sft_2048.bin")<0) {
    "Check the original Elijah files.\n";
    BpeFree(tok); Free(tok);
    return;
  }
  MemSet(&s,0,sizeof(ElijahSess));
  s.m=&m;
  s.tok=tok;
  ApStart;
  s.act=ElijahAllocInfer(&m,ELIJAH_SEQ,ElijahQ8KVAvailable);
  g_use_god_bits=FALSE;
  "Elijah 1.5M, %s, %s KV, %d CPUs, TSC %d Hz\n",
    LinearBackendName(g_lin_simd),ElijahKVName(s.act->fast_kv),
    g_lin_ncores,cnts.time_stamp_freq;
  for (i=0;i<4;i++) {
    ApMeasure(&s,0);
    ApMeasure(&s,1920);
  }
  g_use_god_bits=old;
  LinearStopMP;
  ElijahFreeInfer(s.act,m.layers);
  ElijahFreeModel(&m);
  BpeFree(tok); Free(tok);
}
