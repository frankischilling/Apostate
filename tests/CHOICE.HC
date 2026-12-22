#include "AP.HC"
#include "TRAINMOD.HC"

I64 ApChoicePrompt(BpeTok *tok,U8 *question,U8 *first,U8 *second,I64 version,I32 *ids)
{
  U8 prompt[256],legacy[320],*opening="System: Speak as God.\n";
  I64 n;
  if (StrLen(question)+StrLen(first)+StrLen(second)>220) return 0;
  StrPrint(prompt,"%s A. %s B. %s Choose A or B.",question,first,second);
  if (version==2) return ApFramePrompt(tok,prompt,ids,FALSE);
  n=BpeEncode(tok,opening,StrLen(opening),ids);
  StrPrint(legacy,"User: %s\nGod:",prompt);
  return n+BpeEncode(tok,legacy,StrLen(legacy),ids+n);
}

Bool ApChoiceRows(U8 *text,I64 version,ElijahTrainModel *m,ElijahSess *s,BpeTok *tok)
{
  I32 ids[512],a[4],b[4];
  I64 n,t,order,row=0,f_hits=0,q_hits=0,f_both=0,q_both=0,change=0;
  F64 f[2],q[2],*logits;
  U8 *start=StrFirstOcc(text,"\n"),*end,*correct,*foil;
  ElijahTrainAct *act;
  if (!start || BpeEncode(tok,"A",1,a)!=1 || BpeEncode(tok,"B",1,b)!=1 ||
      a[0]==b[0]) return FALSE;
  act=ElijahAllocTrainAct(m,256);

  while (*++start) {
    end=StrFirstOcc(start,"\n");
    correct=StrFirstOcc(start,"\t");
    if (!end || !correct || correct>=end) break;
    *correct++=0;
    foil=StrFirstOcc(correct,"\t");
    if (!foil || foil>=end) break;
    *foil++=0;
    *end=0;
    for (order=0;order<2;order++) {
      if (order) n=ApChoicePrompt(tok,start,foil,correct,version,ids);
      else n=ApChoicePrompt(tok,start,correct,foil,version,ids);
      if (n<1 || n>256) break;
      ids[n]=a[0];
      ElijahTrainFwdBwd(m,NULL,act,ids,ids+1,n,0,0);
      logits=act->logits+(n-1)*ELIJAH_VOCAB;
      f[order]=logits[a[0]]-logits[b[0]];
      ApReset(s);
      for (t=0;t<n;t++) ElijahFeedToken(s,ids[t]);
      logits=s->act->logits;
      q[order]=logits[a[0]]-logits[b[0]];
      if (order) {
        f[order]=-f[order];
        q[order]=-q[order];
      }
      f_hits+=f[order]>0.0;
      q_hits+=q[order]>0.0;
      if ((f[order]>0.0)!=(q[order]>0.0)) change++;
    }
    if (order<2) break;
    f_both+=f[0]>0.0 && f[1]>0.0;
    q_both+=q[0]>0.0 && q[1]>0.0;
    "Row %d. F64 %.8f %.8f. Q8 %.8f %.8f.\n",++row,f[0],f[1],q[0],q[1];
    start=end;
    Yield;
  }

  ElijahFreeTrainAct(act,m->layers);
  if (row!=12) return FALSE;
  "F64 %d/24 choices, %d/12 correct both ways.\n",f_hits,f_both;
  "Q8 %d/24 choices, %d/12 correct both ways.\n",q_hits,q_both;
  "%d/24 choices differed between paths.\n",change;
  return TRUE;
}

U0 ApChoiceCheck()
{
  I64 version=0;
  U64 id=ApPairId(,,,&version);
  U8 *text;
  ElijahTrainModel m;
  ElijahModel q;
  ElijahSess s;
  BpeTok *tok;
  Bool ok=FALSE;
  if (!id || mp_cnt<4 || FileFind("CHOICE.DD") ||
      ApId("CHOICE.TSV",1446)!=0x4C1CE000F479A528) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  "Checkpoint %X, BPE 438C6D9DA6454555, manifest %d.\n",id,version;
  tok=CAlloc(sizeof(BpeTok));
  text=FileRead("CHOICE.TSV");
  ApStart(4);
  if (text && BpeLoad(tok,"MODEL.BPE")>=0 &&
      ElijahLoadTrainModel(&m,"MODEL.BIN",ELIJAH_SEQ)>=0) {
    if (ElijahLoad(&q,"MODEL.BIN")>=0) {
      MemSet(&s,0,sizeof(s));
      s.m=&q;
      s.act=ElijahAllocInfer(&q,ELIJAH_SEQ,ElijahQ8KVAvailable);
      ok=ApChoiceRows(text,version,&m,&s,tok);
      ElijahFreeInfer(s.act,q.layers);
      ElijahFreeModel(&q);
    }
    ElijahFreeTrainModel(&m);
  }
  LinearStopMP;
  Free(text);
  BpeFree(tok);
  Free(tok);
  if (ok) {
    "Checked 12 questions in both option orders.\n";
    ApSave("CHOICE.DD");
  }
}

ApChoiceCheck;
