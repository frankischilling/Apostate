#ifndef AP_ORDER
#define AP_ORDER

#define AP_ORDER_NAMES 8
#define AP_ORDER_FACTS 16
#define AP_FINISH 4
#define AP_ARRIVE 5
#define AP_EAST 6
#define AP_NORTH 7

class ApOrderFact
{
  I64 left,right,sense;
};

class ApOrder
{
  U8 name[AP_ORDER_NAMES][48];
  ApOrderFact facts[AP_ORDER_FACTS];
  I64 names,count;
  Bool direction;
};

// Adjacent phrases describe opposite directions in the same ordering.
U8 *ap_order_rel[14]={" faster than "," slower than "," heavier than "," lighter than ",
  " taller than "," shorter than "," finished before "," finished after ",
  " arrived before "," arrived after "," east of "," west of "," north of "," south of "};
U8 *ap_order_past[4]={" finish before "," finish after "," arrive before "," arrive after "};
U8 *ap_order_extreme[10]={"which is fastest","which is slowest","which is heaviest",
  "which is lightest","which is tallest","which is shortest","who finished first",
  "who finished last","who arrived first","who arrived last"};

I64 ApOrderKind(I64 sense)
{
  if (sense<0) return -sense;
  return sense;
}

U8 *ApOrderName(U8 *p)
{
  U8 *q;
  if (q=ApFactStart(p,"the ")) p=q;
  else if (q=ApFactStart(p,"an ")) p=q;
  else if (q=ApFactStart(p,"a ")) p=q;
  if (!ApPhrase(p,48) || ApFactStart(p,"not ") || ApFactStart(p,"maybe ") ||
      ApFactStart(p,"neither ") || StrIMatch(" and ",p) || StrIMatch(" or ",p) ||
      StrIMatch(" is ",p) || StrIMatch(" than ",p) || StrIMatch(" because ",p)) return NULL;
  return p;
}

I64 ApOrderIndex(ApOrder *a,U8 *name,Bool add=FALSE)
{
  I64 i;
  if (!name) return -1;
  for (i=0;i<a->names;i++) if (!StrICmp(a->name[i],name)) return i;
  if (!add || i==AP_ORDER_NAMES) return -1;
  StrCpy(a->name[a->names++],name);
  return i;
}

I64 ApOrderParse(U8 *s,U8 **left,U8 **right,I64 question=0)
{
  I64 i,kind;
  U8 *p,*term;
  Bool event;
  for (i=0;i<14;i++) {
    kind=i/2+1;
    event=kind==AP_FINISH || kind==AP_ARRIVE;
    if ((question==1 && event) || (question==2 && !event)) term=NULL;
    else if (question==2) term=ap_order_past[i-6];
    else term=ap_order_rel[i];
    if (term && (p=StrIMatch(term,s))) {
      *right=ApOrderName(p+StrLen(term));
      if (!question && !event) {
        if (p-s<4 || StrNICmp(p-3," is",3)) return 0;
        p-=3;
      }
      *p=0;
      *left=ApOrderName(s);
      if (!*left || !*right) return 0;
      if (i&1) return -kind;
      return kind;
    }
  }
  return 0;
}

Bool ApOrderPut(ApOrder *a,U8 *left,U8 *right,I64 sense,Bool correct)
{
  I64 x=ApOrderIndex(a,left,TRUE),y=ApOrderIndex(a,right,TRUE),i,match=-1,subject=-1,hits=0;
  ApOrderFact *f;
  if (x<0 || y<0) return FALSE;
  for (i=0;i<a->count;i++) {
    f=&a->facts[i];
    if (ApOrderKind(f->sense)==ApOrderKind(sense)) {
      if (f->left==x) {
        subject=i;
        hits++;
      }
      if ((f->left==x && f->right==y) || (f->left==y && f->right==x)) {
        if (!correct && ((f->left==x && f->sense==sense) ||
                         (f->left==y && f->sense==-sense))) return TRUE;
        if (correct) {
          f->left=x;
          f->right=y;
          f->sense=sense;
        }
        match=i;
      }
    }
  }
  if (correct) {
    if (match>=0) return TRUE;
    if (hits==1) match=subject;
    if (match<0) return FALSE;
  } else {
    if (a->count==AP_ORDER_FACTS) return FALSE;
    match=a->count++;
  }
  f=&a->facts[match];
  f->left=x;
  f->right=y;
  f->sense=sense;
  return TRUE;
}

// Each bit in reach[x] represents a known successor, including through
// intermediate names. A name reaching itself means the facts conflict.
I64 ApOrderGraph(ApOrder *a,I64 kind,U64 *reach)
{
  I64 i,j,k,x,y,people=0;
  ApOrderFact *f;
  MemSet(reach,0,AP_ORDER_NAMES*sizeof(U64));
  for (i=0;i<a->count;i++) {
    f=&a->facts[i];
    if (ApOrderKind(f->sense)==kind) {
      x=f->left;
      y=f->right;
      if (f->sense<0) SwapI64(&x,&y);
      reach[x]|=1<<y;
      people|=(1<<x)|(1<<y);
    }
  }
  for (k=0;k<a->names;k++)
    for (j=0;j<a->names;j++) if (reach[j]&(1<<k)) reach[j]|=reach[k];
  for (i=0;i<a->names;i++) if (reach[i]&(1<<i)) return -1;
  return people;
}

