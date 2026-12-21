#ifndef AP_TIME
#define AP_TIME
#include "KJV.HC"

class ApPlan
{
  I64 available,jobs,minutes,pause,twice;
  Bool active;
};

#define PLAN_JOB -2
#define PLAN_BREAK -3
#define PLAN_MIN -4
#define PLAN_HOUR -5
#define PLAN_EACH -6
#define PLAN_DOUBLE -7
#define PLAN_NONE -8
#define PLAN_RATE -9

I64 ApTimeWord(U8 *s)
{
  U8 *p=s,*q;
  I64 n,i;
  if (ApDigit(*p)) {
    n=ApNum(&p);
    if (!*p) return n;
  }
  if (!StrCmp(s,"job") || !StrCmp(s,"jobs") || !StrCmp(s,"task") ||
      !StrCmp(s,"tasks") || !StrCmp(s,"rounds") || !StrCmp(s,"sessions"))
    return PLAN_JOB;
  if (!StrCmp(s,"break") || !StrCmp(s,"breaks") || !StrCmp(s,"rest"))
    return PLAN_BREAK;
  if (!StrCmp(s,"minute") || !StrCmp(s,"minutes") ||
      !StrCmp(s,"min") || !StrCmp(s,"mins")) return PLAN_MIN;
  if (!StrCmp(s,"hour") || !StrCmp(s,"hours")) return PLAN_HOUR;
  if (!StrCmp(s,"each") || !StrCmp(s,"apiece")) return PLAN_EACH;
  if (!StrCmp(s,"double") || !StrCmp(s,"twice") || !StrCmp(s,"doubles") ||
      !StrCmp(s,"doubled")) return PLAN_DOUBLE;
  if (!StrCmp(s,"at") || !StrCmp(s,"of") || !StrCmp(s,"take") ||
      !StrCmp(s,"takes") || !StrCmp(s,"lasting")) return PLAN_RATE;
  if (!StrCmp(s,"without") || !StrCmp(s,"no") || !StrCmp(s,"skip")) return PLAN_NONE;
  p="zero one two three four five six seven eight nine ten eleven twelve";
  for (i=0;i<=12;i++) {
    q=StrFirstOcc(p," ");
    if (!q) q=p+StrLen(p);
    if (q-p==StrLen(s) && !StrNCmp(p,s,q-p)) return i;
    p=q+1;
  }
  return -1;
}

I64 ApElapsed(ApPlan *plan)
{
  return (plan->jobs+plan->twice)*plan->minutes+plan->pause;
}

