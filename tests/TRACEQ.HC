#include "AP.HC"

U0 ApTraceQuestions()
{
  if (FileFind("TRACE.DD")) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\nCount positive entries in an I32 array.\n"
       "Try {8,-1,0,7}\nCount zeros instead.\n{8,-1,0,7}\n"
       "Count odd values instead.\n{3,-5,2,0}\nUse F64 instead.\n"
       "Count even values instead.\n{3,-5,2,0}\n/reset\n"
       "Count negative numbers in an I64 array.\nTry {-7,2,-6,4,0}\n{}\n"
       "Make it handle an empty array.\nTry {3,0,2}\n"
       "Try {1+2}\nTry {123456789}\nTry {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17}\n"
       "Count positive and negative entries in that array.\n"
       "Sum negative values in that array.\n"
       "/reset\nSum a U8 array.\n{250,8}\n{-1,3}\n{256}\n"
       "Product instead.\n{3,4,5}\n{255,255,255,255,255}\n"
       "/reset\nFix this line I32 top=-14 U8 step=6;\n"
       "What is wrong with U16 n=45 I64 left= -22;?\n/quit\n");
  ApChat;
  ApSave("TRACE.DD");
}
ApTraceQuestions;
