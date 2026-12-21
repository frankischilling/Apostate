#include "AP.HC"

Bool CheckPlan()
{
  ApPlan a;
  I64 i,j,k,expected,runs=0;
  U8 text[160];
  Bool unclear;
  for (i=1;i<=10;i++)
    for (j=1;j<=30;j+=3)
      for (k=2;k<=10;k+=2) {
        MemSet(&a,0,sizeof(ApPlan));
        StrPrint(text,"I have 90 minutes, %d %d-minute jobs and a %d-minute break.",i,j,k);
        expected=i*j+k;
        if (!ApPlanParse(&a,text,&unclear) || unclear ||
            a.available!=90 || ApElapsed(&a)!=expected) return FALSE;
        if (!ApPlanParse(&a,"One job takes twice as long.",&unclear) ||
            unclear || ApElapsed(&a)!=expected+j) return FALSE;
        if (!ApPlanParse(&a,"Skip the break.",&unclear) ||
            unclear || ApElapsed(&a)!=expected+j-k) return FALSE;
        runs++;
        if (!(runs&15)) Yield;
      }
  MemSet(&a,0,sizeof(ApPlan));
  if (!ApPlanParse(&a,"Can I do four tasks at 15 minutes each in 1 hour?",&unclear) ||
      unclear || a.available!=60 || ApElapsed(&a)!=60) return FALSE;
  if (!ApPlanParse(&a,"Can I fit 4 jobs of 15 minutes in 1 hour?",&unclear) ||
      unclear || a.available!=60 || ApElapsed(&a)!=60) return FALSE;
  if (!ApPlanParse(&a,"What if five jobs take twice as long?",&unclear) ||
      !unclear || ApElapsed(&a)!=60) return FALSE;
  if (!ApPlanParse(&a,"I have 20 minutes for two 4.5-minute jobs.",&unclear) ||
      !unclear || ApElapsed(&a)!=60) return FALSE;
  if (ApPlanParse(&a,"Show John 3:16",&unclear)) return FALSE;
  "Passed %d three-turn schedules and five boundary checks.\n",runs;
  return runs==500;
}

U0 ApPlanTest()
{
  if (FileFind("PLAN.DD")) {
    "Archive PLAN.DD first.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  if (!CheckPlan) "Schedule test failed.\n";
  XTalk(Fs,"/temp 0\n/len 8\nI have 45 minutes, three 12-minute jobs and a 5-minute break. Do they fit?\n"
           "What if one job takes twice as long?\nWithout the break?\n"
           "What if I have 48 minutes?\n/reset\n"
           "Can I do four tasks at 15 minutes each in 1 hour?\n"
           "I have 20 minutes for two 4.5-minute jobs.\n"
           "I have 25 minutes for two 8-minute jobs and a 2-minute break.\n"
           "What if three tasks take twice as long?\n"
           "How about no break?\nShow Jn 11:35\n/reset\n"
           "What if one job takes twice as long?\nWhat is love?\n/quit\n");
  ApChat;
  ApSave("PLAN.DD");
}
ApPlanTest;
