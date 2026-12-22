// Start from a fresh standalone folder. Start music and the camera before
// running this check on hardware. The probe leaves those tasks alone.
#define AP_DESKTOP_MIN 48
#define AP_DESKTOP_MAX 128
#define AP_DESKTOP_BATCH 8

class ApDesktopLoad
{
  CTask *chat;
  I64 sent,seen;
  Bool entered,stop,finished;
};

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

// The terminal may discard old replies. Keep the last confirmed prompt number.
I64 ApDesktopPrompts(U8 *text,I64 last)
{
  U8 *prefix="\dPT\dTell me a long story. Probe ",*end;
  I64 n=StrLen(prefix),id;
  if (!text || last<0) return last;
  while (text=StrMatch(prefix,text)) {
    text+=n;
    end=text;
    while (*end>='0' && *end<='9') end++;
    if (end>text && *end=='\n') {
      id=Str2I64(text);
      if (id>last) {
        if (id!=last+1) return -1;
        last=id;
      }
    }
  }
  return last;
}

U0 ApDesktopFeed(U8 *data)
{
  ApDesktopLoad *load=data;
  I64 i;
  U8 *text;
  F64 deadline=tS+60;
  while (!load->stop && TaskValidate(load->chat) && tS<deadline &&
         load->sent<AP_DESKTOP_MAX && (!load->entered || load->sent<AP_DESKTOP_MIN)) {
    text=DocSave(DocPut(load->chat));
    load->seen=ApDesktopPrompts(text,load->seen);
    Free(text);
    if (load->seen<0) break;
    if (load->seen+AP_DESKTOP_BATCH/2>=load->sent) {
      for (i=0;i<AP_DESKTOP_BATCH;i++)
        XTalk(load->chat,"Tell me a long story. Probe %d\n",load->sent+i+1);
      load->sent+=AP_DESKTOP_BATCH;
    }
    Sleep(50);
  }
  if (TaskValidate(load->chat)) XTalk(load->chat,"/stats\n/cpus\n/quit\n");
  load->finished=TRUE;
}

U0 ApDesktopTest(Bool press_enter=FALSE)
{
  CTask *chat,*feeder;
  ApDesktopLoad load;
  U8 *text,typed[16],*last_reply,*last_prompt,*saved,*expected="abc";
  I64 count,size=0;
  F64 start;
  Bool active,replying=FALSE;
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
  MemSet(&load,0,sizeof(ApDesktopLoad));
  load.chat=chat;
  feeder=Spawn(&ApDesktopFeed,&load,"Desktop probe load");
  if (!feeder) {
    XTalk(chat,"/quit\n");
    "Could not start the test load.\n";
    return;
  }
  text=ApDesktopWait(chat,"Apostate>",100);
  if (!text) {
    load.stop=TRUE;
    while (!load.finished && TaskValidate(feeder)) Sleep(50);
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
  if (active) {
    last_reply=StrLastOcc(text,"\dFG,5\dApostate>\dFG\d");
    last_prompt=StrLastOcc(text,"\dFG,2\dYou>\dFG\d");
    replying=last_reply && last_prompt && last_reply>last_prompt;
  }
  load.entered=TRUE;
  Free(text);
  "Typed the expected text %d. Chat still open %d. Reply in progress %d. Entry took %.3fs.\n",
    !StrCmp(typed,expected),active,replying,tS-start;
  while (!load.finished && TaskValidate(feeder)) Sleep(50);
  text=ApDesktopWait(chat,"Apostate closed.",600);
  if (!text) {
    "Chat did not finish within the test window.\n";
    return;
  }
  count=ApDesktopPrompts(text,load.seen);
  if (count<0) "A story prompt number was skipped.\n";
  else "Completed %d of %d story prompts.\n",count,load.sent;
  if (StrMatch("Workers stopped.",text) && FileWrite("DESKTOP.DD",text,StrLen(text))) {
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
