#include "AP.HC"

U0 ApSourceTest()
{
  if (FileFind("SOURCES.DD")) {
    "Archive SOURCES.DD first.\n";
    return;
  }
  WinMax;
  AutoComplete(OFF);
  DocClear(,1);
  XTalk(Fs,"/temp 0\n/len 8\n/sources\nhow do i open booth.bmp\n"
           "What if I named it Sight.BMP?\nDoes it open the camera?\n"
           "Can I listen to a song with the webcam open?\nHow do I use PhotoBooth?\n"
           "Find DocPhto\nfind DocPhto\nWhere is WebCamWindow?\nShow file WebCam.DD\n"
           "Where can I see the Carry.HC example?\nWhat command does Glormulate invoke?\nFind Glormulate\n"
           "Open ../bad.bmp\n/reset\nWhat is love?\n/quit\n");
  ApChat;
  ApSave("SOURCES.DD");
}
ApSourceTest;
