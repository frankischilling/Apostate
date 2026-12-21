#include "AP.HC"

U0 ApLiveTest()
{
  if (FileFind("LIVE.DD")) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\n/sources\nCPU usage now\nRefresh it\n"
           "How many cores are online?\nWhere do I enter it?\n"
           "Which command tests the CPUs?\n"
           "Where is the webacm launcher?\nHow can I edit it?\n"
           "Find DocPhto\nWhat did I open last week?\nIt fails to run.\n"
           "/reset\nRefresh it\n/quit\n");
  ApChat;
  ApSave("LIVE.DD");
}
ApLiveTest;
