#include "LONG.HC"
#include "AP.HC"

// The second boot has only PART and the training inputs. Verify WHOLE
// independently after collecting the new files.
Bool ApRejectRuns()
{
  I64 n=0;
  U8 *record=FileRead("PART.RST",&n);
  Bool ok=record && n==sizeof(ApState);
  if (ok) {
    record[225]^=1;
    ok=ApCopyPairFile("FLIP.RST",record,n) &&
       ApCopyPairFile("SHORT.RST",record,n-1);
  }
  Free(record);
  if (!ok) return FALSE;
  if (ApSegment("PART",12,12,5,4,0.003,"PART") ||
      ApSegment("NO",11,12,5,4,0.003,"PART") ||
      ApSegment("NO",12,13,5,4,0.003,"PART") ||
      ApSegment("NO",12,12,4,4,0.003,"PART") ||
      ApSegment("NO",12,12,5,3,0.003,"PART") ||
      ApSegment("NO",12,12,5,4,0.002,"PART") ||
      ApSegment("NO",12,12,5,4,0.003,"PART","DIALOG.TSV") ||
      ApSegment("NO",12,12,5,4,0.003,"PART",,"elijah_sft_2048.bin") ||
      ApSegment("NO",12,12,5,4,0.003,"FLIP") ||
      ApSegment("NO",12,12,5,4,0.003,"SHORT") ||
      ApSegment("NO",12,12,5,4,0.003,"SWAP"))
    return FALSE;
  return !FileFind("NO.BIN") && !FileFind("NO.MOM") && !FileFind("NO.RST");
}

U0 ApContinueTest()
{
  I64 n;
  if (mp_cnt<4 || FileFind("RESUME.DD") || FileFind("WHOLE.BIN") ||
      !FileFind("PART.RST") || !FileFind("SWAP.RST") || !FileFind("SWAP.BIN") ||
      !FileFind("SWAP.MOM") || !FileFind("DIALOG.TSV")) return;
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  if (!ApRejectRuns()) {
    "Check the rejection tests.\n";
    return;
  }
  "Rejected eleven bad requests and found no new training output.\n";
  n=ApSegment("NEXT",12,12,5,4,0.003,"PART");
  if (n) "Resumed through update 12. Total targets %d.\n",n;
  ApSave("RESUME.DD");
}
ApContinueTest;
