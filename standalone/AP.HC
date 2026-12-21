#include "BASE.HC"
#include "PAIR.HC"
#include "TURN.HC"

U0 ApSave(U8 *path)
{
  I64 size=0,actual=0;
  U8 *log=DocSave(DocPut,&size),*copy=NULL;
  if (log && size>0 && !FileFind(path) && FileWrite(path,log,size))
    copy=FileRead(path,&actual);
  if (copy && actual==size && !MemCmp(log,copy,size))
    "Saved %s\n",path;
  else
    "Could not verify %s\n",path;
  Free(copy); Free(log);
}

U0 ApReset(ElijahSess *s)
{
  s->pos=0;
  s->hist_n=0;
  s->turn_ended=FALSE;
}

Bool ApEscape()
{
  Yield;
  return Fs==sys_focus_task && Bt(kbd.down_bitmap,SC_ESC);
}

#include "SCRIPT.HC"
#include "SOURCE.HC"
#include "RUNTIME.HC"
#include "LESSON.HC"
#include "TIME.HC"
#include "COUNT.HC"
#include "FACTS.HC"
#include "ORDER.HC"

// A byte model can emit terminal controls. Show them as printable text.
U0 ApPrintByte(U8 ch)
{
  U8 *hex="0123456789ABCDEF";
  if (ch==36) DocPrint(NULL,"%c%c",36,36);
  else if (ch=='\n' || ch=='\t' || (ch>=32 && ch<=126)) "%c",ch;
  else "\\x%c%c",hex[ch>>4],hex[ch&15];
}

// Keep a partial delimiter private until it either matches or becomes text.
I64 ApReply(ElijahSess *s,U8 *question,Bool framed=FALSE)
{
  I32 ids[512],tid,hist[64];
  U8 prompt[512],hold[8],*token,*part,*opening="System: Speak as God.\n";
  I64 n,i,j,k,keep,hist_n,generated=0,used=0,stop=0;
  Bool stopped=FALSE;
  if (framed) {
    n=ApFramePrompt(s->tok,question,ids,s->pos!=0);
    if (n<0) {
      " Please use plain text for this checkpoint.\n";
      return 0;
    }
    if (s->pos+n+s->max_toks>=ELIJAH_SEQ) {
      ApReset(s);
      n=ApFramePrompt(s->tok,question,ids,FALSE);
      "[Context full. Starting over.]\n";
    }
  } else if (s->pos) {
    StrPrint(prompt,"<|end|>\nUser: %s\nGod:",question);
    n=BpeEncode(s->tok,prompt,StrLen(prompt),ids);
    if (s->pos+n+s->max_toks>=ELIJAH_SEQ) {
      ApReset(s);
      "[Context full. Starting over.]\n";
    }
  }
  if (!framed && !s->pos) {
    n=BpeEncode(s->tok,opening,StrLen(opening),ids);
    StrPrint(prompt,"User: %s\nGod:",question);
    n+=BpeEncode(s->tok,prompt,StrLen(prompt),ids+n);
  }
  for (i=0;i<n;i++) {
    if (!(i&7) && ApEscape) {
      ApReset(s);
      "[Stopped during the prompt. Context cleared.]\n";
      return 0;
    }
    ElijahFeedToken(s,ids[i]);
  }
  hist_n=s->hist_n;
  MemCpy(hist,s->hist,sizeof(hist));
  while (generated<s->max_toks) {
    if (ApEscape) {
      if (!generated) {
        ApReset(s);
        "[Stopped during the prompt. Context cleared.]\n";
        return 0;
      }
      stopped=TRUE;
      break;
    }
    tid=ElijahSampleLogits(s->m,s->act,s->temp,s->top_k,s->top_p,s->rep_pen,
                          s->hist,s->hist_n,&s->rng);
    token=s->tok->tok_str[tid];
    if (framed) {
      if (tid==AP_END || tid==AP_ASK || tid==AP_SAY) return generated;
      for (j=0;j<s->tok->tok_len[tid];j++) ApPrintByte(token[j]);
    } else for (j=0;j<s->tok->tok_len[tid];j++) {
      hold[used++]=token[j];
      while (used && !(stop=ElijahStopPrefix(hold,used))) {
        ApPrintByte(hold[0]);
        for (k=1;k<used;k++) hold[k-1]=hold[k];
        used--;
      }
      if (stop>0) {
        // Remove any cached bytes from the delimiter. Keep the visible prefix.
        keep=j+1-used;
        while (keep<0 && generated>0) {
          tid=ids[--generated];
          keep+=s->tok->tok_len[tid];
          s->pos--;
        }
        s->hist_n=hist_n;
        MemCpy(s->hist,hist,sizeof(hist));
        for (i=0;i<generated;i++) ElijahPushHist(s,ids[i]);
        if (keep>0) {
          part=CAlloc(keep+1);
          MemCpy(part,s->tok->tok_str[tid],keep);
          ElijahFeedStr(s,part);
          Free(part);
          generated++;
        }
        return generated;
      }
    }
    ElijahFeedToken(s,tid);
    ids[generated++]=tid;
  }
  for (j=0;j<used;j++) ApPrintByte(hold[j]);
  if (stopped) "\n[Stopped]\n";
  return generated;
}

