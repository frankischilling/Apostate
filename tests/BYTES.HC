#include "AP.HC"

U0 CheckBytes()
{
  I64 i;
  if (FileFind("BYTES.DD")) return;
  DocClear(,1);
  for (i=0;i<256;i++) ApPrintByte(i);
  "\n";
  ApSave("BYTES.DD");
}
CheckBytes;
