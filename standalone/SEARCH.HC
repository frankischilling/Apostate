#ifndef AP_SCRIPTURE_SEARCH
#define AP_SCRIPTURE_SEARCH

// Walk the normalized verse keys and skip their separator only between
// words. Never join the end of one book to the start of another.
I64 ApSpan(ApBible *b,U8 *words,I64 from,I64 *last)
{
  U8 head[260],*space,*hit,*p,*q,*cursor;
  I64 width,first=from,end;
  if (from<0 || !ApOpenBible(b) || from>=b->count || !words[1]) return -1;
  space=StrFirstOcc(words+1," ");
  if (!space) return -1;
  width=space-words+1;
  if (width>=sizeof(head)) return -1;
  MemCpy(head,words,width);
  head[width]=0;
  cursor=b->words+b->v[from].key;
  while (hit=StrMatch(head,cursor)) {
    first=ApWordVerse(b,hit,first);
    end=first;
    p=hit+1;
    q=words+1;
    while (*q && *p==*q) {
      q++;
      p++;
      if (q[-1]==' ' && *q && *p=='|') {
        if (end+1>=b->count || end+1-first>=8 ||
            b->v[end+1].book!=b->v[first].book) break;
        ++end;
        p=b->words+b->v[end].key+1;
      }
    }
    if (!*q) {
      *last=end;
      return first;
    }
    cursor=hit+1;
  }
  return -1;
}

I64 ApMatchWords(ApBible *b,U8 *words,I64 from,I64 *last,Bool spans)
{
  if (spans) return ApSpan(b,words,from,last);
  *last=ApPhrase(b,words,from);
  return *last;
}

U0 ApMatchLabel(ApBible *b,I64 first,I64 last)
{
  ApVerse *v=&b->v[first],*end=&b->v[last];
  "%s %d:%d",ApBookName(v->book),v->chapter,v->number;
  if (last>first) " through %d:%d",end->chapter,end->number;
}

U0 ApShowMatches(ApBible *b)
{
  ApBibleChoices *choices=&b->choices;
  if (choices->count==1) {
    " One more match: ";
    ApMatchLabel(b,choices->first[0],choices->last[0]);
    ". Say first to read it.\n";
    return;
  }
  " I find those words in ";
  ApMatchLabel(b,choices->first[0],choices->last[0]);
  " and ";
  ApMatchLabel(b,choices->first[1],choices->last[1]);
  ". Which passage do you mean?\nSay first, second or more matches.\n";
}

U0 ApRememberMatches(ApBible *b,U8 *words,Bool spans,I64 first,I64 last,I64 other,I64 end)
{
  ApBibleChoices *choices=&b->choices;
  ApForgetPassage(b);
  choices->count=2;
  choices->first[0]=first;
  choices->first[1]=other;
  choices->last[0]=last;
  choices->last[1]=end;
  choices->spans=spans;
  StrCpy(choices->words,words);
  ApShowMatches(b);
}

Bool ApChoosePassage(ApBible *b,U8 *words)
{
  ApBibleChoices *choices=&b->choices;
  I64 pick=-1,i,j;
  Bool more=!StrCmp(words," more matches ") || !StrCmp(words," show more matches ") ||
    !StrCmp(words," next matches ");
  if (!StrCmp(words," first match ") || !StrCmp(words," read the first match ") ||
      (choices->count && (!StrCmp(words," first ") || !StrCmp(words," the first one "))))
    pick=0;
  else if (!StrCmp(words," second match ") || !StrCmp(words," read the second match ") ||
      (choices->count && (!StrCmp(words," second ") || !StrCmp(words," the second one "))))
    pick=1;
  if (!more && pick<0) {
    choices->count=0;
    return FALSE;
  }
  if (!choices->count) {
    " Which KJV phrase shall I search for first?\n";
    return TRUE;
  }
  if (!more) {
    if (pick>=choices->count) " Only one match is on this page. Say first to read it.\n";
    else ApPassage(b,choices->first[pick],choices->last[pick]);
    return TRUE;
  }
  i=ApMatchWords(b,choices->words,choices->first[choices->count-1]+1,&j,choices->spans);
  if (i<0) {
    " There are no more matches for those words.\n";
    return TRUE;
  }
  choices->first[0]=i;
  choices->last[0]=j;
  i=ApMatchWords(b,choices->words,i+1,&j,choices->spans);
  choices->count=1;
  if (i>=0) {
    choices->count=2;
    choices->first[1]=i;
    choices->last[1]=j;
  }
  ApShowMatches(b);
  return TRUE;
}

#endif
