#include "COMPARE.HC"

// Freeze a second set of conversations before changing source matching.
// Keep the grading criteria out of the prompt.
U0 ApTransfer()
{
  U8 *text,*copy;
  U64 id=0x9BA5E0CB0028ADC6;
  if (mp_cnt<4 || FileFind("RAW.DD") || FileFind("HELP.DD") ||
      !ApBpe("elijah_bpe.bin") || ApId("elijah_sft_2048.bin",12077624)!=id ||
      ApId("TRANSFER.TSV",2053)!=0xBB99E8C37E06DE43) {
    "Check the transfer questions, CPUs, model and output paths.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  text=FileRead("TRANSFER.TSV");
  if (!text) return;
  copy=StrNew(text);
  if (ApEvalSet(copy,"elijah_sft_2048.bin","elijah_bpe.bin",id,FALSE,"RAW.DD",4,FALSE))
    ApEvalSet(text,"elijah_sft_2048.bin","elijah_bpe.bin",id,TRUE,"HELP.DD",4,FALSE);
  Free(copy);
  Free(text);
}
ApTransfer;
