// Run in a disposable guest. Send input only after seeing the chat prompt.
#include "OPEN.HC"

U8 *WaitForChat(CTask *task,U8 *needle)
{
  I64 i;
  U8 *doc;
  for (i=0;i<200;i++) {
    Sleep(100);
    if (!task || task==Fs || !TaskValidate(task)) break;
    doc=DocSave(DocPut(task));
    if (doc && StrMatch(needle,doc)) return doc;
    Free(doc);
  }
  return NULL;
}

U0 CheckChatWindow(CTask *task,U8 *path)
{
  U8 *doc=WaitForChat(task,"You>"),*chat=NULL;
  if (!doc || FileFind(path)) {
    "Check the chat prompt and output path.\n";
    Free(doc);
    return;
  }
  Free(doc);
  XTalk(task,"/temp 0\n/len 8\nWhat is love?\n/cpus\n/reset\n/quit\n");
  doc=WaitForChat(task,"Apostate closed.");
  if (doc) chat=StrMatch("MODEL.BIN |",doc);
  if (chat && StrMatch("Workers stopped.",chat) && StrMatch("Context cleared.",chat) &&
      FileWrite(path,chat,StrLen(chat)))
    "Saved child chat to %s\n",path;
  else "Check the child chat.\n";
  Free(doc);
}

CheckChatWindow(ap_window,"WINDOW.DD");
ExeFile("OPEN.HC");
CheckChatWindow(ap_window,"REOPEN.DD");
