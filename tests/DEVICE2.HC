// Run in a fresh writable test folder. Leave existing reports alone.
#include "LONG.HC"
#include "AP.HC"

I64 ApDeviceResults()
{
  U8 *p="ORIGINAL.DD FIRST.DD SECOND.DD CAND.DD ALONE.DD LOCAL.DD "
        "RAW.DD HELP.DD PLAIN.DD EXTRA.DD RECALL.BIN RECALL.DD "
        "TRACE.DD CODE.DD LIVE.DD CONTEXT.DD READ.DD VERSES.BIN "
        "ONE.BIN ONE.MOM ONE.RST TWO.BIN TWO.MOM TWO.RST TRAIN.DD";
  U8 name[32];
  I64 i,n=0;
  while (*p) {
    i=0;
    while (*p && *p!=' ') name[i++]=*p++;
    name[i]=0;
    if (FileFind(name)) n++;
    if (*p) p++;
  }
  return n;
}

U0 ApDeviceRun()
{
  I64 version,n,k;
  if (mp_cnt<4 || ApDeviceResults ||
      ApPairId(,,,&version)!=0x922EDDFF0B520255 || version!=2 ||
      ApId("elijah_yarn.bin",12077624)!=0x7092892D3FE18BB6 ||
      ApId("TRAIN.TSV",13349)!=0x969898779514AD4F) {
    "Check the model, CPU count, training inputs and unused output names.\n";
    return;
  }
  ExeFile("CLOCK.HC");
  if (ApDeviceResults!=3) return;
  ExeFile("QUEST.HC");
  if (ApDeviceResults!=10) return;
  ExeFile("RECALL.HC");
  if (ApDeviceResults!=12) return;
  ExeFile("TRACEQ.HC");
  ExeFile("CODE.HC");
  ExeFile("LIVEHELP.HC");
  ExeFile("CONTEXT.HC");
  ExeFile("READ.HC");
  ExeFile("VERSES.HC");
  if (ApDeviceResults!=18) return;

  // Exercise the restart path independently of the longer model.
  DocClear(,1);
  n=ApSegment("ONE",1,2,4,4,0.003);
  if (n!=340 || ApCheckpoint("ONE.BIN")!=0x865BAE9A58024966) return;
  k=ApSegment("TWO",2,2,4,4,0.003,"ONE");
  if (k>n && ApDeviceResults==24) ApSave("TRAIN.DD");
}

ApDeviceRun;
"Found %d of 25 outputs.\n",ApDeviceResults;
