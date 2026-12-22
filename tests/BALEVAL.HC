#include "BIND.HC"

U0 ApMixEvaluation()
{
  if (!BindModel("CAND.BIN","elijah_bpe.bin",TRUE)) return;
  ExeFile("QUEST.HC");
  ExeFile("REASON.HC");
  ExeFile("FRESH.HC");
  ExeFile("REASON3.HC");
  ExeFile("CHOICE.HC");
  if (!FileFind("CAND.DD") || !FileFind("ALONE.DD") || !FileFind("LOCAL.DD") ||
      !FileFind("RAW.DD") || !FileFind("HELP.DD") || !FileFind("PLAIN.DD") ||
      !FileFind("EXTRA.DD") || !FileFind("REASON.DD") || !FileFind("FRESH.DD") ||
      !FileFind("XFER3.DD") || !FileFind("CHOICE.DD")) return;
  ExeFile("MORECALL.HC");
  if (FileFind("RECALL.BIN") && FileFind("RECALL.DD"))
    "Finished mixed-lesson evaluation.\n";
}
ApMixEvaluation;
