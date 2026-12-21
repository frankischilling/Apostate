// Run in a disposable guest. A sibling task holds the Escape bitmap bit
// while the chat loop is busy. This measures polling and worker cleanup.
#include "AP.HC"

class ApStopProbe
{
  ElijahSess *session;
  I64 target,at,pressed;
  Bool returned,done;
};

U0 ApHoldEscape(ApStopProbe *probe)
{
  while (!probe->returned && probe->session->pos<probe->target) Yield;
  if (!probe->returned) {
    probe->at=probe->session->pos;
    probe->pressed=GetTSC;
    LBts(kbd.down_bitmap,SC_ESC);
    while (!probe->returned) Yield;
    LBtr(kbd.down_bitmap,SC_ESC);
  }
  probe->done=TRUE;
}

Bool ApStopCase(ElijahSess *s,I64 prefill,I64 when)
{
  ApStopProbe probe;
  I64 i,prompt,count,stopped_at,finished;
  I32 ids[128];
  U8 *question="What is love?",*header="System: Speak as God.\n";
  U8 *first="User: What is love?\nGod:",*next="<|end|>\nUser: What is love?\nGod:";
  ApReset(s);
  ApStart(4);
  for (i=0;i<prefill;i++) ElijahStepKV(s->m,s->act,(i*93+17)%1024,i);
  s->pos=prefill;
  if (prefill) prompt=BpeEncode(s->tok,next,StrLen(next),ids);
  else prompt=BpeEncode(s->tok,header,StrLen(header),ids)+
              BpeEncode(s->tok,first,StrLen(first),ids);
  MemSet(&probe,0,sizeof(probe));
  probe.session=s;
  probe.target=prefill+when;
  if (when<0) probe.target=prefill+prompt+2;
  "Prefill %d, target %d, prompt ends %d\n",prefill,probe.target,prefill+prompt;
  if (!Spawn(&ApHoldEscape,&probe,"Escape probe")) {
    LinearStopMP;
    return FALSE;
  }
  count=ApReply(s,question);
  stopped_at=GetTSC;
  probe.returned=TRUE;
  LinearStopMP;
  finished=GetTSC;
  while (!probe.done) Yield;
  "Escape at %d, position %d, generated %d, history %d\n",probe.at,s->pos,count,s->hist_n;
  "%d ticks to stop, %d through worker shutdown\n",stopped_at-probe.pressed,finished-probe.pressed;
  if (!probe.pressed || !ApPoolIdle || Bt(kbd.down_bitmap,SC_ESC) ||
      probe.at<probe.target || stopped_at<probe.pressed || (when==0 && probe.at!=prefill)) return FALSE;
  if (when>=0) return !count && !s->pos && !s->hist_n;
  return count>=2 && count<s->max_toks && s->pos==prefill+prompt+count;
}

U0 ApStopTest()
{
  ElijahSess s;
  ElijahModel m;
  BpeTok tok;
  I64 ticks,kernel_size=0;
  U8 *kernel;
  F64 t0;
  Bool passed;
  if (mp_cnt<4 || FileFind("STOP.DD") || Bt(kbd.down_bitmap,SC_ESC) ||
      ApId("elijah_sft_2048.bin",12077624)!=0x9BA5E0CB0028ADC6 || !ApBpe("elijah_bpe.bin")) return;
  MemSet(&tok,0,sizeof(tok));
  if (BpeLoad(&tok,"elijah_bpe.bin")<0 || ElijahLoad(&m,"elijah_sft_2048.bin")<0) {
    BpeFree(&tok);
    return;
  }
  MemSet(&s,0,sizeof(s));
  s.m=&m;
  s.tok=&tok;
  s.rng=0x5C0FFEE13;
  s.rep_pen=1.12;
  s.max_toks=80;
  ApStart(4);
  s.act=ElijahAllocInfer(&m,ELIJAH_SEQ,ElijahQ8KVAvailable);
  WinFocus(Fs);
  DocClear(,1);
  "Escape test, F64 weights 9BA5E0CB0028ADC6, BPE 438C6D9DA6454555\n";
  kernel=FileRead("::/Kernel.BIN.C",&kernel_size);
  "Kernel %X, %s, %s KV, %d CPUs\n",ApBytes(kernel,kernel_size),
    LinearBackendName(g_lin_simd),ElijahKVName(s.act->fast_kv),g_lin_ncores;
  Free(kernel);
  LinearStopMP;
  t0=tS;
  ticks=GetTSC;
  Sleep(750);
  "Before %d ticks in %.6f seconds\n",GetTSC-ticks,tS-t0;
  passed=ApStopCase(&s,0,0) && ApStopCase(&s,0,-1) &&
         ApStopCase(&s,1920,1) && ApStopCase(&s,1920,-1);
  if (passed) {
    ApStart(4);
    s.max_toks=8;
    "Follow-up after Escape\n";
    passed=ApReply(&s,"Tell me more.")>0;
    LinearStopMP;
  }
  t0=tS;
  ticks=GetTSC;
  Sleep(750);
  "\nAfter %d ticks in %.6f seconds\n",GetTSC-ticks,tS-t0;
  if (passed && ApPoolIdle) {
    "Passed four stops and a follow-up. Workers stopped.\n";
    ApSave("STOP.DD");
  } else "Escape check failed.\n";
  ElijahFreeInfer(s.act,m.layers);
  ElijahFreeModel(&m);
  BpeFree(&tok);
}
ApStopTest;
