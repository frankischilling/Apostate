#ifndef AP_RUNTIME_LESSON
#define AP_RUNTIME_LESSON

#define AP_RT_READ    1
#define AP_RT_ALLOC   2
#define AP_RT_BITMAP  3
#define AP_RT_SLEEP   4
#define AP_RT_SOUND   5
#define AP_RT_DOLLAR  6
#define AP_RT_STRING  7
#define AP_RT_APIS    4

U8 *ap_runtime_apis[8*AP_RT_APIS]={
  NULL,NULL,NULL,NULL,
  "FileRead","Free",NULL,NULL,
  "CAlloc","MAlloc","Free",NULL,
  "DCNew","GrPlot","GrPeek","DCDel",
  "Sleep",NULL,NULL,NULL,
  "Snd","Sleep",NULL,NULL,
  "DocPrint",NULL,NULL,NULL,
  "StrLen",NULL,NULL,NULL
};

Bool ApRuntimeRelease(U8 *w)
{
  return StrMatch(" free ",w) || StrMatch(" releases ",w) ||
    StrMatch(" release ",w) || StrMatch(" owns ",w) ||
    StrMatch(" clean up ",w) || StrMatch(" dispose ",w);
}

I64 ApRuntimeTopic(U8 *w,I64 previous)
{
  U8 *sleep=StrMatch(" sleep ",w);
  Bool file=StrMatch(" file ",w);
  Bool read=StrMatch(" read ",w) && (StrMatch(" holyc ",w) || StrMatch(" binary ",w));
  Bool stop=StrMatch(" stop ",w) || StrMatch(" stops ",w) || StrMatch(" off ",w);
  Bool tone=StrMatch(" tone ",w) || StrMatch(" beep ",w);
  Bool zero=StrMatch(" zero ",w) || StrMatch(" nul ",w);
  if (StrMatch(" fileread ",w) ||
      (file && (read || StrMatch(" first byte ",w) || StrMatch(" strlen ",w))))
    return AP_RT_READ;
  if (StrMatch(" dcnew ",w) || StrMatch(" dcdel ",w) ||
      (StrMatch(" bitmap ",w) && StrMatch(" off screen ",w)))
    return AP_RT_BITMAP;
  if (StrMatch(" docprint ",w) ||
      (StrMatch(" dollar sign ",w) && StrMatch(" print ",w))) return AP_RT_DOLLAR;
  if (StrMatch(" snd ",w) || (tone && (StrMatch(" holyc ",w) || stop)))
    return AP_RT_SOUND;
  if ((sleep && (StrMatch(" task ",w) || StrMatch(" holyc ",w) ||
      StrMatch(" does sleep ",w) || ApDigit(sleep[7]))) ||
      (StrMatch(" wait ",w) && StrMatch(" task ",w) && StrMatch(" holyc ",w)))
    return AP_RT_SLEEP;
  if (StrMatch(" calloc ",w) || StrMatch(" malloc ",w) ||
      (StrMatch(" free ",w) && StrMatch(" stack ",w))) return AP_RT_ALLOC;
  if (zero && (StrMatch(" strlen ",w) || StrMatch(" holyc string ",w)))
    return AP_RT_STRING;
  if ((previous==AP_RT_READ || previous==AP_RT_ALLOC || previous==AP_RT_BITMAP) &&
      ApRuntimeRelease(w) && !StrMatch(" disk ",w) &&
      (StrMatch(" it ",w) || StrMatch(" buffer ",w) || StrMatch(" that ",w) ||
       StrMatch(" memory ",w) || StrMatch(" who releases ",w))) return previous;
  if (previous==AP_RT_BITMAP && StrMatch(" desktop ",w) &&
      (StrMatch(" paint ",w) || StrMatch(" draw ",w))) return previous;
  if (previous==AP_RT_SLEEP && stop && StrMatch(" other tasks ",w)) return previous;
  return 0;
}

U0 ApRuntimeSource(ApLibrary *a,U8 *name)
{
  ApSymbol *sym;
  I64 i;
  U8 *text;
  if (!ApLibOpen(a)) return;
  for (i=0;i<a->symbols;i++) {
    sym=&a->fn[i];
    if (!StrCmp(sym->name,name)) {
      text=ApReadIndexed(sym->file);
      if (text) ApLink(sym->file,sym->line);
      Free(text);
      return;
    }
  }
}

U0 ApRuntimeFile(U8 *w)
{
  if (ApRuntimeRelease(w)) {
    " The caller owns the buffer that FileRead returns. Call Free(data) once after the last use.\n";
    return;
  }
  if (StrMatch(" strlen ",w)) {
    " Use the byte count from FileRead. StrLen stops at the first zero byte, even in the middle of the file.\n";
    return;
  }
  if (StrMatch(" second argument ",w) || StrMatch(" count ",w)) {
    " Pass an I64 pointer such as &bytes as the second argument. FileRead writes the number of data bytes there.\n";
    return;
  }
  if (StrMatch(" failed ",w) || StrMatch(" failure ",w)) {
    " Test the pointer from FileRead for NULL before you read from it. A missing file can return NULL.\n";
    return;
  }
  if (StrMatch(" append ",w) || StrMatch(" write to ",w)) {
    " FileRead reads the file into memory and leaves its contents alone.\n";
    return;
  }
  " FileRead reads the file without writing to it. This function returns -1 for an empty file or a failed read.\n"
  "I64 ReadFirst(U8 *path)\n"
  "{\n"
  "  I64 bytes=0,value=-1;\n"
  "  U8 *data=FileRead(path,&bytes);\n"
  "  if (data) {\n"
  "    if (bytes>0) value=data[0];\n"
  "    Free(data);\n"
  "  }\n"
  "  return value;\n"
  "}\n";
}

