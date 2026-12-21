#include "KJV.HC"

// Each record carries the book (zero based), chapter, verse, line, offset,
// length and a fingerprint of the bytes Apostate would quote.
U0 ApVerseAudit()
{
  ApBible b;
  I64 i,j,len,t=GetTSC,heap=TaskMemUsed;
  I64 size=AP_VERSES*7*sizeof(I64),*rows,*r,got=0;
  U8 *readback=NULL,*name;
  U64 h;
  ApVerse *v;
  if (FileFind("VERSES.BIN")) {
    "Archive VERSES.BIN first.\n";
    return;
  }
  MemSet(&b,0,sizeof(ApBible));
  if (!ApOpenBible(&b)) {
    "Could not verify the installed KJV and book table.\n";
    return;
  }
  "KJV %d verses, %d ticks at %d Hz, task heap change %d bytes\n",
     b.count,GetTSC-t,cnts.time_stamp_freq,TaskMemUsed-heap;
  rows=MAlloc(size);
  for (i=0;i<b.count;i++) {
    v=&b.v[i];
    if (ApFindVerse(&b,v->book,v->chapter,v->number)!=i) break;
    len=StrLen(v->text);
    h=0xCBF29CE484222325;
    for (j=0;j<len;j++) h=(h^v->text[j])*0x100000001B3;
    r=rows+i*7;
    r[0]=v->book;
    r[1]=v->chapter;
    r[2]=v->number;
    r[3]=v->line;
    r[4]=v->text-b.data;
    r[5]=len;
    r[6]=h;
    if (!(i&255)) Yield;
  }
  if (i==b.count && FileWrite("VERSES.BIN",rows,size))
    readback=FileRead("VERSES.BIN",&got);
  if (readback && got==size && !MemCmp(readback,rows,size))
    "Verified %d verse records in VERSES.BIN\n",i;
  else
    "Could not verify the index at row %d.\n",i;
  name=BibleLine2Verse(31735);
  if (name) "BibleLine2Verse(31735) returned %s\n",name;
  Free(name);
  Free(readback);
  Free(rows);
  ApCloseBible(&b);
}
ApVerseAudit;
