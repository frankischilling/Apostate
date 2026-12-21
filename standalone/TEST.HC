#include "AP.HC"
#include "BENCH.HC"

U0 ApTest()
{
  if (FileFind("RESULT.DD")) {
    "Archive RESULT.DD before testing again.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/help\n/temp 0\n/len 8\nWhat is love?\n/stats\nAnd why?\n/stats\n/reset\n/stats\n/quit\n");
  ApChat;
  ApBench;
  ApSave("RESULT.DD");
}

ApTest;
