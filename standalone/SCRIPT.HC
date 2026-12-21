#ifndef AP_SCRIPT
#define AP_SCRIPT
#include "KJV.HC"

// Names are matched at the chapter number. A numbered book takes precedence
// over its unnumbered namesake. Ambiguous prefixes never select a book.
I64 ApBookAt(U8 *line,U8 *end)
{
  U8 name[64],candidate[64],*p,*q,*s;
  I64 i,n=0,found=-1,ord=0;
  p=end;
  while (p>line && ApFold(p[-1])==' ') p--;
  q=p;
  while (q>line && ApFold(q[-1])>='a') q--;
  if (q==p || p-q>=60) return -1;
  if (p-q==7 && StrIMatch("chapter",q)==q) {
    p=q;
    while (p>line && ApFold(p[-1])==' ') p--;
    q=p;
    while (q>line && ApFold(q[-1])>='a') q--;
    if (q==p || p-q>=60) return -1;
  }
  s=q;
  while (s>line && s[-1]==' ') s--;
  if (s>line && ApDigit(s[-1])) {
    if (s[-1]<'1' || s[-1]>'3' || s-line>1 && ApDigit(s[-2])) return -1;
    name[n++]=s[-1];
    ord=1;
  }
  while (q<p) name[n++]=ApFold(*q++);
  name[n]=0;
  if (!StrCmp(name,"ps") || !StrCmp(name,"psalm")) return 18;
  if (!StrCmp(name,"songs") || !StrCmp(name,"solomon")) return 21;
  if (!StrCmp(name,"mt")) return 39;
  if (!StrCmp(name,"mk")) return 40;
  if (!StrCmp(name,"lk")) return 41;
  if (!StrCmp(name+ord,"jn") || !StrCmp(name+ord,"jhn")) {
    if (!ord) return 42;
    return 61+name[0]-'1';
  }
  if (!StrCmp(name+ord,"kgs") && ord && name[0]!='3') return 10+name[0]-'1';
  if (!StrCmp(name+ord,"sam") && ord && name[0]!='3') return 8+name[0]-'1';
  if (n<3+ord || DefineCnt("ST_BIBLE_BOOKS")!=AP_BOOKS) return -1;
  for (i=0;i<AP_BOOKS;i++) {
    s=ApBookName(i);
    q=candidate;
    while (*s && q-candidate<63) {
      if (*s!=' ') *q++=ApFold(*s);
      s++;
    }
    *q=0;
    if (!StrCmp(candidate,name)) return i;
    if (!StrNCmp(candidate,name,n)) {
      if (found!=-1) found=-2;
      else found=i;
    }
  }
  return found;
}

U0 ApNoVerse(ApBible *b)
{
  ApForgetPassage(b);
  " I cannot find that passage in the installed KJV. Check the book, chapter and verse.\n";
}

Bool ApGuideRange(ApBible *b,U8 *ref,I64 *first,I64 *last)
{
  U8 *p=StrFirstOcc(ref,":");
  I64 book,c,n,finish;
  if (!p) return FALSE;
  while (p>ref && ApDigit(p[-1])) p--;
  book=ApBookAt(ref,p);
  if (book<0) return FALSE;
  c=ApNum(&p);
  if (*p++!=':') return FALSE;
  finish=n=ApNum(&p);
  if (*p=='-') {
    p++;
    finish=ApNum(&p);
  }
  *first=ApFindVerse(b,book,c,n);
  *last=ApFindVerse(b,book,c,finish);
  return !*p && *first>=0 && *last>=*first;
}

U8 *ApField(U8 **p,U8 *separator)
{
  U8 *start=*p,*q=StrFirstOcc(start,separator);
  if (q) {
    *q=0;
    *p=q+1;
  } else *p=start+StrLen(start);
  return start;
}

Bool ApGuide(ApBible *b)
{
  U8 *p,*q,*ref;
  I64 size=0,i,n=0;
  ApNote *note;
  if (!ApOpenBible(b)) return FALSE;
  if (b->guide) return b->entries>0;
  b->guide=FileRead("STUDY.TSV",&size);
  if (!b->guide || size<1 || size>32768) return FALSE;
  for (i=0;i<size;i++) {
    if (b->guide[i]==36 || !b->guide[i]) return FALSE;
    if (b->guide[i]=='\r') b->guide[i]=' ';
  }
  p=b->guide;
  while (*p && n<32) {
    q=ApField(&p,"\n");
    if (*q) {
      note=&b->notes[n++];
      ref=ApField(&q,"\t");
      note->tags=ApField(&q,"\t");
      note->reference=ApField(&q,"\t");
      note->reading=q;
      if (!*q || !*note->tags || !ApGuideRange(b,ref,&note->first,&note->last) ||
          !ApGuideRange(b,note->reference,&note->related,&note->end)) return FALSE;
    }
  }
  if (*p) return FALSE;
  b->entries=n;
  return n>0;
}

