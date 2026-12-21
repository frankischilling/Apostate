#include "APICODE.HC"

Bool api_task_ran=FALSE;

U0 ApiTestWorker(U8 *unused)
{
  Sleep(20);
  api_task_ran=TRUE;
}

U0 ApiExecutableCases()
{
  I64 first,zero,empty,missing,bytes=0;
  I64 allocated,pixel,len;
  U8 *data,z[4],*text;
  F64 started,elapsed;
  Bool binary,literal;
  if (!FileFind("API255.BIN") || !FileFind("API0.BIN") ||
      !FileFind("APIEMPTY.BIN") || FileFind("APIMISS.BIN")) return;
  first=ReadFirst("API255.BIN");
  zero=ReadFirst("API0.BIN");
  empty=ReadFirst("APIEMPTY.BIN");
  missing=ReadFirst("APIMISS.BIN");
  data=FileRead("API0.BIN",&bytes);
  binary=data && bytes==3 && !data[0] && data[1]==36 && data[2]==255;
  Free(data);
  "ReadFirst byte %d, zero %d, empty %d, missing %d, binary count %d.\n",
    first,zero,empty,missing,bytes;
  allocated=ZeroedByte;
  pixel=DrawPixel;
  "ZeroedByte %d, DrawPixel %d.\n",allocated,pixel;
  z[0]='A'; z[1]=0; z[2]='B'; z[3]=0;
  len=StrLen(z);
  "StrLen %d, byte after zero %d.\n",len,z[2];
  "Literal start[";
  PrintDollar;
  "]literal end.\n";
  text=DocSave(DocPut);
  literal=text && StrMatch("Literal start[\d\d]literal end.",text);
  Free(text);
  api_task_ran=FALSE;
  started=tS;
  Spawn(&ApiTestWorker,NULL,"Sleep exercise");
  BriefTone;
  elapsed=tS-started;
  "BriefTone returned after %.3fs, another task ran %d.\n",elapsed,api_task_ran;
  if (first==255 && !zero && empty==-1 && missing==-1 && binary &&
      !allocated && pixel==4 && len==1 && z[2]=='B' && literal &&
      api_task_ran && elapsed>=0.05 && elapsed<3.0)
    "All runtime examples passed.\n";
  else "Runtime example check failed. Literal check %d.\n",literal;
}
ApiExecutableCases;
