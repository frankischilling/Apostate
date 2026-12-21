#include "AP.HC"

Bool ApCountChecks()
{
  ApCount a;
  I64 groups,each,runs=0,expected;
  U8 line[160];
  for (groups=1;groups<=12;groups++)
    for (each=1;each<=12;each++) {
      MemSet(&a,0,sizeof(ApCount));
      StrPrint(line,"I have %d trays of %d bolts. I use 1 bolt. How many are left?",groups,each);
      expected=groups*each-1;
      if (!ApCountChat(&a,line,FALSE) || a.total!=expected) return FALSE;
      if (!ApCountChat(&a,"One of them comes back. Now how many?",FALSE) ||
          a.total!=expected+1) return FALSE;
      if (!ApCountChat(&a,"We add 2 bolts. How many bolts remain?",FALSE) ||
          a.total!=expected+3) return FALSE;
      runs++;
      if (!(runs&15)) Yield;
    }
  if (!ApCountChat(&a,"Three tins contain four buttons each. How many are left?",FALSE) ||
      a.total!=12 || StrCmp(a.unit,"buttons")) return FALSE;
  if (!ApCountChat(&a,"I remove 13 buttons. How many remain?",FALSE) || a.total!=12) return FALSE;
  if (ApCountChat(&a,"I add 3 washers. Now how many?",FALSE) || a.total!=12) return FALSE;
  if (ApCountChat(&a,"Three tins contain 4.5 buttons each. How many remain?",FALSE) ||
      a.total!=12) return FALSE;
  if (ApCountChat(&a,"Five boxes hold 6 buttons. How many remain?",FALSE) || a.total!=12) return FALSE;
  if (ApCountChat(&a,"Five rolls of -6 buttons. How many remain?",FALSE) || a.total!=12) return FALSE;
  if (ApCountChat(&a,"10000 rolls of six buttons. How many remain?",FALSE) || a.total!=12) return FALSE;
  if (ApCountChat(&a,"Show John 3:16",FALSE) || a.total!=12) return FALSE;
  if (!ApCountChat(&a,"Four trays hold zero bulbs each. How many remain?",FALSE) ||
      a.total || StrCmp(a.unit,"bulbs")) return FALSE;
  if (!ApCountChat(&a,"9999 trays of 9999 discs. How many remain?",FALSE) ||
      a.total!=99980001) return FALSE;
  "Passed %d three-turn counts and ten boundary checks.\n",runs;
  return runs==144;
}

U0 ApCountTest()
{
  if (FileFind("COUNT.DD")) {
    "Archive COUNT.DD first.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  if (!ApCountChecks) "Count check failed.\n";
  XTalk(Fs,"/temp 0\n/len 8\nFive packs contain six cards each. I give away seven. How many remain?\n"
           "Two of them are returned. Now how many?\n"
           "I use 30 cards. How many remain?\nHow many are left?\n"
           "Show Jn 11:35\nNow how many?\n"
           "I have two bags of nine beads. How many are left?\n/reset\nNow how many?\n/quit\n");
  ApChat;
  ApSave("COUNT.DD");
}
ApCountTest;
