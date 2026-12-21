#ifndef AP_KJV
#define AP_KJV
#define AP_VERSES 31102
#define AP_BOOKS 66

// Terry A. Davis's GodBible book names and one-based line table come from
// the running OS. One line may contain several chapter:verse markers.
class ApVerse
{
  U8 *text;
  I32 line,key;
  U16 chapter;
  U8 number,book;
};

class ApNote
{
  I64 first,last,related,end;
  U8 *tags,*reference,*reading;
};

class ApBibleChoices
{
  I64 first[2],last[2],count;
  U8 words[260];
  Bool spans;
};

class ApBible
{
  ApBibleChoices choices;
  ApNote notes[32];
  U8 *guide;
  I64 entries;
  U8 *data,*words;
  ApVerse *v;
  I64 first[67],count,last,through,pending;
  Bool tried;
};

U0 ApForgetPassage(ApBible *b)
{
  b->last=b->through=b->pending=-1;
  b->choices.count=0;
}

U0 ApCloseBible(ApBible *b)
{
  Free(b->guide);
  Free(b->v);
  Free(b->data);
  Free(b->words);
  MemSet(b,0,sizeof(ApBible));
}

U8 *ApBookName(I64 i)
{
  return DefineSub(i,"ST_BIBLE_BOOKS");
}

Bool ApDigit(U8 ch)
{
  return ch>='0' && ch<='9';
}

I64 ApNum(U8 **cursor)
{
  I64 n=0;
  U8 *p=*cursor;
  while (ApDigit(*p)) {
    if (n<1000) n=n*10+*p-'0';
    p++;
  }
  *cursor=p;
  return n;
}

U8 ApFold(U8 ch)
{
  if (ch>='A' && ch<='Z') return ch+32;
  if (ch>='a' && ch<='z' || ApDigit(ch)) return ch;
  return ' ';
}

// One space on each side makes word boundaries explicit in phrase searches.
U8 *ApWords(U8 *out,U8 *text)
{
  I64 ch;
  *out++=' ';
  while (*text) {
    ch=ApFold(*text++);
    if (ch!=' ' || out[-1]!=' ') *out++=ch;
  }
  if (out[-1]!=' ') *out++=' ';
  *out=0;
  return out;
}

Bool ApBookTable()
{
  I64 i;
  U8 *p;
  U64 h=0xCBF29CE484222325;
  if (DefineCnt("ST_BIBLE_BOOKS")!=AP_BOOKS ||
      DefineCnt("ST_BIBLE_BOOK_LINES")!=AP_BOOKS+1) return FALSE;
  for (i=0;i<2*AP_BOOKS+1;i++) {
    if (i<AP_BOOKS) p=ApBookName(i);
    else p=DefineSub(i-AP_BOOKS,"ST_BIBLE_BOOK_LINES");
    if (!p) return FALSE;
    while (*p) h=(h^*p++)*0x100000001B3;
    h*=0x100000001B3;
  }
  return h==0x2D7179CA7BF3D869;
}

Bool ApIndexBible(ApBible *b)
{
  I64 size=0,i,book,line=1,next,chapter,number,chapters=0;
  U8 *p,*q,*end,*out,*mark;
  U64 id=0xCBF29CE484222325;
  ApVerse *v;
  if (!ApBookTable) return FALSE;
  b->data=FileRead("::/Misc/Bible.TXT.Z",&size);
  if (!b->data || size!=4345143) return FALSE;
  for (i=0;i<size;i++) id=(id^b->data[i])*0x100000001B3;
  if (id!=0x4D1282113E9D42C1) return FALSE;

  b->v=CAlloc(sizeof(ApVerse)*AP_VERSES);
  b->words=out=MAlloc(size+3*AP_VERSES+1);
  if (!b->v || !out) return FALSE;
  p=b->data;
  for (book=0;book<AP_BOOKS;book++) {
    b->first[book]=b->count;
    next=Str2I64(DefineSub(book+1,"ST_BIBLE_BOOK_LINES"));
    if (next<=line) return FALSE;
    chapter=number=0;
    end=NULL;
    while (*p && line<next) {
      if (*p=='\n') line++;
      if (*p=='E' && !StrNCmp(p,"End of the Project Gutenberg",28)) end=p;
      if (!ApDigit(*p)) p++;
      else {
        mark=p;
        i=ApNum(&p);
        if (*p==':' && ApDigit(p[1])) {
          if (end || b->count>=AP_VERSES) return FALSE;
          if (i==chapter+1) {
            chapter=i;
            chapters++;
            number=0;
          }
          if (!chapter || chapter!=i) return FALSE;
          p++;
          number++;
          if (ApNum(&p)!=number || *p>32) return FALSE;
          q=mark;
          while (q>b->data && q[-1]<=32) q--;
          *q=0;
          v=&b->v[b->count++];
          v->line=line;
          v->book=book;
          v->chapter=chapter;
          v->number=number;
          while (*p && *p<=32) {
            if (*p=='\n') line++;
            p++;
          }
          v->text=p;
        }
      }
    }
    if (line!=next || !chapter) return FALSE;
    if (!end) end=p;
    while (end>b->data && end[-1]<=32) end--;
    *end=0;
    Yield;
  }
  b->first[AP_BOOKS]=b->count;
  if (b->count!=AP_VERSES || chapters!=1189) return FALSE;
  for (i=0;i<b->count;i++) {
    v=&b->v[i];
    if (!*v->text) return FALSE;
    v->key=out-b->words;
    out=ApWords(out,v->text);
    *out++='|';
  }
  *out=0;
  ApForgetPassage(b);
  return TRUE;
}

Bool ApOpenBible(ApBible *b)
{
  if (!b->tried) {
    if (!ApIndexBible(b)) ApCloseBible(b);
    b->tried=TRUE;
  }
  return b->count==AP_VERSES;
}

I64 ApFindVerse(ApBible *b,I64 book,I64 chapter,I64 number)
{
  I64 lo,hi,i;
  ApVerse *v;
  if (book<0 || book>=AP_BOOKS || !ApOpenBible(b)) return -1;
  lo=b->first[book];
  hi=b->first[book+1];
  while (lo<hi) {
    i=(lo+hi)/2;
    v=&b->v[i];
    if (v->chapter==chapter && v->number==number) return i;
    if (v->chapter<chapter || v->chapter==chapter && v->number<number)
      lo=i+1;
    else hi=i;
  }
  return -1;
}

I64 ApWordVerse(ApBible *b,U8 *hit,I64 lo)
{
  I64 hi=b->count,i;
  while (lo+1<hi) {
    i=(lo+hi)/2;
    if (b->words+b->v[i].key<=hit) lo=i;
    else hi=i;
  }
  return lo;
}

I64 ApPhrase(ApBible *b,U8 *words,I64 from=0)
{
  U8 *hit;
  if (!words[1] || from<0 || !ApOpenBible(b) || from>=b->count) return -1;
  hit=StrMatch(words,b->words+b->v[from].key);
  if (!hit) return -1;
  return ApWordVerse(b,hit,from);
}
#endif
