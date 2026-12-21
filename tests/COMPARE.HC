#ifndef AP_COMPARE
#define AP_COMPARE
#include "AP.HC"

// Run a fresh chat for each conversation. Send only the two prompt fields.
// The local feature switch is the only change between the two runs.
Bool ApEvalSet(U8 *data,U8 *weights,U8 *bpe,U64 id,Bool local,U8 *path,I64 workers,Bool framed)
{
  U8 *row=StrFirstOcc(data,"\n"),*end,*q,*follow,*rubric,*doc,*saved=NULL;
  U8 *out=CAlloc(131072);
  I64 rows=0,turns=0,used=0,size=0,got=0;
  Bool ok=FALSE;
  I64 completed=0;
  while (row && row[1]) {
    row++;
    end=StrFirstOcc(row,"\n");
    if (end) *end=0;
    q=StrFirstOcc(row,"\t");
    if (!q) break;
    follow=StrFirstOcc(++q,"\t");
    if (!follow) break;
    *follow++=0;
    rubric=StrFirstOcc(follow,"\t");
    if (!rubric) break;
    *rubric=0;
    if (!*q || *q=='/' || *follow=='/' || StrLen(q)>255 || StrLen(follow)>255) break;
    DocClear(,1);
    rows++;
    "Row %d, local %d\n",rows,local;
    if (StrCmp(follow,"-")) {
      XTalk(Fs,"/temp 0\n/len 80\n%s\n%s\n/quit\n",q,follow);
      turns+=2;
    } else {
      XTalk(Fs,"/temp 0\n/len 80\n%s\n/quit\n",q);
      turns++;
    }
    ApChat(weights,bpe,id,local,workers,framed);
    doc=DocSave(DocPut,&size);
    if (!doc || !StrMatch("Apostate closed.",doc) || size<=0 || size>131072-used) {
      Free(doc);
      break;
    }
    MemCpy(out+used,doc,size);
    used+=size;
    completed++;
    Free(doc);
    row=end;
    Yield;
  }
  if (completed==16 && rows==16 && turns==25 && !FileFind(path) && FileWrite(path,out,used))
    saved=FileRead(path,&got);
  if (saved && got==used && !MemCmp(saved,out,used)) {
    "Saved 25 turns to %s\n",path;
    ok=TRUE;
  } else "Incomplete evaluation. Check %s.\n",path;
  Free(saved);
  Free(out);
  return ok;
}

U0 ApReason(U8 *path,U8 *report,I64 size,U64 fingerprint)
{
  I64 version;
  U64 id=ApPairId(,,,&version);
  U8 *prompts;
  if (!id || mp_cnt<4 || FileFind(report) || ApId(path,size)!=fingerprint) return;
  prompts=FileRead(path);
  if (prompts)
    ApEvalSet(prompts,"MODEL.BIN","MODEL.BPE",id,FALSE,report,4,version==2);
  Free(prompts);
}

U0 ApCompare(U8 *weights="elijah_sft_2048.bin",U8 *bpe="elijah_bpe.bin",
             U64 id=0x9BA5E0CB0028ADC6,I64 workers=0,
             U8 *raw="ALONE.DD",U8 *local="LOCAL.DD",Bool framed=FALSE)
{
  U8 *data,*copy;
  if (FileFind(raw) || FileFind(local) || !StrICmp(raw,local)) {
    "Use two fresh output paths. Check %s and %s.\n",raw,local;
    return;
  }
  if (!id || ApId(weights,12077624)!=id || !ApBpe(bpe) ||
      ApId("HELDOUT.TSV",2008)!=0xBB7820AE9EDCA4BF) {
    "Check the checkpoint, BPE and frozen question file.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  data=FileRead("HELDOUT.TSV");
  if (!data) return;
  copy=StrNew(data);
  if (ApEvalSet(copy,weights,bpe,id,FALSE,raw,workers,framed))
    ApEvalSet(data,weights,bpe,id,TRUE,local,workers,framed);
  Free(copy);
  Free(data);
}
#endif
