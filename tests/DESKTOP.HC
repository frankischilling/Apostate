// Start from a fresh standalone folder. Start music and the camera before
// running this check on hardware. The probe leaves those tasks alone.
U8 *ApDesktopWait(CTask *task,U8 *needle,I64 attempts)
{
  U8 *text;
  I64 i;
  for (i=0;i<attempts && TaskValidate(task);i++) {
    text=DocSave(DocPut(task));
    if (text && StrMatch(needle,text)) return text;
    Free(text);
    Sleep(100);
  }
  return NULL;
}

U0 ApDesktopTest(Bool press_enter=FALSE)
{
  CTask *chat;
  U8 *text,typed[16],*p,*saved,*expected="abc";
  I64 i,count=0,size=0;
  F64 start;
  Bool active;
  if (FileFind("DESKTOP.DD") || !FileFind("MODEL.AP")) {
    "Use a fresh standalone folder with the model pair.\n";
    return;
  }
  chat=User("Cd(\"%s\");ExeFile(\"MODELAPP.HC\");\n",__DIR__);
  if (!chat) return;
  text=ApDesktopWait(chat,"You>",100);
  if (!text) {
    "The chat task did not reach its prompt.\n";
    return;
  }
  Free(text);
  WinFocus(Fs);
  AutoComplete(OFF);
  XTalk(chat,"/cpus 4\n/temp 3\n/len 512\n");
  for (i=0;i<48;i++) XTalk(chat,"Tell me a long story.\n");
  XTalk(chat,"/stats\n/cpus\n/quit\n");
  text=ApDesktopWait(chat,"Apostate>",100);
  if (!text) {
    "Chat did not start a reply.\n";
    return;
  }
  Free(text);
  if (press_enter) expected="";
  if (press_enter) "Press Enter once while Apostate replies. Check the song and camera.\n";
  else "Type abc and press Enter while Apostate replies. Check the song and camera.\n";
  start=tS;
  GetS(typed,sizeof(typed));
  text=DocSave(DocPut(chat));
  active=text && !StrMatch("Apostate closed.",text);
  Free(text);
  "Typed the expected text %d. Chat still open %d. Entry took %.3fs.\n",
    !StrCmp(typed,expected),active,tS-start;
  text=ApDesktopWait(chat,"Apostate closed.",600);
  if (!text) {
    "Chat did not finish within the test window.\n";
    return;
  }
  p=text;
  while (p=StrMatch("\dPT\dTell me a long story.\n",p)) {
    count++;
    p++;
  }
  "Completed %d of 48 story prompts.\n",count;
  if (count==48 && StrMatch("Workers stopped.",text) &&
      FileWrite("DESKTOP.DD",text,StrLen(text))) {
    saved=FileRead("DESKTOP.DD",&size);
    if (saved && size==StrLen(text) && !MemCmp(saved,text,size))
      "Saved DESKTOP.DD. Check the song and camera by sight and sound.\n";
    Free(saved);
  }
  Free(text);
}
#ifndef AP_DESKTOP_LIB
ApDesktopTest;
#endif
