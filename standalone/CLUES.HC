// Accept short navigation requests after a passage. Do not treat
// "next two trains" as a request to turn a page.
Bool ApPageWords(U8 *words)
{
  U8 *p=words,*q,word[32];
  while (*p) {
    while (*p==' ') p++;
    if (!*p) break;
    q=p;
    while (*q && *q!=' ') q++;
    if (q-p>26) return FALSE;
    word[0]=' ';
    MemCpy(word+1,p,q-p);
    word[1+q-p]=' ';
    word[2+q-p]=0;
    if (!StrMatch(word," now please show read me us give then and the one two three four five six seven eight 1 2 3 4 5 6 7 8 before after previous next following preceding line lines more ")) return FALSE;
    p=q;
  }
  return TRUE;
}

Bool ApSameBook(ApBible *b,U8 *w)
{
  U8 name[72],*p;
  I64 i,best=0,book=-1;
  for (i=0;i<AP_BOOKS;i++) {
    p=ApBookName(i);
    if (StrLen(p)>64) return FALSE;
    ApWords(name,p);
    if (StrMatch(name,w) && StrLen(name)>best) {
      best=StrLen(name);
      book=i;
    }
  }
  return book<0 || book==b->v[b->last].book;
}

// Require at least three distinct content words in a single verse.
// Never turn a word match into an unsupported claim about the speaker.
I64 ApFindClues(ApBible *b,U8 *w)
{
  U8 term[8][36],*p=w,*q,*r,*end;
  I64 n=0,i,j,found=-1;
  while (*p) {
    while (*p==' ') p++;
    if (!*p) break;
    q=p;
    while (*q && *q!=' ') q++;
    if (q-p>32 || n==8) return -1;
    if (q-p>=4) {
      term[n][0]=' ';
      MemCpy(term[n]+1,p,q-p);
      term[n][1+q-p]=' ';
      term[n][2+q-p]=0;
      if (!StrMatch(term[n]," what where when which whose that were have does with give made about from then this into your their they them tell came said asked says bible verse words passage called ")) {
        for (j=0;j<n && StrCmp(term[j],term[n]);j++);
        if (j==n) n++;
      }
    }
    p=q;
  }
  if (n<3 || !ApOpenBible(b)) return -1;
  i=ApPhrase(b,term[0]);
  while (i>=0) {
    p=b->words+b->v[i].key;
    end=StrFirstOcc(p,"|");
    if (!end) return -1;
    *end=0;
    for (j=1;j<n;j++) {
      r=StrMatch(term[j],p);
      if (!r) break;
    }
    *end='|';
    if (j==n) {
      if (found>=0) return -1;
      found=i;
    }
    i=ApPhrase(b,term[0],i+1);
  }
  return found;
}

Bool ApRepeatVerse(ApBible *b,U8 *w)
{
  if ((StrMatch(" exact ",w) && (StrMatch(" line ",w) || StrMatch(" words ",w) ||
      StrMatch(" verse ",w))) || StrMatch(" read it again ",w) ||
      (StrMatch(" where can i read ",w)==w && (StrMatch(" it ",w) ||
       StrMatch(" that ",w) || StrMatch(" the passage ",w) ||
       StrMatch(" the request ",w) || StrMatch(" the story ",w) ||
       StrMatch(" the verse ",w) || StrMatch(" the reply ",w))) ||
      StrMatch(" what is the reference ",w)==w ||
      !StrCmp(w," quote it ") || !StrCmp(w," repeat that passage ")) {
    if (!ApSameBook(b,w)) {
      " Which chapter and verse do you mean in that book?\n";
      return TRUE;
    }
    ApPassage(b,b->last,b->through);
    return TRUE;
  }
  return FALSE;
}