I64 ApOrderCompare(U64 *reach,I64 x,I64 y)
{
  if (x<0 || y<0) return 0;
  if (reach[x]&(1<<y)) return 1;
  if (reach[y]&(1<<x)) return -1;
  return 0;
}

U0 ApOrderConflict()
{
  " Those comparisons conflict. Which one should I change?\n";
}

Bool ApOrderAnswer(ApOrder *a,U8 *s)
{
  U64 reach[AP_ORDER_NAMES];
  U8 *p,*left,*right,*relation;
  I64 i,j,k,x,y,n,sense,other,kind,people,answer;
  if (!StrICmp(s,"does that tell me the distance") && a->direction) {
    " The comparisons tell me the direction. They give no distance.\n";
    return TRUE;
  }
  a->direction=FALSE;
  if (p=ApFactStart(s,"which way do i go from ")) {
    right=StrIMatch(" to ",p);
    if (!right) return FALSE;
    *right=0;
    x=ApOrderIndex(a,ApOrderName(right+4));
    y=ApOrderIndex(a,ApOrderName(p));
    n=ApOrderGraph(a,AP_EAST,reach);
    sense=ApOrderCompare(reach,x,y);
    people=ApOrderGraph(a,AP_NORTH,reach);
    other=ApOrderCompare(reach,x,y);
    if (n<0 || people<0) ApOrderConflict;
    else if (!sense && !other) " I cannot tell the direction from those comparisons.\n";
    else {
      " From the positions you gave, go";
      if (sense>0) " east";
      if (sense<0) " west";
      if (sense && other) " and";
      if (other>0) " north";
      if (other<0) " south";
      ".\n";
      a->direction=TRUE;
    }
    return TRUE;
  }
  for (i=0;i<10;i++) if (!StrICmp(s,ap_order_extreme[i])) {
    people=ApOrderGraph(a,i/2+1,reach);
    if (people<0) ApOrderConflict;
    else {
      for (j=0;j<a->names;j++) if (people&(1<<j)) {
        n=people^(1<<j);
        if (i&1) for (k=0;k<a->names;k++) {
          if (reach[k]&(1<<j)) n&=~(1<<k);
        } else n&=~reach[j];
        if (!n) {
          p=StrFirstOcc(ap_order_extreme[i]," ");
          " Among the names in those comparisons, %s%s.\n",a->name[j],p;
          return TRUE;
        }
      }
      " I need another comparison to put one name in that position.\n";
    }
    return TRUE;
  }
  n=1;
  if (!(p=ApFactStart(s,"is "))) {
    n=2;
    if (!(p=ApFactStart(s,"did "))) return FALSE;
  }
  sense=ApOrderParse(p,&left,&right,n);
  if (!sense) return FALSE;
  kind=ApOrderKind(sense);
  people=ApOrderGraph(a,kind,reach);
  x=ApOrderIndex(a,left);
  y=ApOrderIndex(a,right);
  answer=ApOrderCompare(reach,x,y);
  if (people<0) ApOrderConflict;
  else if (!answer) " I cannot tell from those comparisons. How do %s and %s compare?\n",left,right;
  else {
    if ((answer>0)==(sense>0)) " Yes. ";
    else " No. ";
    relation=ap_order_rel[2*(kind-1)+(answer<0)];
    if (kind==AP_FINISH || kind==AP_ARRIVE) "%s%s%s.\n",left,relation,right;
    else "%s is%s%s.\n",left,relation,right;
  }
  return TRUE;
}

Bool ApOrderChat(ApOrder *a,U8 *line)
{
  ApOrder trial;
  U64 reach[AP_ORDER_NAMES];
  U8 copy[256],*p,*next,*left,*right,*replace;
  I64 n=StrLen(line),sense=0,kind=0;
  Bool added=FALSE,failed=FALSE;
  if (!n || n>=sizeof(copy)) return FALSE;
  MemCpy(&trial,a,sizeof(trial));
  StrCpy(copy,line);
  p=copy;
  while (*p) {
    while (*p==' ') p++;
    next=StrFirstOcc(p,".?!");
    if (!next || *next=='?') {
      if (next) *next=0;
      if (ApOrderAnswer(&trial,p)) {
        MemCpy(a,&trial,sizeof(trial));
        return TRUE;
      }
      if (next) break;
    } else *next++=0;
    replace=ApFactStart(p,"actually, ");
    if (replace) p=replace;
    sense=ApOrderParse(p,&left,&right);
    if (!sense) break;
    if (!added && !replace && ApOrderIndex(&trial,left)<0 && ApOrderIndex(&trial,right)<0)
      MemSet(&trial,0,sizeof(trial));
    if (!ApOrderPut(&trial,left,right,sense,replace!=NULL)) {
      failed=TRUE;
      break;
    }
    added=TRUE;
    kind=ApOrderKind(sense);
    trial.direction=FALSE;
    if (!next) {
      p+=StrLen(p);
      break;
    }
    p=next;
    while (*p==' ') p++;
  }
  if (failed || (added && *p)) {
    " Give each comparison separately. For a correction, tell me which pair changed.\n";
    return TRUE;
  }
  if (added) {
    MemCpy(a,&trial,sizeof(trial));
    if (ApOrderGraph(a,kind,reach)<0) ApOrderConflict;
    else " I have those comparisons. What would you like to work out?\n";
    return TRUE;
  }
  MemSet(a,0,sizeof(ApOrder));
  return FALSE;
}

#endif