Bool ApPoolIdle()
{
  I64 i;
  if (g_lin_active || g_lin_ncores!=1 || g_lin_cr4!=-1) return FALSE;
  for (i=1;i<ELIJAH_MAX_CORES;i++)
    if (g_lin_tasks[i] || g_lin_go[i*ELIJAH_GO_STRIDE]) return FALSE;
  return TRUE;
}

U0 ApCpuCommand(ElijahSess *s,U8 *line,I64 *limit,I64 last)
{
  I64 n;
  U8 *p;
  if (!StrCmp(line,"/cpus")) {
    "CPU limit %d of %d. Last model reply used %d.\n",*limit,ApCpuLimit,last;
    if (ApPoolIdle) "Workers stopped.\n";
    else "Check active workers.\n";
    return;
  }
  p=line+6;
  if (!StrCmp(p,"all")) n=ApCpuLimit;
  else {
    n=ApNum(&p);
    if (*p || n<1 || n>ApCpuLimit) {
      "Use /cpus 1 through /cpus %d or /cpus all.\n",ApCpuLimit;
      return;
    }
  }
  if (n!=*limit) {
    *limit=n;
    ApReset(s);
    "Model context cleared.\n";
  }
  "CPU limit %d.\n",n;
}

U0 ApChat(U8 *weights="elijah_sft_2048.bin",U8 *bpe="elijah_bpe.bin",
          U64 expected=0x9BA5E0CB0028ADC6,Bool lookup=TRUE,I64 workers=0,Bool framed=FALSE)
{
  ElijahSess s;
  ApBible bible;
  ApLibrary library;
  ApLesson lesson;
  ApPlan plan;
  ApCount amount;
  ApFacts facts;
  ApOrder order;
  BpeTok *tok;
  ElijahModel *m;
  U8 line[256];
  I64 start=GetTSC,n,limit=ApCpuLimit,last=0,runtime_topic=0;
  Bool counted;
  U64 id=ApWeightId(weights);
  if (!id || id!=expected || !ApBpe(bpe)) {
    "Check the model and tokenizer. This pair does not match.\n";
    return;
  }
  tok=CAlloc(sizeof(BpeTok));
  m=CAlloc(sizeof(ElijahModel));
  if (BpeLoad(tok,bpe)<0 || ElijahLoad(m,weights)<0) {
    "Could not load %s and %s.\n",weights,bpe;
    BpeFree(tok); Free(tok); Free(m);
    return;
  }
  MemSet(&s,0,sizeof(ElijahSess));
  MemSet(&bible,0,sizeof(ApBible));
  MemSet(&library,0,sizeof(ApLibrary));
  MemSet(&lesson,0,sizeof(ApLesson));
  MemSet(&plan,0,sizeof(ApPlan));
  MemSet(&amount,0,sizeof(ApCount));
  MemSet(&facts,0,sizeof(ApFacts));
  MemSet(&order,0,sizeof(ApOrder));
  ApForgetPassage(&bible);
  s.m=m;
  s.tok=tok;
  s.temp=0.55;
  s.top_k=20;
  s.top_p=0.88;
  s.rep_pen=1.12;
  s.max_toks=80;
  s.rng=GetTSC()^0x9E3779B97F4A7C15;
  if (workers>0) limit=ClampI64(workers,1,ApCpuLimit);
  ApStart(limit);
  s.act=ElijahAllocInfer(m,ELIJAH_SEQ,ElijahQ8KVAvailable);
  "$$GREEN$$Apostate$$FG$$ | %s | %s | %s KV | %d CPUs\n",
    weights,LinearBackendName(g_lin_simd),ElijahKVName(s.act->fast_kv),g_lin_ncores;
  if (cnts.time_stamp_freq>0)
    "Load %.3fs\n",ToF64(GetTSC-start)/ToF64(cnts.time_stamp_freq);
  LinearStopMP;
  "I am the local oracle. Ask, and I shall answer.\n";
  if (framed) "Framed checkpoint %X. ",id;
  else if (id==0x9BA5E0CB0028ADC6) "Elijah baseline. ";
  else "Checkpoint %X. ",id;
  "Check my words against the source. /help\n";
  if (lookup) "Ask for a KJV passage by reference or phrase.\n";
  while (TRUE) {
    "$$GREEN$$You>$$FG$$ ";
    GetS(line,sizeof(line));
    if (!StrCmp(line,"/quit")) break;
    if (!StrCmp(line,"/help")) {
      "Hold Esc to stop the prompt or reply. /reset forgets this conversation.\n"
      "/temp 0 for greedy answers. /len 8 for eight tokens.\n"
      "/cpus for status. /cpus 2 or /cpus all changes the limit and clears model context.\n"
      "/stats shows context use. /quit returns to HolyC.\n";
      if (lookup) "Try My boat is Swift. Then ask What is my boat? /reset clears these notes.\n";
      if (lookup) "Ask for CPU load to see the desktop estimate for each processor.\n";
      if (lookup) "/sources lists the installed index. Try find WebCamWindow.\n";
      if (lookup) "Try Psalm 23 or Find KJV \"Jesus wept\". Say next for more.\n";
    } else if (!StrCmp(line,"/cpus") || !StrNCmp(line,"/cpus ",6)) {
      ApCpuCommand(&s,line,&limit,last);
    } else if (lookup && !StrCmp(line,"/sources")) {
      if (ApLibOpen(&library))
        "Kernel FNV64 %X, %d source files, %d declarations. Skipped %d files.\n",
          library.kernel,library.files,library.symbols,library.skipped;
      else "I cannot read the installed sources.\n";
    } else if (!StrCmp(line,"/reset")) {
      ApReset(&s);
      ApClearHelp(&library);
      runtime_topic=0;
      MemSet(&lesson,0,sizeof(ApLesson));
      MemSet(&plan,0,sizeof(ApPlan));
      MemSet(&amount,0,sizeof(ApCount));
      MemSet(&facts,0,sizeof(ApFacts));
      MemSet(&order,0,sizeof(ApOrder));
      ApForgetPassage(&bible);
      "Context cleared.\n";
    } else if (!StrCmp(line,"/stats")) {
      "Context %d/%d, generated %d\n",s.pos,ELIJAH_SEQ,s.total_toks;
    } else if (!StrNCmp(line,"/len ",5)) {
      s.max_toks=ClampI64(Str2I64(line+5),1,512);
      "Limit %d\n",s.max_toks;
    } else if (!StrNCmp(line,"/temp ",6)) {
      s.temp=Clamp(Str2F64(line+6),0.0,5.0);
      "Temperature %.2f\n",s.temp;
    } else if (*line=='/') {
      "Unknown command. Try /help.\n";
    } else if (*line) {
      counted=FALSE;
      "$PURPLE$Apostate>$FG$";
      if (lookup && ApRuntimeTalk(&library,&runtime_topic,line)) {
        facts.recent=FALSE;
        MemSet(&lesson,0,sizeof(ApLesson));
        MemSet(&plan,0,sizeof(ApPlan));
        MemSet(&order,0,sizeof(ApOrder));
        ApForgetPassage(&bible);
        ApClearHelp(&library);
      } else if (lookup && ApOrderChat(&order,line)) {
        facts.recent=FALSE;
        MemSet(&lesson,0,sizeof(ApLesson));
        MemSet(&plan,0,sizeof(ApPlan));
        ApForgetPassage(&bible);
        ApClearHelp(&library);
      } else if (lookup && ApSchedule(&plan,line)) {
        facts.recent=FALSE;
        MemSet(&lesson,0,sizeof(ApLesson));
        ApForgetPassage(&bible);
        ApClearHelp(&library);
      } else if (lookup && (counted=ApCountChat(&amount,line))) {
        facts.recent=FALSE;
        MemSet(&lesson,0,sizeof(ApLesson));
        ApForgetPassage(&bible);
        ApClearHelp(&library);
      } else if (lookup && ApTeach(&lesson,line)) {
        facts.recent=FALSE;
        ApForgetPassage(&bible);
        ApClearHelp(&library);
      } else {
        MemSet(&lesson,0,sizeof(ApLesson));
        if (lookup && ApScripture(&bible,line)) {
          facts.recent=FALSE;
          ApClearHelp(&library);
        } else if (lookup && ApHelpQuery(&library,line)) {
          facts.recent=FALSE;
          ApForgetPassage(&bible);
        } else if (lookup && ApConversation(&facts,line)) {
          ApClearHelp(&library);
          ApForgetPassage(&bible);
        }
        else {
          ApForgetPassage(&bible);
          ApStart(limit);
          last=g_lin_ncores;
          n=ApReply(&s,line,framed);
          LinearStopMP;
          s.total_toks+=n;
          "\n";
        }
      }
      if (!counted) MemSet(&amount,0,sizeof(ApCount));
    }
  }
  MemSet(&facts,0,sizeof(ApFacts));
  ApLibFree(&library);
  ApCloseBible(&bible);
  ElijahFreeInfer(s.act,m->layers);
  ElijahFreeModel(m); Free(m);
  BpeFree(tok); Free(tok);
  "Apostate closed.\n";
}
