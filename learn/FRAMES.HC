#ifndef AP_FRAMES
#define AP_FRAMES

#include "TURN.HC"
#define AP_FT_ROWS 4096

class ApExample
{
  I32 *ids;
  I64 n;
};

class ApSet
{
  ApExample *rows;
  I64 count,longest,targets;
};

U0 ApReleaseSet(ApSet *s)
{
  I64 i;
  for (i=0;i<s->count;i++) Free(s->rows[i].ids);
  Free(s->rows);
  MemSet(s,0,sizeof(ApSet));
}

Bool ApAppendTurn(BpeTok *tok,I32 *seq,I64 *used,I64 role,U8 *msg,I64 bytes,I32 *tmp)
{
  I64 n=ApContent(tok,msg,bytes,tmp);
  if (n<1 || *used+1+n+(role==AP_SAY)>AP_FT_LIMIT) return FALSE;
  seq[(*used)++]=role;
  MemCpy(seq+*used,tmp,n*sizeof(I32));
  *used+=n;
  if (role==AP_SAY) seq[(*used)++]=AP_END;
  return TRUE;
}

Bool ApStoreExample(ApSet *s,I32 *seq,I64 n)
{
  ApExample *row;
  I64 i;
  if (n<2 || n>AP_FT_LIMIT || s->count>=AP_FT_ROWS) return FALSE;
  for (i=0;i<s->count;i++)
    if (s->rows[i].n==n && !MemCmp(seq,s->rows[i].ids,n*sizeof(I32)))
      return FALSE;
  row=&s->rows[s->count++];
  row->ids=MAlloc(n*sizeof(I32));
  MemCpy(row->ids,seq,n*sizeof(I32));
  row->n=n;
  if (s->longest<n) s->longest=n;
  s->targets+=n-1;
  return TRUE;
}

// A blank line closes a conversation. A '+' line belongs to the last
// speaker, including when its text is empty. Reject the whole file on error.
Bool ApReadTurns(ApSet *s,BpeTok *tok,U8 *data,I64 size,I64 *line)
{
  I32 seq[AP_FT_LIMIT],*tmp;
  U8 *msg,*p,*end,*limit;
  I64 used=0,bytes=0,role=0,n;
  Bool ok=FALSE;
  *line=0;
  if (!data || size<=0 || size>8388608 || s->rows) return FALSE;
  s->rows=CAlloc(AP_FT_ROWS*sizeof(ApExample));
  tmp=MAlloc(AP_MSG_BYTES*sizeof(I32));
  msg=MAlloc(AP_MSG_BYTES);
  p=data;
  limit=data+size;
  while (p<=limit) {
    (*line)++;
    end=p;
    while (end<limit && *end!=10) end++;
    n=end-p;
    if (n && p[n-1]==13) n--;
    if (!n || *p!='+') {
      if (role && !ApAppendTurn(tok,seq,&used,role,msg,bytes,tmp)) break;
      bytes=0;
    }
    if (!n) {
      if (role==AP_ASK) break;
      if (role==AP_SAY && !ApStoreExample(s,seq,used)) break;
      used=role=0;
      if (end==limit) {
        ok=s->count>0;
        break;
      }
    } else {
      if (n<2 || p[1]!=9) break;
      if (*p=='U' && role!=AP_ASK) role=AP_ASK;
      else if (*p=='A' && role==AP_ASK) role=AP_SAY;
      else if (*p=='+' && role && bytes<AP_MSG_BYTES) msg[bytes++]=10;
      else break;
      if (n-2>AP_MSG_BYTES-bytes) break;
      MemCpy(msg+bytes,p+2,n-2);
      bytes+=n-2;
    }
    if (end==limit) p=limit;
    else p=end+1;
  }
  Free(tmp);
  Free(msg);
  if (!ok) ApReleaseSet(s);
  return ok;
}
#endif
