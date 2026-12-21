#include "AP.HC"

Bool ApGuideFixtures()
{
  ApSource source;
  U8 line[256],*text,*title;
  Bool ok;
  title=ApDocTitle("\dWW,1\d\dFG,5\d\dTX+CX,\"Paper Guide\"\d\dFG\d\n");
  ok=title && ApTitleScore(title," show the paper guide ",TRUE)>=90 &&
     ApTitleScore(title," show the paepr guide ",TRUE)>=60 &&
     !ApTitleScore(title," show the paepr gide ",TRUE);
  Free(title);
  if (!ok || ApDocTitle("First line\n\dTX+CX,\"A later heading\"\d\n")) return FALSE;
  text="\dID,2\dDress the print.\n\dMA,\"Dress the print.\",LM=\"x\"\d\n";
  if (ApGuideExcerpt(text," dress the print ",line)!=1 ||
      StrCmp(line,"Dress the print.") ||
      ApGuideExcerpt("Dress the print.\nDress the print.\n"," dress the print ",line)!=-1)
    return FALSE;
  text="The \dLK,\"ink setting\",A=\"MN:Unknown\"\d is here.\n";
  if (ApGuideExcerpt(text," ink setting ",line)!=1 ||
      StrCmp(line,"The ink setting is here.") || ApGuideExcerpt(text," unknown ",line)) return FALSE;
  if (FileFind("STALE.DD") || !FileWrite("STALE.DD","Paper",5)) return FALSE;
  MemSet(&source,0,sizeof(source));
  source.path="STALE.DD";
  source.size=5;
  source.fingerprint=ApBytes("Paper",5);
  text=ApReadIndexed(&source);
  ok=text && !StrCmp(text,"Paper");
  Free(text);
  if (!ok || !FileWrite("STALE.DD","Parch",5)) return FALSE;
  text=ApReadIndexed(&source);
  ok=!text;
  Free(text);
  return ok;
}

U0 ApGuideTest()
{
  if (FileFind("GUIDES.DD")) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  if (!ApGuideFixtures) {
    "Guide fixtures failed.\n";
    return;
  }
  "Title, exact excerpt, duplicate phrase and changed-file checks passed.\n";
  XTalk(Fs,"/temp 0\n/len 8\n/sources\n"
    "Where can I read about the file managr?\n"
    "How do I read that manual again?\n"
    "What does the guide say about edit plain text file?\n"
    "Show the guide again.\n"
    "What does it say about mount iso?\n"
    "What does it say about invisible marmalade?\n"
    "Find Mouse.DD.Z\nWhat does it say about the wheel?\n"
    "Where can I see the Carry.HC example?\n"
    "How can I read it without running it?\n"
    "/reset\nHow do I read that manual again?\n"
    "Where is WebCamWindow?\nLink it again.\n"
    "I have 45 minutes, three 12-minute jobs and a 5-minute break. Do they fit?\n"
    "How do I read that manual again?\n/quit\n");
  ApChat;
  ApSave("GUIDES.DD");
}
ApGuideTest;
