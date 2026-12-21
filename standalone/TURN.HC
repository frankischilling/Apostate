#ifndef AP_TURN
#define AP_TURN
// These three byte IDs never occur in printable text, tabs or newlines.
#define AP_ASK 1
#define AP_SAY 2
#define AP_END 3
#define AP_FT_LIMIT 512
#define AP_MSG_BYTES 8192

Bool ApTextByte(U8 c)
{
  return c==9 || c==10 || (c>=32 && c<=126);
}

// Encode text separately from the role. BPE can write one ID per input byte.
I64 ApContent(BpeTok *tok,U8 *text,I64 bytes,I32 *ids)
{
  I64 i,n;
  if (bytes<1 || bytes>AP_MSG_BYTES) return -1;
  for (i=0;i<bytes;i++) if (!ApTextByte(text[i])) return -1;
  n=BpeEncode(tok,text,bytes,ids);
  for (i=0;i<n;i++) if (ids[i]<=AP_END) return -1;
  return n;
}

// Send the end marker for the preceding reply with the next question.
// The chat window accepts at most 255 input bytes.
I64 ApFramePrompt(BpeTok *tok,U8 *line,I32 *ids,Bool follow)
{
  I64 n=0,len=StrLen(line),count;
  if (!len || len>255) return -1;
  if (follow) ids[n++]=AP_END;
  ids[n++]=AP_ASK;
  count=ApContent(tok,line,len,ids+n);
  if (count<1) return -1;
  n+=count;
  ids[n++]=AP_SAY;
  return n;
}
#endif
