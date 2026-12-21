#ifndef AP_FACTS
#define AP_FACTS

// These notes belong to one chat task. Never write them to the source index.
class ApFact
{
  U8 label[48],value[80];
  Bool place;
};

class ApFacts
{
  ApFact notes[8];
  I64 count;
  Bool recent;
};

Bool ApPhrase(U8 *s,I64 limit)
{
  I64 n=StrLen(s),i;
  if (!n || n>=limit || *s==' ' || s[n-1]==' ') return FALSE;
  for (i=0;i<n;i++)
    if (ApFold(s[i])==' ' && s[i]!=' ' && s[i]!=39 && s[i]!='-') return FALSE;
  return TRUE;
}

I64 ApFactFind(ApFacts *a,U8 *key,Bool place)
{
  I64 i;
  for (i=0;i<a->count;i++)
    if (a->notes[i].place==place && !StrICmp(key,a->notes[i].label)) return i;
  return -1;
}

// Put a new or revised fact first. The oldest entry leaves a full list.
Bool ApFactPut(ApFacts *a,U8 *key,U8 *value,Bool place)
{
  I64 i=ApFactFind(a,key,place);
  if (!ApPhrase(key,48) || !ApPhrase(value,80) ||
      !StrNICmp(value,"not ",4) || StrIMatch(" or ",value) ||
      StrIMatch(" and ",value)) return FALSE;
  if (i<0) {
    if (a->count<8) a->count++;
    i=a->count-1;
  }
  while (i>0) {
    MemCpy(&a->notes[i],&a->notes[i-1],sizeof(ApFact));
    i--;
  }
  MemSet(&a->notes[0],0,sizeof(ApFact));
  StrCpy(a->notes[0].label,key);
  StrCpy(a->notes[0].value,value);
  a->notes[0].place=place;
  a->recent=TRUE;
  return TRUE;
}

U8 *ApFactStart(U8 *s,U8 *prefix)
{
  if (StrIMatch(prefix,s)==s) return s+StrLen(prefix);
  return NULL;
}

Bool ApPreposition(U8 *s)
{
  return ApFactStart(s,"at ") || ApFactStart(s,"on ") || ApFactStart(s,"to ") ||
    ApFactStart(s,"in ") || ApFactStart(s,"near ") ||
    ApFactStart(s,"by ") || ApFactStart(s,"under ");
}

Bool ApFactState(ApFacts *a,U8 *s)
{
  U8 *key,*value,*end,*p,where[80];
  I64 n;
  if (p=ApFactStart(s,"sorry, ")) s=p;
  if (p=ApFactStart(s,"actually, ")) s=p;
  if (value=ApFactStart(s,"i meant ")) {
    if (!a->recent || !a->count || !ApPhrase(value,80) ||
        StrIMatch(" or ",value) || StrIMatch(" and ",value)) return FALSE;
    if (a->notes[0].place && !ApPreposition(value)) {
      p=a->notes[0].value;
      end=StrFirstOcc(p," ");
      if (!end || (end-p)+1+StrLen(value)>=80) return FALSE;
      n=end-p+1;
      MemCpy(where,p,n);
      StrCpy(where+n,value);
      value=where;
    }
    MemSet(a->notes[0].value,0,80);
    StrCpy(a->notes[0].value,value);
    return TRUE;
  }
  if (key=ApFactStart(s,"my ")) {
    end=StrIMatch(" is ",key);
    if (!end) return FALSE;
    *end=0;
    return ApFactPut(a,key,end+4,FALSE);
  }
  if (key=ApFactStart(s,"i ")) {
    end=StrFirstOcc(key," ");
    if (!end) return FALSE;
    *end++=0;
    n=StrLen(key);
    if (n<4 || StrICmp(key+n-2,"ed")) return FALSE;
    if (!ApPreposition(end)) return FALSE;
    return ApFactPut(a,key,end,TRUE);
  }
  return FALSE;
}

I64 ApPlaceFind(ApFacts *a,U8 *verb)
{
  I64 i;
  U8 key[52];
  if (!ApPhrase(verb,45) || StrFirstOcc(verb," ")) return -1;
  StrPrint(key,"%sed",verb);
  i=ApFactFind(a,key,TRUE);
  if (i>=0) return i;
  if (verb[StrLen(verb)-1]!='e') return -1;
  StrPrint(key,"%sd",verb);
  return ApFactFind(a,key,TRUE);
}

U0 ApFactShow(ApFact *f)
{
  if (f->place) " You said you %s %s.\n",f->label,f->value;
  else " You said your %s is %s.\n",f->label,f->value;
}

// Parse into a copy. A sentence we cannot understand must not change
// the facts we already have. Only a direct follow-up may revise "it".
Bool ApConversation(ApFacts *a,U8 *line)
{
  U8 copy[256],*s,*key,*next,previous[48];
  I64 i,n=StrLen(line),parts=0;
  Bool question,prior=a->recent,show_two=FALSE;
  ApFacts trial;
  a->recent=FALSE;
  if (!n || n>255) return FALSE;
  StrCpy(copy,line);
  question=copy[n-1]=='?';
  if (question || copy[n-1]=='.') copy[n-1]=0;
  s=copy;
  key=ApFactStart(s,"what is my ");
  if (!key) key=ApFactStart(s,"what was my ");
  if (!key) key=ApFactStart(s,"what was the ");
  if (!key) key=ApFactStart(s,"what is the ");
  if (!key) key=ApFactStart(s,"who is my ");
  if (key) {
    i=ApFactFind(a,key,FALSE);
    if (i<0 && !StrIMatch(" my ",s)) return FALSE;
  } else if (key=ApFactStart(s,"where did i ")) {
    if (!ApPhrase(key,45) || StrFirstOcc(key," ")) return FALSE;
    i=ApPlaceFind(a,key);
  } else if (!StrICmp(s,"what was it") || !StrICmp(s,"say it again")) {
    if (!prior || !a->count) return FALSE;
    i=0;
  } else {
    if (question) return FALSE;
    MemCpy(&trial,a,sizeof(ApFacts));
    trial.recent=prior;
    previous[0]=0;
    while (*s) {
      if (++parts>2) return FALSE;
      next=StrFirstOcc(s,".");
      if (next) {
        if (next[1]!=' ') return FALSE;
        *next=0;
        next+=2;
      }
      if (!ApFactState(&trial,s)) return FALSE;
      if (previous[0] && StrICmp(previous,trial.notes[0].label)) show_two=TRUE;
      if (!next) break;
      StrCpy(previous,trial.notes[0].label);
      s=next;
    }
    if (!trial.recent || !*s) return FALSE;
    MemCpy(a,&trial,sizeof(ApFacts));
    if (show_two && a->count>1)
      ApFactShow(&a->notes[1]);
    ApFactShow(&a->notes[0]);
    return TRUE;
  }
  if (i<0) {
    " I have no record of that in this chat. What should I remember?\n";
    return TRUE;
  }
  if (i>0) {
    MemCpy(&trial,a,sizeof(ApFacts));
    if (!ApFactPut(a,trial.notes[i].label,trial.notes[i].value,trial.notes[i].place)) return FALSE;
  }
  a->recent=TRUE;
  ApFactShow(&a->notes[0]);
  return TRUE;
}
#endif