ApNote *ApStudy(ApBible *b,I64 verse)
{
  I64 i;
  ApNote *note;
  if (ApGuide(b))
    for (i=0;i<b->entries;i++) {
      note=&b->notes[i];
      if (verse>=note->first && verse<=note->last) return note;
    }
  return NULL;
}

ApNote *ApTopic(ApBible *b,U8 *words)
{
  I64 i,len,best=0;
  ApNote *hit=NULL;
  U8 *p,*q,tag[128];
  if (ApGuide(b))
    for (i=0;i<b->entries;i++) {
      p=b->notes[i].tags;
      while (*p) {
        q=StrFirstOcc(p,"|");
        if (!q) q=p+StrLen(p);
        len=q-p;
        if (len>best && len<125) {
          tag[0]=' ';
          MemCpy(tag+1,p,len);
          tag[len+1]=' ';
          tag[len+2]=0;
          if (StrMatch(tag,words)) {
            best=len;
            hit=&b->notes[i];
          }
        }
        p=q;
        if (*p) p++;
      }
    }
  return hit;
}

// A chapter or long range can be read in pages. Never cross a book boundary.
U0 ApPassage(ApBible *b,I64 first,I64 last)
{
  I64 i;
  ApVerse *v;
  ApNote *note;
  if (first<0 || last<first || last>=b->count ||
      b->v[first].book!=b->v[last].book) {
    ApNoVerse(b);
    return;
  }
  b->choices.count=0;
  b->last=first;
  b->pending=last;
  for (i=first;i<=last && i<first+8;i++) {
    if (i!=first && ApEscape) break;
    v=&b->v[i];
    " %s %d:%d (KJV)\n%s\n",ApBookName(v->book),v->chapter,v->number,v->text;
    b->through=i;
    Yield;
  }
  if (i<=last) "Say next to keep reading.\n";
  note=ApStudy(b,first);
  if (note) "My reading: %s\nSee also %s.\n",note->reading,note->reference;
}

#include "SEARCH.HC"

I64 ApRangeMark(U8 *p)
{
  if (*p=='-') return 1;
  if (*p==0xE2 && p[1]==0x80 && (p[2]==0x93 || p[2]==0x94)) return 3;
  if (StrIMatch("to ",p)==p) return 3;
  return 0;
}

Bool ApReference(ApBible *b,U8 *line)
{
  U8 *p=line,*mark;
  I64 book,c,n,last,finish,start,end_chapter,range;
  Bool unknown=FALSE;
  while (*p) {
    if (!ApDigit(*p)) p++;
    else {
      mark=p;
      c=ApNum(&p);
      book=ApBookAt(line,mark);
      if (book<0 && *p==':' && ApDigit(p[1]) && mark>line) unknown=TRUE;
      if (book>=0) {
        ApForgetPassage(b);
        while (*p==' ') p++;
        if (*p==':' || StrIMatch("verse ",p)==p) {
          if (*p==':') p++;
          else p+=6;
          while (*p==' ') p++;
          n=last=ApNum(&p);
          end_chapter=c;
          mark=p;
          while (*p==' ') p++;
          range=ApRangeMark(p);
          if (range) {
            p+=range;
            while (*p==' ') p++;
            last=ApNum(&p);
            if (*p==':') {
              end_chapter=last;
              p++;
              while (*p==' ') p++;
              last=ApNum(&p);
            }
          } else p=mark;
          if (*p==':' || *p==',' || ApRangeMark(p) || ApFold(*p)>='a') {
            " Please give one verse or a continuous range within one book.\n";
            return TRUE;
          }
          start=ApFindVerse(b,book,c,n);
          finish=ApFindVerse(b,book,end_chapter,last);
        } else {
          start=finish=ApFindVerse(b,book,c,1);
          if (start>=0)
            while (finish+1<b->first[book+1] && b->v[finish+1].chapter==c) finish++;
        }
        if (!b->count) " I cannot verify ::/Misc/Bible.TXT.Z and the installed book table.\n";
        else ApPassage(b,start,finish);
        return TRUE;
      }
    }
  }
  if (unknown && (StrIMatch("show ",line)==line || StrIMatch("bible",line) ||
      StrIMatch("kjv",line) || StrIMatch("verse",line))) {
    " Which book do you mean? Give its full name with the chapter and verse.\n";
    return TRUE;
  }
  return FALSE;
}

I64 ApHowMany(U8 *words)
{
  U8 *p=words;
  if (StrMatch(" two ",words)) return 2;
  if (StrMatch(" three ",words)) return 3;
  if (StrMatch(" four ",words)) return 4;
  if (StrMatch(" five ",words)) return 5;
  while (*p && !ApDigit(*p)) p++;
  if (*p) return ClampI64(ApNum(&p),1,8);
  if (StrMatch(" verses ",words)) return 2;
  return 1;
}

#include "CLUES.HC"

