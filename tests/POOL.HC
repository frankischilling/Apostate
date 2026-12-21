#include "AP.HC"

U0 ApPoolTest()
{
  if (FileFind("POOL.DD") || ApCpuLimit<4) {
    "Use a fresh folder with at least four CPUs.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\n/cpus\n/cpus 1\nWhat is love?\n/cpus\n/stats\n"
           "/cpus 1\n/stats\n/cpus 0\n/cpus 2x\n/cpus -1\n/cpus 999999\n/cpus \n/stats\n"
           "/cpus 2\n/stats\nWhat is love?\n/cpus\n/cpus 4\nWhat is love?\n/cpus\n"
           "Jn 11:35\n/cpus 1\nnext\n/cpus all\nWhat is love?\n/cpus\n/quit\n");
  ApChat;
  if (!ApPoolIdle) "Workers still active after quit.\n";
  else "Workers stopped after quit.\n";
  ApSave("POOL.DD");
}
ApPoolTest;
