#include "AP.HC"

U0 ApContextTest()
{
  if (FileFind("CONTEXT.DD")) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\nJonah 1:3\nRead the next two\nThe previous one\n"
           "What is the exact line in Jonah?\nWhat is the exact line in Romans?\n"
           "Find the words he ran down into the ship\n"
           "Find KJV \"purple crystal gate\"\nnext\n"
           "Who sold the birthright unto Jacob?\n"
           "Find the words iron sharpeneth iron\nRead it again\n"
           "Show Revelation 22:21\nRead the next two\n/reset\nnext\n/quit\n");
  ApChat;
  ApSave("CONTEXT.DD");
}
ApContextTest;
