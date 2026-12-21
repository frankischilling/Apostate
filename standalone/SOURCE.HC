#ifndef AP_SOURCE
#define AP_SOURCE
#include "KJV.HC"

#define AP_MANUAL 1
#define AP_EXAMPLE 2
#define AP_HEADER 3
#define AP_MAX_FILES 480
#define AP_MAX_SYMBOLS 2048

class ApSource
{
  U8 *path,*name,*words,*title;
  I64 kind,size;
  U64 fingerprint;
};

class ApSymbol
{
  U8 *name;
  ApSource *file;
  I64 line;
};

class ApLibrary
{
  U64 kernel;
  I64 files,symbols,bytes,skipped;
  ApSource *src,*camera,*machine,*recent;
  I64 cpu,recent_line;
  Bool launcher;
  ApSymbol *fn;
  Bool tried,photo;
};

U0 ApLibFree(ApLibrary *a)
{
  I64 i;
  for (i=0;i<a->symbols;i++) Free(a->fn[i].name);
  for (i=0;i<a->files;i++) {
    Free(a->src[i].path);
    Free(a->src[i].words);
    Free(a->src[i].title);
  }
  Free(a->src);
  Free(a->fn);
  MemSet(a,0,sizeof(ApLibrary));
}

U64 ApBytes(U8 *buf,I64 len)
{
  U64 h=0xCBF29CE484222325;
  I64 i;
  for (i=0;i<len;i++) h=(h^buf[i])*0x100000001B3;
  return h;
}

Bool ApExport(U8 *name)
{
  return HashFind(name,Fs->hash_table,HTT_FUN)!=NULL;
}

// Accept only a function at the beginning of a declaration. An argument
// name or a quoted string in the body is not a command.
U0 ApHeader(ApLibrary *a,ApSource *file,U8 *text)
{
  I64 line=0;
  U8 *p=text,*q,*end;
  ApSymbol *fn;
  while (*p && a->symbols<AP_MAX_SYMBOLS) {
    line++;
    end=StrFirstOcc(p,"\n");
    if (end) *end=0;
    while (*p==' ' || *p=='\t') p++;
    if (!StrNCmp(p,"{\"",2)) p+=2;
    else if (!StrNCmp(p,"{.name=\"",8)) p+=8;
    else p=NULL;
    if (p) {
      q=StrFirstOcc(p,"\"");
      if (q && q>p && q-p<64 && q[1]==',') {
        *q=0;
        if (ApExport(p)) {
          fn=&a->fn[a->symbols++];
          fn->name=StrNew(p);
          fn->file=file;
          fn->line=line;
        }
      }
    }
    if (!end) break;
    p=end+1;
  }
}

// Paths displayed in DolDoc links come only from the installed system.
// Keep markup and control characters out of both the label and target.
Bool ApSafePath(U8 *p)
{
  if (!p || StrLen(p)>200 || StrMatch("..",p)) return FALSE;
  while (*p) {
    if (ApFold(*p)==' ' && *p!='/' && *p!=':' && *p!='_' &&
        *p!='.' && *p!='-' && *p!=' ') return FALSE;
    p++;
  }
  return TRUE;
}

U8 *ApDocTitle(U8 *text)
{
  U8 first[161],words[83],*p,*q;
  I64 n=0;
  while (n<160 && text[n] && text[n]!='\n') {
    first[n]=text[n];
    n++;
  }
  first[n]=0;
  p=StrMatch("\dTX+CX,\"",first);
  if (!p) return NULL;
  p+=8;
  q=StrFirstOcc(p,"\"");
  if (!q || q-p<1 || q-p>=80 || q[1]!='\d') return NULL;
  *q=0;
  ApWords(words,p);
  if (StrLen(words)<5) return NULL;
  return StrNew(words);
}

