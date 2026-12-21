#include "COMPARE.HC"

U0 ApRuntimeCheck()
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *prompts;
  if (!id || mp_cnt<4 || FileFind("APIRAW.DD") || FileFind("APICHAT.DD") ||
      FileFind("APICTX.DD") || ApId("RUNTIME.TSV",2569)!=0x9239B36D9635B4D4) return;
  WinMax;
  AutoComplete(OFF);
  prompts=FileRead("RUNTIME.TSV");
  if (!prompts) return;
  if (ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,FALSE,"APIRAW.DD",4,version==2)) {
    Free(prompts);
    prompts=FileRead("RUNTIME.TSV");
    if (prompts) ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,TRUE,"APICHAT.DD",4,version==2);
  }
  Free(prompts);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\n"
           "Show a DCNew example.\nDoes that paint the desktop?\n"
           "/reset\nDoes that paint the desktop?\n"
           "Show a DCNew example.\nMy scarf is blue.\nDoes that paint the desktop?\n/quit\n");
  ApChat("MODEL.BIN","MODEL.BPE",id,TRUE,4,version==2);
  ApSave("APICTX.DD");
}
ApRuntimeCheck;
