#include "COMPARE.HC"

U0 ApSearchCheck()
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *prompts;
  if (!id || mp_cnt<4 || FileFind("SPANRAW.DD") || FileFind("SPAN.DD") ||
      FileFind("SPANCTX.DD") || ApId("SEARCH.TSV",2036)!=0x842BEF2217F02C72) return;
  WinMax;
  AutoComplete(OFF);
  prompts=FileRead("SEARCH.TSV");
  if (!prompts) return;
  if (ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,FALSE,"SPANRAW.DD",4,version==2)) {
    Free(prompts);
    prompts=FileRead("SEARCH.TSV");
    if (prompts) ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,TRUE,"SPAN.DD",4,version==2);
  }
  Free(prompts);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\n"
           "Find KJV \"God said let there be\"\n"
           "More matches\nMore matches\nSecond match\nFirst match\n"
           "Find KJV \"in the beginning\"\n/reset\nSecond match\n"
           "Find KJV \"in the beginning\"\nMy scarf is blue.\nSecond match\n"
           "Show John 3:32-4:4\nnext\n/quit\n");
  ApChat("MODEL.BIN","MODEL.BPE",id,TRUE,4,version==2);
  ApSave("SPANCTX.DD");
}
ApSearchCheck;