Bool ApAddSource(ApLibrary *a,U8 *path,I64 kind)
{
  U8 *text,*q;
  I64 size=0;
  ApSource *s;
  if (!ApSafePath(path) || a->files>=AP_MAX_FILES) return FALSE;
  if (StrIMatch("/AcctExample/",path) || StrIMatch("/Doc/Source/",path)) return FALSE;
  text=FileRead(path,&size);
  if (!text || size<=0 || size>262144 || a->bytes+size>4194304) {
    Free(text);
    return FALSE;
  }
  s=&a->src[a->files++];
  s->kind=kind;
  s->size=size;
  s->fingerprint=ApBytes(text,size);
  s->path=StrNew(path);
  s->name=StrLastOcc(s->path,"/")+1;
  if (kind==AP_HEADER) ApHeader(a,s,text);
  else {
    if (!StrICmp(s->name,"WebCam.DD") && s->fingerprint==0xDE433647B28FEB65)
      a->camera=s;
    if (!StrICmp(s->name,"ThinkPad.DD") && s->fingerprint==0x1783026CE93023C8)
      a->machine=s;
    if (kind==AP_MANUAL) s->title=ApDocTitle(text);
    s->words=MAlloc(size+3);
    q=ApWords(s->words,text);
    a->bytes+=q-s->words+1;
  }
  Free(text);
  return TRUE;
}

U0 ApFolder(ApLibrary *a,U8 *mask,I64 kind)
{
  I64 flags=0;
  CDirEntry *root,*f;
  ScanFlags(&flags,Define("ST_FILE_UTIL_FLAGS"),"+r+f+F");
  f=root=FilesFind(mask,flags);
  while (f) {
    if (!ApAddSource(a,f->full_name,kind)) a->skipped++;
    f=f->next;
    Yield;
  }
  DirTreeDel(root);
}

Bool ApLibOpen(ApLibrary *a)
{
  U8 *kernel;
  I64 size=0;
  if (a->tried) return a->files>0;
  a->tried=TRUE;
  kernel=FileRead("::/Kernel.BIN.C",&size);
  if (!kernel || !size) {
    Free(kernel);
    return FALSE;
  }
  a->kernel=ApBytes(kernel,size);
  Free(kernel);
  a->src=CAlloc(AP_MAX_FILES*sizeof(ApSource));
  a->fn=CAlloc(AP_MAX_SYMBOLS*sizeof(ApSymbol));
  if (!a->src || !a->fn) return FALSE;
  ApFolder(a,"::/Doc/*.DD*",AP_MANUAL);
  ApAddSource(a,"::/Compiler/RuntimeHeaders.UCPP",AP_HEADER);
  ApFolder(a,"::/Compiler/Runtime*.inc",AP_HEADER);
  ApFolder(a,"::/Demo/*.HC*",AP_EXAMPLE);
  return a->files>0;
}

U0 ApLink(ApSource *s,I64 line=0)
{
  if (line)
    "$$LK,\"%s line %d\",A=\"FL:%s,%d\"$$\n",s->name,line,s->path,line;
  else
    "$$LK,\"%s\",A=\"FI:%s\"$$\n",s->name,s->path;
}

// Match a single insertion, deletion, substitution or adjacent swap.
Bool ApNear(U8 *x,U8 *y)
{
  I64 nx=StrLen(x),ny=StrLen(y);
  if (nx<5 || nx-ny>1 || ny-nx>1) return FALSE;
  while (*x && *y && ApFold(*x)==ApFold(*y)) {
    x++;
    y++;
  }
  if (nx==ny) {
    if (!*x) return FALSE;
    if (!StrICmp(x+1,y+1)) return TRUE;
    return x[1] && ApFold(x[1])==ApFold(*y) &&
      ApFold(y[1])==ApFold(*x) && !StrICmp(x+2,y+2);
  }
  if (nx>ny) return !StrICmp(x+1,y);
  return !StrICmp(x,y+1);
}

#include "GUIDE.HC"
#include "LIVE.HC"

Bool ApFilename(U8 *line,U8 *name)
{
  U8 *end=StrIMatch(".bmp",line),*p;
  I64 len;
  if (!end || ApFold(end[4])!=' ' || (end[4]=='.' && end[5])) return FALSE;
  p=end;
  while (p>line && (ApFold(p[-1])!=' ' || p[-1]=='_' || p[-1]=='-')) p--;
  if (p==end) return FALSE;
  if (p>line && p[-1]!=' ' && p[-1]!='"' && p[-1]!=39 &&
      !(p-line>=2 && p[-1]=='/' && p[-2]=='~')) return FALSE;
  len=end+4-p;
  if (len>=32) return FALSE;
  MemCpy(name,p,len);
  name[len]=0;
  return TRUE;
}

