#ifndef AP_GUIDE
#define AP_GUIDE

// Both inputs have a trailing space. Match consecutive words and allow
// one edit in one word of a title with at least two words.
Bool ApNearTitle(U8 *title,U8 *words)
{
  U8 first[80],second[80],*p,*q;
  I64 count=0,edits=0,n,m;
  while (*title && *words) {
    p=StrFirstOcc(title," ");
    q=StrFirstOcc(words," ");
    if (!p || !q) return FALSE;
    n=p-title;
    m=q-words;
    if (n!=m || MemCmp(title,words,n)) {
      if (++edits>1 || n>=sizeof(first) || m>=sizeof(second)) return FALSE;
      MemCpy(first,title,n);
      MemCpy(second,words,m);
      first[n]=second[m]=0;
      if (!ApNear(second,first)) return FALSE;
    }
    count++;
    title=p+1;
    words=q+1;
  }
  return !*title && count>=2 && edits==1;
}

I64 ApTitleScore(U8 *title,U8 *words,Bool near)
{
  U8 *p=words;
  I64 length;
  if (!title) return 0;
  length=MinI64(9,StrLen(title)/5);
  if (StrMatch(title,words)) return 90+length;
  if (near && StrFirstOcc(title+1," ")[1])
    while (p && p[1]) {
      if (ApNearTitle(title+1,p+1)) return 60+length;
      p=StrFirstOcc(p+1," ");
    }
  return 0;
}

U8 *ApReadIndexed(ApSource *s)
{
  I64 size=0;
  U8 *text=FileRead(s->path,&size);
  if (text && size==s->size && ApBytes(text,size)==s->fingerprint) return text;
  Free(text);
  return NULL;
}

Bool ApUseSource(ApLibrary *a,ApSource *s,I64 line)
{
  U8 *text=ApReadIndexed(s);
  if (!text) return FALSE;
  Free(text);
  a->recent=s;
  a->recent_line=line;
  return TRUE;
}

// Copy the words and visible link labels from a manual. Discard link
// targets and decline lines with macros or unsupported markup.
Bool ApGuideLine(U8 *out,U8 *p,I64 size)
{
  U8 *limit=p+size,*end,*start=out,*label,*last;
  if (size>1024) return FALSE;
  while (p<limit) {
    if (*p=='\d') {
      p++;
      end=StrFirstOcc(p,"\d");
      if (!end || end>=limit || end-p<2 || (end-p>2 && p[2]!=',')) return FALSE;
      if (!StrNCmp(p,"LK,\"",4)) {
        label=p+4;
        last=StrFirstOcc(label,"\"");
        if (!last || last>=end || (last+1!=end && last[1]!=',')) return FALSE;
        while (label<last) {
          if (*label<32 || *label>126 || *label=='\\' || out-start>=255) return FALSE;
          *out++=*label++;
        }
      } else if (StrNCmp(p,"FG",2) && StrNCmp(p,"BG",2) && StrNCmp(p,"ID",2) &&
                 StrNCmp(p,"WW",2)) return FALSE;
      p=end+1;
    } else {
      if (*p=='\r' && p+1==limit) break;
      if (out-start>=255) return FALSE;
      if (*p=='\t') *out++=' ';
      else if (*p>=32 && *p<=126) *out++=*p;
      else return FALSE;
      p++;
    }
  }
  *out=0;
  return out>start;
}

I64 ApGuideExcerpt(U8 *text,U8 *phrase,U8 *reply)
{
  U8 line[256],words[259],*p=text,*end;
  I64 n=1,match=0;
  while (*p) {
    end=StrFirstOcc(p,"\n");
    if (!end) end=p+StrLen(p);
    if (ApGuideLine(line,p,end-p)) {
      ApWords(words,line);
      if (StrMatch(phrase,words)) {
        if (match) return -1;
        match=n;
        StrCpy(reply,line);
      }
    }
    if (!*end) break;
    p=end+1;
    n++;
    if (!(n&63)) Yield;
  }
  return match;
}

Bool ApGuideFollow(ApLibrary *a,ApSource *s,I64 line,U8 *words)
{
  U8 *topic=NULL,*text,quote[256],*prefix=" what does it say about ";
  I64 match;
  Bool action=StrMatch(" read ",words) || StrMatch(" open ",words) ||
    StrMatch(" show ",words) || StrMatch(" link ",words);
  Bool reference=StrMatch(" it ",words) || StrMatch(" that ",words) ||
    StrMatch(" the manual ",words) || StrMatch(" the guide ",words);
  Bool without=StrMatch(" without running it ",words) || StrMatch(" without running that ",words);
  Bool repeat=(action && reference && StrMatch(" again ",words)) ||
    (action && reference && without);
  if (StrMatch(prefix,words)!=words) prefix=" what does the guide say about ";
  if (StrMatch(prefix,words)!=words) prefix=" what does the manual say about ";
  if (StrMatch(prefix,words)==words) topic=words+StrLen(prefix)-1;
  if (!repeat && !topic) return FALSE;
  if (!s) {
    " Which installed guide or source do you mean?\n";
    return TRUE;
  }
  text=ApReadIndexed(s);
  if (!text) {
    " That source changed. Reopen chat to rebuild the index.\n";
    return TRUE;
  }
  a->recent=s;
  a->recent_line=line;
  if (topic && s->kind==AP_MANUAL) {
    match=0;
    if (StrLen(topic)>=7) match=ApGuideExcerpt(text,topic,quote);
    if (match>0) {
      " From the installed guide\n%s\n",quote;
      a->recent_line=line=match;
    } else if (match<0) " More than one line matches. Give me a longer phrase.\n";
    else " I could not find that phrase on a plain line in this guide.\n";
  } else if (topic) " The last source was %s. Choose a manual to search its text.\n",s->name;
  else if (without && s->kind==AP_EXAMPLE && ApExport("Ed")) {
    " To read the file at the HolyC prompt, type\nEd(\"%s\");\n",s->path;
  } else " Here is %s again.\n",s->name;
  Free(text);
  ApLink(s,line);
  return TRUE;
}

#endif
