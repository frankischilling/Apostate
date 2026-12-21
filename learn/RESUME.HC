#ifndef AP_RESUME
#define AP_RESUME

// Keep the original F64 format for weights and Terry momentum. Write
// the short record last so an interrupted save cannot start a new run.
class ApTrainPlan
{
  U64 version,initial,bpe,data;
  I64 steps,batch,cores,warmup,iterations;
  F64 peak,beta,table_beta,decay,rms;
};

class ApState
{
  ApTrainPlan plan;
  I64 completed,targets;
  U64 weights,momentum,rng[ELIJAH_MAX_CORES],check;
};

class ApRun
{
  ApState state;
  I64 stop;
  U8 *previous;
  U8 weights[16],momentum[16],record[16],old_weights[16],old_momentum[16];
};

Bool ApRunNames(U8 *prefix,U8 *weights,U8 *momentum,U8 *record)
{
  I64 i;
  U8 c;
  if (!prefix || !*prefix || StrLen(prefix)>8) return FALSE;
  for (i=0;prefix[i];i++) {
    c=prefix[i];
    if (!(c>='A' && c<='Z') && !(c>='a' && c<='z') && !(c>='0' && c<='9'))
      return FALSE;
  }
  StrPrint(weights,"%s.BIN",prefix);
  StrPrint(momentum,"%s.MOM",prefix);
  StrPrint(record,"%s.RST",prefix);
  return TRUE;
}

U0 ApSetOpt(TerryOpt *opt,I64 steps,F64 peak)
{
  MemSet(opt,0,sizeof(TerryOpt));
  opt->lr=peak;
  opt->beta=0.95;
  opt->table_beta=0.95;
  opt->wd=0.01;
  opt->target_rms=0.2;
  opt->ns_steps=5;
  opt->warmup_steps=MaxI64(10,steps/10);
}

Bool ApRestore(ApRun *run,U64 initial,U64 data,I64 steps,I64 batch,I64 cores,F64 peak)
{
  ApTrainPlan *plan=&run->state.plan;
  TerryOpt opt;
  U8 path[16];
  ApState *saved;
  I64 size=0,i;
  Bool ok;
  if (!initial || !data || run->stop<1 || run->stop>steps ||
      cores<1 || cores>mp_cnt || cores>ELIJAH_MAX_CORES || batch<cores ||
      batch>1000000 || steps>1000000000 || !(peak>0.0 && peak<=1.0)) return FALSE;
  ApSetOpt(&opt,steps,peak);
  plan->version=0x01325446535041;
  plan->initial=initial;
  plan->bpe=0x438C6D9DA6454555;
  plan->data=data;
  plan->steps=steps;
  plan->batch=batch;
  plan->cores=cores;
  plan->warmup=opt.warmup_steps;
  plan->iterations=opt.ns_steps;
  plan->peak=opt.lr;
  plan->beta=opt.beta;
  plan->table_beta=opt.table_beta;
  plan->decay=opt.wd;
  plan->rms=opt.target_rms;
  if (!run->previous) return TRUE;
  if (!ApRunNames(run->previous,run->old_weights,run->old_momentum,path))
    return FALSE;
  saved=FileRead(path,&size);
  ok=saved && size==sizeof(ApState) && saved->check==ApHash(saved,size-8) &&
     !MemCmp(&saved->plan,plan,sizeof(ApTrainPlan)) &&
     saved->completed>0 && saved->completed<run->stop &&
     saved->targets>=batch*saved->completed &&
     saved->targets<=batch*saved->completed*(AP_FT_LIMIT-1) &&
     saved->weights && saved->momentum;
  for (i=0;ok && i<cores;i++) if (!saved->rng[i]) ok=FALSE;
  if (ok && ApCheckpoint(run->old_weights)==saved->weights &&
      ApCheckpoint(run->old_momentum)==saved->momentum)
    MemCpy(&run->state,saved,size);
  else ok=FALSE;
  Free(saved);
  return ok;
}

Bool ApSaveRun(ApRun *run,TerryOpt *opt,U64 weights,I64 targets)
{
  ApState *s=&run->state;
  I64 i;
  if (!weights || opt->step_count!=run->stop || FileFind(run->momentum) ||
      FileFind(run->record)) return FALSE;
  s->weights=weights;
  ElijahSaveTrainModel(opt->m,run->momentum);
  s->momentum=ApCheckpoint(run->momentum);
  if (!s->momentum) return FALSE;
  s->completed=opt->step_count;
  s->targets=targets;
  for (i=0;i<s->plan.cores;i++) s->rng[i]=g_sft_args[i].rng;
  s->check=ApHash(s,sizeof(ApState)-8);
  return ApCopyPairFile(run->record,s,sizeof(ApState));
}
#endif