Bool ApCamera(ApLibrary *a,U8 *line,U8 *w)
{
  U8 name[32];
  Bool view=StrMatch(" webcam ",w) || StrMatch(" camera ",w) || StrMatch(" web cam ",w);
  Bool song=StrMatch(" music ",w) || StrMatch(" song ",w) || StrMatch(" audio ",w);
  Bool bmp=StrMatch(" bmp ",w)!=NULL;
  if (bmp && !a->photo && !StrMatch(" open ",w) && !StrMatch(" view ",w) &&
      !StrMatch(" show ",w) && !StrMatch(" see ",w) && !StrMatch(" display ",w)) return FALSE;
  if (!bmp && !(view && song) && !StrMatch(" photobooth ",w)) return FALSE;
  a->photo=FALSE;
  if (!ApLibOpen(a) || !a->camera) {
    " I cannot verify the camera guide in this build.\n";
    return TRUE;
  }
  if (bmp) {
    if (!ApExport("DocPhoto")) {
      " I cannot find DocPhoto in this session.\n";
    } else if (!ApFilename(line,name)) {
      " Give me the BMP filename in Home, without a folder name.\n";
    } else {
      " At the Home prompt, type\n";
      if (!StrICmp(name,"Booth.BMP")) "DocPhoto;\n";
      else "DocPhoto(,\"~/%s\");\n",name;
      "This opens a saved photo. The file must already be in Home.\n";
      a->photo=TRUE;
    }
  } else if (view && song) {
    if (ApExport("WebCamWindow") && ApViewer) {
      " Yes. At the Home prompt, type\n#include \"WebCam.HC\"\n"
      "The bordered viewer leaves your terminal free for music. Click the X to stop the camera.\n"
      "PhotoBooth captures in the current terminal. Space saves the frame and stops the camera.\n";
    } else " I cannot verify the viewer on this installation.\n";
  } else {
    if (ApExport("DocPhoto") && FileFind("::/Home/Snippets/PhotoBooth.HC"))
      " At the Home prompt, type\n#include \"~/Snippets/PhotoBooth.HC\"\n"
      "Wait for the picture. Space saves ~/Booth.BMP and stops the camera. Any other key cancels.\n"
      "Rename the old file before taking another photo.\n";
    else " I cannot verify the capture example here.\n";
  }
  "See the UnholyOS guide at ";
  ApLink(a->camera);
  return TRUE;
}

Bool ApSkipTerm(U8 *term)
{
  U8 key[72];
  if (StrLen(term)<3) return TRUE;
  StrPrint(key," %s ",term);
  return StrIMatch(key," the for can you how what where which does use open show find help tell about this with from and that name named file called function command symbol example examples invoke holyc unholyos manual documentation docs ")!=NULL;
}

