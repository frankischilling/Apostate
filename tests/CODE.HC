#include "AP.HC"

U0 ApCodeTest()
{
  if (FileFind("CODE.DD")) {
    "Archive CODE.DD first.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\nWrite a HolyC function that sums an I64 array.\n"
           "Make it handle an empty array.\nExplain it.\nWho owns the array?\n"
           "What if the count is in bytes?\nUse F64 instead.\n"
           "Make it a product instead.\nUse I32 instead.\n/reset\n"
           "Count the nonzero elements of an array.\nU8\n"
           "Make it handle an empty array.\n/reset\n"
           "Missing expression at the brace in I64 a[3]={7,-2,11};\n/reset\nWhat is love?\n/quit\n");
  ApChat;
  ApSave("CODE.DD");
}
ApCodeTest;