Bool ApScripture(ApBible *b,U8 *line)
{
  U8 words[260],copy[256],*q,*end,*quote;
  I64 i,j,n,last,finish;
  Bool scripture,prior,after,topic,spans;
  U8 *wanted=NULL;
  ApNote *note;
  if (StrLen(line)>255) return FALSE;
  ApWords(words,line);
  scripture=StrMatch(" bible ",words) || StrMatch(" kjv ",words) ||
            StrMatch(" scripture ",words) || StrMatch(" verse ",words) ||
            StrMatch(" verses ",words);
  if (ApReference(b,line) || ApChoosePassage(b,words)) return TRUE;
  if (b->count && b->last>=0) {
    if (StrMatch(" related ",words) || StrMatch(" see also ",words)) {
      note=ApStudy(b,b->last);
      if (note) ApPassage(b,note->related,note->end);
      else " I have no cross-reference for this passage.\n";
      return TRUE;
    }
    if (ApRepeatVerse(b,words)) return TRUE;
    prior=StrMatch(" before ",words) || StrMatch(" previous ",words) || StrMatch(" preceding ",words);
    after=StrMatch(" after ",words) || StrMatch(" next ",words) || StrMatch(" following ",words);
    if ((prior || after) && (scripture || ApPageWords(words) || !StrCmp(words," next ") ||
        !StrCmp(words," previous ") || StrMatch(" it ",words))) {
      n=ApHowMany(words);
      if (!StrCmp(words," next ") && b->pending>b->through) {
        ApPassage(b,b->through+1,b->pending);
        return TRUE;
      }
      if (prior) ApPassage(b,b->last-n,b->last-1);
      else ApPassage(b,b->through+1,b->through+n);
      return TRUE;
    }
    if ((StrMatch(" explain ",words)==words && (scripture || StrMatch(" contrast ",words) || StrMatch(" passage ",words))) ||
        !StrCmp(words," explain it ") || !StrCmp(words," explain ") ||
        !StrCmp(words," explain the scene ")) {
      if (ApStudy(b,b->last)) ApPassage(b,b->last,b->through);
      else " I have no study note here. Shall we read the previous verse?\n";
      return TRUE;
    }
  }
  if (!StrCmp(words," next ") || !StrCmp(words," previous ")) {
    " Which passage shall I continue?\n";
    return TRUE;
  }
  if (StrMatch(" who ",words)==words && !StrFirstOcc(line,"\"")) {
    i=ApFindClues(b,words);
    if (i>=0) {
      " I found one verse containing those clues.\n";
      ApPassage(b,i,i);
      return TRUE;
    }
  }
  topic=StrMatch(" who was ",words)==words || StrMatch(" who is ",words)==words ||
        StrMatch(" tell me about ",words)==words;
  if (!topic && !scripture && StrMatch(" where ",words)!=words &&
      StrMatch(" find ",words)!=words) return FALSE;
  StrCpy(copy,line);
  quote=StrFirstOcc(copy,"\"");
  end=NULL;
  if (quote) end=StrFirstOcc(quote+1,"\"");
  if (end && end>quote+1) {
    *end=0;
    ApWords(words,quote+1);
  }
  if (!ApOpenBible(b)) {
    if (scripture) " I cannot verify the installed KJV. Check ::/Misc/Bible.TXT.Z.\n";
    return scripture;
  }
  if (!end && (topic || scripture)) {
    note=ApTopic(b,words);
    if (note) {
      ApPassage(b,note->first,note->last);
      return TRUE;
    }
    if (topic && !scripture) return FALSE;
  }
  if (!end) {
    wanted=StrMatch(" the words ",words);
    if (wanted) wanted+=10;
    else {
      wanted=StrMatch(" the phrase ",words);
      if (wanted) wanted+=11;
    }
  }
  q=words;
  if (wanted && wanted[1]) q=wanted;
  n=0;
  for (i=1;q[i];i++) if (q[i]==' ') n++;
  while (*q && (n>=3 || (end || wanted && q==wanted) && n>0)) {
    spans=end || (wanted && q==wanted);
    i=ApMatchWords(b,q,0,&last,spans);
    if (i>=0) {
      j=ApMatchWords(b,q,i+1,&finish,spans);
      if (j<0) {
        if (wanted && q!=wanted)
          " The full wording differs. I found only the ending of your phrase.\n";
        ApPassage(b,i,last);
        return TRUE;
      }
      if (scripture || end || wanted) {
        if (wanted && q!=wanted)
          " The full wording differs. More than one verse has that ending.\n";
        ApRememberMatches(b,q,spans,i,last,j,finish);
        return TRUE;
      }
      return FALSE;
    }
    if (end) break;
    q=StrFirstOcc(q+1," ");
    if (!q) break;
    n--;
  }
  if ((end && scripture) || wanted) {
    ApForgetPassage(b);
    " I cannot find that wording in the installed KJV. Try fewer words.\n";
    return TRUE;
  }
  if (scripture) " Give me a book and chapter, or put a few words of the passage in quotes.\n";
  return scripture;
}
#endif
