#include "AP.HC"

U0 ApFactTest()
{
  ApFacts a;
  I64 i;
  U8 key[64],value[64];
  if (FileFind("FACTS.DD")) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  MemSet(&a,0,sizeof(ApFacts));
  for (i=0;i<25;i++) {
    StrPrint(key,"shade %d",i);
    StrPrint(value,"indigo %d",i);
    if (!ApFactPut(&a,key,value,FALSE)) return;
  }
  if (a.count!=8 || ApFactFind(&a,"shade 16",FALSE)>=0 ||
      ApFactFind(&a,"shade 17",FALSE)!=7 ||
      ApFactPut(&a,"not safe","$$FG,1$$",FALSE) ||
      ApFactPut(&a,"bad","red or gold",FALSE)) return;
  if (ApConversation(&a,"My shade 24 is blue. Something else.") ||
      StrCmp(a.notes[0].value,"indigo 24")) return;
  "Passed capacity, markup, ambiguity and partial-input checks.\n";
  XTalk(Fs,"/temp 0\n/len 8\n"
           "My kite is blue. My scarf is green.\nWhat is my kite?\n"
           "I meant pale blue.\nWhat was it?\nWhat is my scarf?\n"
           "I waited by the pier. Sorry, I meant the ferry.\nWhere did I wait?\n"
           "I moved to the hill.\nWhere did I move?\n"
           "I lived in Kent.\nActually, I meant in Leeds.\nWhere did I live?\n"
           "My cat's name is Moss.\nWhat is my cat's name?\n"
           "My scarf is gold.\nWhat is my scarf?\nWhat was my kite?\n"
           "What is my bicycle?\n/reset\nWhat is my scarf?\n"
           "Where did I live?\n/quit\n");
  ApChat;
  ApSave("FACTS.DD");
}
ApFactTest;
