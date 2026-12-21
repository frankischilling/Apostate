#include "AP.HC"

U0 ApModelChat()
{
  U64 id=ApPairId;
  if (id) ApChat("MODEL.BIN","MODEL.BPE",id,TRUE,4);
}
ApModelChat;
