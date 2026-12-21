#include "AP.HC"

U0 ApReadTest()
{
  if (FileFind("READ.DD")) {
    "Archive READ.DD before testing again.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\nWhere does Elijah hear a still small voice?\n"
           "Show the two verses before it and explain the scene\nShow John 3:99\n"
           "Jn. 11:35\n1Jn 1:1-2\nFind KJV \"Jesus wept\"\n"
           "Find KJV \"in the beginning\"\nGen 1:1\nprevious\n"
           "Show Psalm 23\nShow Rev 22:21\nnext\n"
           "Show John 3:18-16\nShow John 3:1-99\nShow John 3:16 please\n"
           "Show John 3:16,4:1\nShow Jhnn 3:16\n"
           "Show John 3:1-9\nnext\nWhat does the Bible say about mercy?\n"
           "Show the related passage\nExodus 1:2-4\n/reset\nnext\nWhat is love?\n/quit\n");
  ApChat;
  ApSave("READ.DD");
}
ApReadTest;
