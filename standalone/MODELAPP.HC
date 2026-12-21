#include "AP.HC"

U0 ApModelChat()
{
  I64 version=0;
  U64 id=ApPairId(,,,&version);
  if (id) ApChat("MODEL.BIN","MODEL.BPE",id,TRUE,4,version==2);
}
ApModelChat;