U0 ApRuntimeAlloc(U8 *w)
{
  if (StrMatch(" stack ",w)) {
    " Keep Free for heap allocations. A stack array goes away when its function returns.\n";
    return;
  }
  if (ApRuntimeRelease(w)) {
    " The caller should call Free once after the last use of the heap buffer.\n";
    return;
  }
  " CAlloc zeroes the buffer. MAlloc leaves its initial bytes unspecified. Write them before you read them.\n";
  if (StrMatch(" example ",w) || StrMatch(" code ",w) || StrMatch(" show ",w))
    "I64 ZeroedByte()\n"
    "{\n"
    "  U8 *buf=CAlloc(16);\n"
    "  I64 value=-1;\n"
    "  if (buf) {\n"
    "    value=buf[15];\n"
    "    Free(buf);\n"
    "  }\n"
    "  return value;\n"
    "}\n";
}

U0 ApRuntimeBitmap(U8 *w)
{
  if (StrMatch(" paint the desktop ",w) || StrMatch(" draw on the desktop ",w)) {
    " DCNew gives this example its own bitmap. GrPlot writes to that bitmap. It is still off-screen.\n";
    return;
  }
  if (StrMatch(" dcdel ",w) || (ApRuntimeRelease(w) && !StrMatch(" draw into ",w))) {
    " Call DCDel(dc) after the last use of a drawing context you created with DCNew.\n";
    return;
  }
  " Draw into a private bitmap with DCNew and GrPlot. Read it with GrPeek and release it with DCDel.\n"
  "I64 DrawPixel()\n"
  "{\n"
  "  CDC *dc=DCNew(8,8);\n"
  "  I64 color=-1;\n"
  "  if (dc) {\n"
  "    dc->color=4;\n"
  "    GrPlot(dc,2,3);\n"
  "    color=GrPeek(dc,2,3);\n"
  "    DCDel(dc);\n"
  "  }\n"
  "  return color;\n"
  "}\n";
}

U0 ApRuntimeSleep(U8 *w)
{
  " Sleep pauses the calling task. Other tasks can continue. The argument is in milliseconds.\n";
  if (!StrMatch(" sleep ",w) && !StrMatch(" other tasks ",w))
    "For a short wait in your own code, call Sleep(100); for about 100 milliseconds.\n";
}

U0 ApRuntimeSound(U8 *w)
{
  if (!StrMatch(" play ",w) && (StrMatch(" stops ",w) || StrMatch(" snd 0 ",w) ||
      StrMatch(" stop ",w))) {
    " Snd(0) silences the tone.\n";
    return;
  }
  " Set a note with Snd, wait in the calling task and silence it with Snd(0).\n"
  "U0 BriefTone()\n"
  "{\n"
  "  Snd(50);\n"
  "  Sleep(100);\n"
  "  Snd(0);\n"
  "}\n";
}

U0 ApRuntimeDollar(U8 *w)
{
  if (StrMatch(" twice ",w)) {
    " DolDoc uses the dollar sign for markup. Two dollar signs in its input escape to one visible dollar sign.\n";
    return;
  }
  " DolDoc reads two dollar signs as one visible dollar sign. The number 36 is its byte value.\n"
  "U0 PrintDollar()\n"
  "{\n"
  "  DocPrint(NULL,\"%%c%%c\",36,36);\n"
  "}\n";
}

Bool ApRuntimeTalk(ApLibrary *a,I64 *previous,U8 *line)
{
  U8 w[260],*name;
  I64 topic,i;
  ApWords(w,line);
  topic=ApRuntimeTopic(w,*previous);
  *previous=topic;
  if (!topic) {
    if (StrMatch(" that ",w) && StrMatch(" desktop ",w) &&
        (StrMatch(" paint ",w) || StrMatch(" draw ",w))) {
      " Which drawing context or HolyC call do you mean?\n";
      return TRUE;
    }
    return FALSE;
  }
  for (i=0;i<AP_RT_APIS && (name=ap_runtime_apis[topic*AP_RT_APIS+i]);i++)
    if (!ApExport(name)) {
      " I cannot verify %s in this HolyC session.\n",name;
      return TRUE;
    }
  switch (topic) {
    case AP_RT_READ: ApRuntimeFile(w); break;
    case AP_RT_ALLOC: ApRuntimeAlloc(w); break;
    case AP_RT_BITMAP: ApRuntimeBitmap(w); break;
    case AP_RT_SLEEP: ApRuntimeSleep(w); break;
    case AP_RT_SOUND: ApRuntimeSound(w); break;
    case AP_RT_DOLLAR: ApRuntimeDollar(w); break;
    case AP_RT_STRING:
      " StrLen stops at the first zero byte. The later bytes are still in memory, outside the string it sees.\n";
      break;
  }
  ApRuntimeSource(a,ap_runtime_apis[topic*AP_RT_APIS]);
  return TRUE;
}

#endif