// Prefer a complete filename or exported symbol. Use one-edit suggestions
// only after checking all exact matches. Break weak ties with a question.
Bool ApSourceQuery(ApLibrary *a,U8 *line,U8 *w,Bool explicit)
{
  U8 terms[12][72],copy[256],word[72],*p,*q,*t,*name=NULL;
  I64 n=0,i,j,len,best=0,score,ln=0,weight,title;
  ApSource *s,*hit=NULL;
  ApSymbol *fn;
  Bool near=StrMatch(" find ",w) || StrMatch(" symbol ",w) ||
    StrMatch(" command ",w) || StrMatch(" declaration ",w);
  Bool tied=FALSE,example=StrMatch(" example ",w) || StrMatch(" examples ",w);
  Bool guide=StrMatch(" manual ",w) || StrMatch(" read ",w) ||
    StrMatch(" guide ",w) || StrMatch(" docs ",w);
  if (StrMatch(" function ",w) && (StrMatch(" write ",w) ||
      StrMatch(" create ",w) || StrMatch(" give ",w) || StrMatch(" show ",w))) {
    " I have no verified listing for that request. I can check a declaration or show a supported array operation.\n";
    return TRUE;
  }
  if (!ApLibOpen(a)) {
    if (explicit) " I cannot read the installed manuals.\n";
    return explicit;
  }
  StrCpy(copy,line);
  p=copy;
  while (*p && n<12) {
    while (*p && ApFold(*p)==' ') p++;
    q=p;
    while (*q && (ApFold(*q)!=' ' || *q=='_' || *q=='.')) q++;
    len=q-p;
    if (len && len<64) {
      t=terms[n];
      MemCpy(t,p,len);
      if (t[len-1]=='.') len--;
      t[len]=0;
      if (!ApSkipTerm(t)) n++;
    }
    p=q;
  }
  for (j=0;j<n;j++) {
    t=terms[j];
    for (i=0;i<a->symbols;i++) {
      fn=&a->fn[i];
      score=0;
      if (!StrICmp(t,fn->name)) score=100;
      else if (near && ApNear(t,fn->name)) score=50;
      if (score && score==best && name && StrCmp(name,fn->name)) tied=TRUE;
      if (score>best) {
        name=fn->name;
        best=score;
        hit=fn->file;
        ln=fn->line;
        tied=FALSE;
      }
    }
  }
  for (i=0;i<a->files;i++) {
    s=&a->src[i];
    if (s->kind!=AP_HEADER) {
      score=0;
      for (j=0;j<n;j++) {
        t=terms[j];
        weight=0;
        if (!StrICmp(t,s->name)) weight=120;
        else if (ApNear(t,s->name)) weight=55;
        else {
          ApWords(word,t);
          if (StrMatch(word,s->words)) weight=2;
          if (StrIMatch(t,s->name)==s->name) weight+=5;
        }
        score+=weight;
      }
      if (s->title && (guide || StrFirstOcc(s->title+1," ")[1])) {
        title=ApTitleScore(s->title,w,explicit);
        if (title>score) score=title;
      }
      if (score && example && s->kind==AP_EXAMPLE) score+=5;
      if (score && score==best && score<100) tied=TRUE;
      if (score>best) {
        name=s->name;
        hit=s;
        best=score;
        ln=0;
        tied=FALSE;
      }
    }
  }
  if (!hit || best<5 || tied) {
    if (explicit) " Which command or filename do you mean?\n";
    return explicit;
  }
  if ((ln && !ApExport(name)) || !ApUseSource(a,hit,ln)) {
    " That source changed. Reopen chat to rebuild the index.\n";
    return TRUE;
  }
  if (ln) {
    if (best<100) " Did you mean %s? Its declaration is here.\n",name;
    else " %s is available in this HolyC session. Open its declaration.\n",name;
  } else if (best>=120) " Open %s here.\n",name;
  else " The closest source I found is %s.\n",name;
  ApLink(hit,ln);
  return TRUE;
}

Bool ApHelpQuery(ApLibrary *a,U8 *line)
{
  U8 words[260],*p=line;
  Bool ask,mixed=FALSE;
  ApSource *recent=a->recent;
  I64 recent_line=a->recent_line;
  a->recent=NULL;
  if (StrLen(line)>255) return FALSE;
  ApWords(words,line);
  if (ApLimits(words)) {
    ApClearHelp(a);
    return TRUE;
  }
  if (ApMachine(a,words)) {
    a->launcher=a->photo=FALSE;
    return TRUE;
  }
  if (ApLauncher(a,words)) {
    a->photo=FALSE;
    return TRUE;
  }
  if (a->photo && (StrMatch(" it ",words) || StrMatch(" photo ",words)) &&
      (StrMatch(" close ",words) || StrMatch(" camera ",words)) && !StrMatch(" bmp ",words)) {
    " DocPhoto reads a saved file. It does not open the camera.\n";
    if (a->camera) ApLink(a->camera);
    return TRUE;
  }
  if (ApCamera(a,line,words)) return TRUE;
  a->photo=FALSE;
  if (ApGuideFollow(a,recent,recent_line,words)) return TRUE;
  while (p[0] && p[1]) {
    if (*p>='a' && *p<='z' && p[1]>='A' && p[1]<='Z') mixed=TRUE;
    p++;
  }
  ask=StrMatch(" unholyos ",words) || StrMatch(" holyc ",words) ||
      StrMatch(" command ",words) || StrMatch(" symbol ",words) ||
      StrMatch(" docs ",words) || StrMatch(" manual ",words) ||
      StrMatch(" guide ",words) || StrMatch(" example ",words) || StrMatch(" help ",words) ||
      StrMatch(" hc ",words) || StrMatch(" dd ",words);
  if (!ask && StrMatch(" where ",words)==words &&
      (StrMatch(" read ",words) || StrMatch(" source ",words) || StrMatch(" demo ",words))) ask=TRUE;
  if (StrMatch(" find ",words)==words) ask=TRUE;
  if (!ask && !mixed && StrMatch(" how do ",words)!=words)
    return FALSE;
  return ApSourceQuery(a,line,words,ask);
}
#endif