// Parse a budget, a group of equal tasks and an optional break. Keep
// incomplete questions separate from schedules with zero spare minutes.
Bool ApPlanParse(ApPlan *state,U8 *line,Bool *unclear)
{
  I64 x[136],n=3,i,value,scale,count=0,length=0,budget=0,rest=0,doubled=0;
  I64 durations=0,jobs=0,breaks=0,changes=0,amounts=0,used=0;
  U8 words[260],*p,*q;
  Bool omit=FALSE,bad=FALSE;
  *unclear=FALSE;
  if (StrLen(line)>255) return FALSE;
  ApWords(words,line);
  if (StrMatch(" second ",words) || StrMatch(" seconds ",words) ||
      StrMatch(" parallel ",words) || StrMatch(" overlap ",words) ||
      StrMatch(" half ",words) || StrMatch(" between ",words)) bad=TRUE;
  p=line;
  while (*p) {
    if (ApDigit(p[1]) && ((*p=='.' || *p=='/' || *p==':') ||
        (*p=='-' && (p==line || p[-1]==' ')))) bad=TRUE;
    p++;
  }
  MemSet(x,255,sizeof(x));
  p=words+1;
  while (*p && n<132) {
    q=StrFirstOcc(p," ");
    if (!q) break;
    *q=0;
    value=x[n++]=ApTimeWord(p);
    if (value>=0) amounts++;
    if (!value || value>999) bad=TRUE;
    if (value==PLAN_MIN || value==PLAN_HOUR) durations++;
    if (value==PLAN_JOB) jobs++;
    if (value==PLAN_BREAK) breaks++;
    if (value==PLAN_DOUBLE) changes++;
    if (value==PLAN_NONE) omit=TRUE;
    p=q+1;
  }
  if (!state->active && (!jobs || (!durations && !changes))) return FALSE;
  if (state->active && !jobs && !durations && !breaks && !changes)
    return FALSE;
  if (jobs>1 || breaks>1 || changes>1) bad=TRUE;
  for (i=3;i<n;i++) {
    if (x[i]==PLAN_JOB && x[i-1]>=0) {
      if (changes) doubled=x[i-1];
      else count=x[i-1];
      used++;
    }
    if (x[i]==PLAN_MIN || x[i]==PLAN_HOUR) {
      scale=1;
      if (x[i]==PLAN_HOUR) scale=60;
      if (x[i-1]<=0) bad=TRUE;
      else {
        value=x[i-1]*scale;
        used++;
        if (x[i+1]==PLAN_BREAK || x[i-2]==PLAN_BREAK ||
            (x[i-3]==PLAN_BREAK && x[i-2]==PLAN_RATE)) {
          if (rest || omit) bad=TRUE;
          rest=value;
          if (x[i-2]>0) {
            rest*=x[i-2];
            used++;
          }
        } else if (x[i+1]==PLAN_JOB || x[i+1]==PLAN_EACH ||
                   x[i-2]==PLAN_EACH || (x[i-2]==PLAN_RATE &&
                   (x[i-3]==PLAN_EACH || x[i-3]==PLAN_JOB))) {
          if (length) bad=TRUE;
          length=value;
          if (x[i-2]>0) {
            count=x[i-2];
            used++;
          }
        } else {
          if (budget) bad=TRUE;
          budget=value;
        }
      }
    }
  }
  if (changes && (!doubled || breaks)) bad=TRUE;
  if (breaks && !rest && !omit) bad=TRUE;
  if (amounts!=used || (omit && !breaks) || (doubled && (!state->jobs || doubled>state->jobs))) bad=TRUE;
  if (bad) {
    *unclear=TRUE;
    return TRUE;
  }
  if (budget && count && length) MemSet(state,0,sizeof(ApPlan));
  if (budget) state->available=budget;
  if (count) {
    state->jobs=count;
    state->twice=0;
  }
  if (length) state->minutes=length;
  if (breaks) state->pause=rest;
  if (doubled) state->twice=doubled;
  state->active=TRUE;
  return TRUE;
}

Bool ApSchedule(ApPlan *state,U8 *line)
{
  Bool unclear;
  I64 total,remaining;
  if (!ApPlanParse(state,line,&unclear)) {
    MemSet(state,0,sizeof(ApPlan));
    return FALSE;
  }
  if (unclear) {
    " Give me the time limit, the number of equal tasks and their lengths in whole minutes. Include any break.\n";
    return TRUE;
  }
  if (!state->jobs || !state->minutes) {
    " How many jobs are there, and how many minutes does each take?\n";
    return TRUE;
  }
  total=ApElapsed(state);
  remaining=state->available-total;
  if (state->available) {
    if (remaining<0) " No. ";
    else " Yes. ";
  } else " ";
  "%d x %d",state->jobs,state->minutes;
  if (state->twice) " + %d extra",state->twice*state->minutes;
  if (state->pause) " + %d for breaks",state->pause;
  " = %d minutes. ",total;
  if (!state->available) "How many minutes do you have?\n";
  else if (remaining==0) "That fills all %d minutes.\n",total;
  else if (remaining==1) "One minute remains.\n";
  else if (remaining==-1) "You need one more minute.\n";
  else if (remaining>0) "%d minutes remain.\n",remaining;
  else "You need %d more minutes.\n",-remaining;
  return TRUE;
}
#endif
