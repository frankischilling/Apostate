#include "COMPARE.HC"

U0 ApOrderCheck()
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *prompts;
  if (!id || mp_cnt<4 || FileFind("ORDRAW.DD") || FileFind("ORDCHAT.DD") ||
      FileFind("ORDCTX.DD") || ApId("ORDERING.TSV",2871)!=0x40C0EEA05A15DB96) return;
  WinMax;
  AutoComplete(OFF);
  prompts=FileRead("ORDERING.TSV");
  if (!prompts) return;
  if (ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,FALSE,"ORDRAW.DD",4,version==2)) {
    Free(prompts);
    prompts=FileRead("ORDERING.TSV");
    if (prompts)
      ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,TRUE,"ORDCHAT.DD",4,version==2);
  }
  Free(prompts);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\n"
           "Lime finished after Vega.\nWho finished last?\n"
           "Actually, Lime finished before Vega. Who finished last?\n"
           "/reset\nWho finished last?\n"
           "The skiff is faster than the ferry. Which is fastest?\n"
           "My lanyard is blue.\nWhich is fastest?\n/quit\n");
  ApChat("MODEL.BIN","MODEL.BPE",id,TRUE,4,version==2);
  ApSave("ORDCTX.DD");
}
ApOrderCheck;
