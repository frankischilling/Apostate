#ifndef AP_LIVE
#define AP_LIVE

// Read the same idle estimate as Adam/WallPaper.UCPP. CPURep(TRUE)
// starts a separate workload. Only run it when the user types it.
U0 ApLoadReport()
{
  I64 i;
  F64 load;
  " Current desktop estimate for %d online processors.\n",mp_cnt;
  for (i=0;i<mp_cnt;i++) {
    load=100.0*(1.0-cpu_structs[i].idle_factor);
    "CPU %02d load %.0f%%.\n",i,load;
  }
  "The desktop limits the range to 1 through 99 percent.\n";
}

U0 ApSystemGuide(ApLibrary *a)
{
  if (ApLibOpen(a) && a->machine && FileFind(a->machine->path)) {
    "See the installed ThinkPad guide. ";
    ApLink(a->machine);
  }
}

Bool ApMachine(ApLibrary *a,U8 *w)
{
  Bool processor=StrMatch(" cpu ",w) || StrMatch(" cpus ",w) ||
    StrMatch(" processor ",w) || StrMatch(" processors ",w) ||
    StrMatch(" core ",w) || StrMatch(" cores ",w);
  Bool detail=StrMatch(" report ",w) || StrMatch(" test ",w) || StrMatch(" tests ",w) ||
    StrMatch(" benchmark ",w) || StrMatch(" switches ",w) ||
    StrMatch(" cycles ",w) || StrMatch(" cpurep ",w);
  Bool count=StrMatch(" how many ",w) || StrMatch(" count ",w) ||
    StrMatch(" online ",w);
  Bool load=StrMatch(" busy ",w) || StrMatch(" load ",w) ||
    StrMatch(" usage ",w) || StrMatch(" utilization ",w) ||
    StrMatch(" idle ",w);
  Bool repeat=a->cpu && (StrMatch(" again ",w) || StrMatch(" refresh ",w));
  Bool prompt=a->cpu && (StrMatch(" type ",w) || StrMatch(" enter ",w) ||
    StrMatch(" prompt ",w) || StrMatch(" where ",w) || detail) &&
    (processor || StrMatch(" that ",w) || StrMatch(" it ",w) || detail);
  I64 prior=a->cpu;
  a->cpu=0;
  if (StrMatch(" apostate ",w) || StrMatch(" workers ",w)) return FALSE;
  if (!prior && !StrCmp(w," refresh it ")) {
    " What should I refresh?\n";
    return TRUE;
  }
  if (!prompt && !repeat && !StrMatch(" cpurep ",w) &&
      !(processor && (detail || count || load))) return FALSE;
  if ((prompt && !detail && prior==1) || (!prompt && processor && count && !load && !detail)) {
    " There are %d online processors. At the HolyC prompt, type\nmp_cnt;\n",mp_cnt;
    a->cpu=1;
  } else {
    if (load || repeat) ApLoadReport;
    if (ApExport("CPURep")) {
      if (!load && !repeat) " ";
      "At the HolyC prompt outside chat, type\nCPURep(TRUE);\n"
      "This runs a two-second test of cycles and context switches on each CPU.\n"
      "Ask me for CPU load again for a fresh estimate.\n";
    } else " I cannot find CPURep in this HolyC session.\n";
    a->cpu=2;
  }
  ApSystemGuide(a);
  return TRUE;
}

// The two installed copies of WebCam.HC differ only in line endings.
Bool ApViewer()
{
  I64 size=0;
  U8 *text=FileRead("::/Home/WebCam.HC",&size);
  Bool ok=FALSE;
  if (text && size==68) ok=ApHash(text,size)==0x6640C0DB6A09978F;
  if (text && size==70) ok=ApHash(text,size)==0xF56938336A1DC3BD;
  Free(text);
  return ok;
}

// Restrict searches in Home to the known launcher shipped with this build.
Bool ApLauncher(ApLibrary *a,U8 *w)
{
  U8 *p=w,*q,word[32];
  I64 n;
  Bool matched=FALSE;
  Bool source=StrMatch(" source ",w) || StrMatch(" file ",w) ||
    StrMatch(" example ",w) || StrMatch(" stored ",w) ||
    StrMatch(" edit ",w) || StrMatch(" launcher ",w) ||
    StrMatch(" code ",w) || StrMatch(" hc ",w);
  Bool follow=a->launcher && (source || StrMatch(" open ",w)) &&
    (StrMatch(" it ",w) || StrMatch(" its ",w) || StrMatch(" that ",w) ||
     StrMatch(" the source ",w));
  a->launcher=FALSE;
  if (!source && !follow) return FALSE;
  if (StrMatch(" dd ",w) || StrMatch(" manual ",w) || StrMatch(" guide ",w)) return FALSE;
  while (*p && !matched) {
    while (*p==' ') p++;
    q=p;
    while (*q && *q!=' ') q++;
    n=q-p;
    if (n>=5 && n<=7) {
      MemCpy(word,p,n);
      word[n]=0;
      matched=!StrCmp(word,"webcam") || ApNear(word,"webcam");
    }
    p=q;
  }
  if (!matched && !follow) return FALSE;
  a->launcher=TRUE;
  if (!ApLibOpen(a) || !a->camera || !ApViewer) {
    " I cannot verify the shipped camera launcher here.\n";
    if (a->camera) ApLink(a->camera);
    return TRUE;
  }
  if (!follow && !StrMatch(" webcam ",w)) " Did you mean WebCam?\n";
  else " ";
  "The UnholyOS viewer starts from $$LK,\"::/Home/WebCam.HC\",A=\"FI:::/Home/WebCam.HC\"$$.\n";
  if (ApExport("Ed")) {
    "To read the source at the HolyC prompt, type\nEd(\"::/Home/WebCam.HC\");\n"
    "Opening the source leaves the camera off. ";
  }
  "See ";
  ApLink(a->camera);
  return TRUE;
}

Bool ApLimits(U8 *w)
{
  Bool past=StrMatch(" yesterday ",w) || StrMatch(" last night ",w) ||
    StrMatch(" last week ",w) || StrMatch(" earlier ",w);
  if (past && (StrMatch(" did i ",w) || StrMatch(" was i ",w) ||
      StrMatch(" i used ",w) || StrMatch(" i played ",w))) {
    " I cannot see a history of what you did. What do you remember about it?\n";
    return TRUE;
  }
  if (StrMatch(" it ",w) && (StrMatch(" won t ",w) || StrMatch(" doesn t ",w) ||
      StrMatch(" will not ",w) || StrMatch(" fails to ",w)) &&
      (StrMatch(" open ",w) || StrMatch(" run ",w) || StrMatch(" start ",w))) {
    " Which file or program failed, and what was the first error?\n";
    return TRUE;
  }
  return FALSE;
}

U0 ApClearHelp(ApLibrary *a)
{
  a->cpu=0;
  a->launcher=a->photo=FALSE;
  a->recent=NULL;
}
#endif
