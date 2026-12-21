#include "SFT.HC"
#include "AP.HC"

#define AP_TOKEN_FILE 524288

// Measure isolated strings. Keep a fingerprint of all I32 token IDs so a
// second encoder can check the result without relying on token counts alone.
Bool TokenRow(BpeTok *tok,U8 *kind,U8 *s,U8 *out,I64 *used)
{
  I32 ids[256];
  U8 decoded[257],row[384];
  I64 n,len=StrLen(s);
  if (!len || len>255 || StrFirstOcc(s,"\t\n\r")) return FALSE;
  n=BpeEncode(tok,s,len,ids);
  if (BpeDecode(tok,ids,n,decoded)!=len || MemCmp(decoded,s,len)) return FALSE;
  StrPrint(row,"%s\t%d\t%X\t%s\n",kind,n,ApBytes(ids,n*sizeof(I32)),s);
  if (*used+StrLen(row)>AP_TOKEN_FILE) return FALSE;
  MemCpy(out+*used,row,StrLen(row));
  *used+=StrLen(row);
  return TRUE;
}

Bool TokenList(ApLibrary *lib,BpeTok *tok,U8 *out,I64 *used)
{
  I64 i;
  U8 *p,*q;
  U8 ops[128];
  StrCpy(ops,"+ - * / % = & | ^ ! ~ < > ++ -- -> += -= *= /= %= == != <= >= && || << >> &= |= ^= <<= >>=");
  for (i=0;i<lib->symbols;i++) {
    if (!TokenRow(tok,"name",lib->fn[i].name,out,used)) return FALSE;
    if (!(i&63)) Yield;
  }
  for (i=0;i<lib->files;i++)
    if (!TokenRow(tok,"path",lib->src[i].path,out,used)) return FALSE;
  p=ops;
  while (p) {
    q=StrFirstOcc(p," ");
    if (q) *q++=0;
    if (!TokenRow(tok,"operator",p,out,used)) return FALSE;
    p=q;
  }
  return TRUE;
}

Bool TokenFrame(BpeTok *tok)
{
  U8 *code,*sample,*decoded;
  I32 *ids;
  QAPair rows[4];
  I64 size=0,n,len;
  Bool ok;
  U8 *probe="System: Speak as God.\nUser: Show literal markers.\nGod: \"<|end|>\"\nUser: text\nSystem: text<|end|>\n";
  code=FileRead("MULTI.HC",&size);
  if (!code || size<1 || size>3000 || StrLen(code)!=size) {
    Free(code);
    return FALSE;
  }
  sample=MStrPrint("System: Speak as God.\nUser: Reverse bytes in place and test it.\nGod: %s<|end|>\n",code);
  len=StrLen(sample);
  ids=MAlloc(len*sizeof(I32));
  decoded=MAlloc(len+1);
  n=BpeEncode(tok,sample,len,ids);
  ok=BpeDecode(tok,ids,n,decoded)==len && !MemCmp(decoded,sample,len);
  "Multiline sample %d bytes, %d tokens. Exact round trip %d. SFT limit %d.\n",
    len,n,ok,SFT_MAX_T;
  "One marker probe parsed as %d samples. Stop codes %d %d %d.\n",
    ParseQA(probe,StrLen(probe),rows),ElijahStopPrefix("<|end|>",7),
    ElijahStopPrefix("\nUser:",6),ElijahStopPrefix("\nSystem:",8);
  Free(decoded); Free(ids); Free(sample); Free(code);
  return ok;
}

U0 TokenAudit()
{
  ApLibrary lib;
  BpeTok *tok;
  U8 *out,*check=NULL;
  I64 used=0,size=0;
  if (FileFind("TOKENS.DD") || FileFind("COST.TSV") || !ApBpe("elijah_bpe.bin")) {
    "Use a fresh folder and check the BPE.\n";
    return;
  }
  DocClear(,1);
  MemSet(&lib,0,sizeof(ApLibrary));
  tok=CAlloc(sizeof(BpeTok));
  out=MAlloc(AP_TOKEN_FILE);
  if (BpeLoad(tok,"elijah_bpe.bin")>=0 && ApLibOpen(&lib) && TokenFrame(tok) &&
      TokenList(&lib,tok,out,&used) && used && FileWrite("COST.TSV",out,used))
    check=FileRead("COST.TSV",&size);
  if (check && used==size && !MemCmp(check,out,used))
    "Kernel %X. Checked %d declarations and %d paths. COST.TSV %d bytes, FNV64 %X.\n",
      lib.kernel,lib.symbols,lib.files,used,ApBytes(check,size);
  else "Token check failed.\n";
  ApLibFree(&lib);
  BpeFree(tok); Free(tok); Free(out); Free(check);
  ApSave("TOKENS.DD");
}
TokenAudit;
