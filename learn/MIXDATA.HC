#include "LONG.HC"

#define AP_MIX_ROWS 32
#define AP_MIX_FAMILIES 6

U8 *ap_mix_objects[8]={"anvil","lantern","spool","brazier","compass",
                      "mirror","mallet","casket"};
U8 *ap_mix_names[8]={"Mara","Tobin","Sela","Neri","Iona","Amon","Reva","Gideon"};
U8 *ap_mix_stores[8]={"nails","tiles","candles","bricks","bottles",
                      "sacks","hinges","buttons"};
U8 *ap_mix_places[8]={"gate","vault","shed","loft","hall","stable",
                      "chapel","garden"};

U0 ApMixCase(U8 *buf,I64 family,I64 i)
{
  I64 low=4+i,mid=low+2+i%5,high=mid+3+i%7;
  I64 take=1+i%3,gain=2+i%7,tag=112+i;
  I64 rank[3],first=i%3,last=(first+1+i%2)%3;
  U8 *objects[3],*names[3];
  Bool odd=i&1;
  U8 *a=ap_mix_objects[i%8],*b=ap_mix_objects[(i+3)%8],*c=ap_mix_objects[(i+5)%8];
  U8 *x=ap_mix_names[i%8],*y=ap_mix_names[(i+4)%8],*z=ap_mix_names[(i+7)%8];
  U8 *stock=ap_mix_stores[i%8],*place=ap_mix_places[(i+2)%8];
  rank[first]=low;
  rank[last]=high;
  rank[3-first-last]=mid;
  objects[0]=a; objects[1]=b; objects[2]=c;
  names[0]=x; names[1]=y; names[2]=z;
  switch (family) {
    case 0:
      if (odd)
        StrPrint(buf,"U\tThe scale slips read %s %d kg, %s %d kg, %s %d kg. Which ought I to carry if I want the lightest load?\nA\tCarry the %s. At %d kg it is the lightest of the three.\n\n",
                 a,rank[0],b,rank[1],c,rank[2],objects[first],low);
      else
        StrPrint(buf,"U\tI have weights of %d kg for the %s, %d kg for the %s and %d kg for the %s. What is the heaviest object?\nA\tThe %s is heaviest at %d kg.\n\n",
                 rank[0],a,rank[1],b,rank[2],c,objects[last],high);
      break;
    case 1:
      if (odd)
        StrPrint(buf,"U\tToday %s finished in %d seconds, %s in %d and %s in %d. Who took the most time?\nA\t%s took the most time, %d seconds.\n\n",
                 x,rank[0],y,rank[1],z,rank[2],names[last],high);
      else
        StrPrint(buf,"U\tI timed three runs: %s %d seconds, %s %d seconds, %s %d seconds. Give me the best time and who ran it.\nA\t%s ran best with %d seconds, the shortest time.\n\n",
                 x,rank[0],y,rank[1],z,rank[2],names[first],low);
      break;
    case 2:
      if (odd)
        StrPrint(buf,"U\tOur shelf had %d %s. A delivery added %d and we used %d by noon. Tell me what remains.\nA\tThere are %d left. Add the delivery to %d and take away %d.\n\n",
                 low,stock,gain,take,low+gain-take,low,take);
      else
        StrPrint(buf,"U\tCount the ledger for me. Start with %d %s, put %d aside and add %d from the storeroom. How many can I use?\nA\tYou can use %d. The calculation is %d - %d + %d.\n\n",
                 low,stock,take,gain,low-take+gain,low,take,gain);
      break;
    case 3:
      StrPrint(buf,"U\tReport %d is sealed. %s thinks it says the %s is unlocked. What do we know about the lock?\nA\tWe have %s's guess. The report's contents and the lock's state are still unknown.\nU\tI just checked the %s myself and found it locked. What should the log say?\nA\tRecord that you checked the %s and found it locked.\n\n",
               tag,x,place,x,place,place);
      break;
    case 4:
      StrPrint(buf,"U\tFor note %d, write down that %s will bring the %s to the %s.\nA\tI have it. %s will bring the %s to the %s.\nU\tThe place changed to the %s. Read the note back.\nA\t%s will bring the %s to the %s.\n\n",
               tag,x,a,place,x,a,place,ap_mix_places[(i+5)%8],x,a,
               ap_mix_places[(i+5)%8]);
      break;
    case 5:
      if (odd)
        StrPrint(buf,"U\tA gauge reads %d, then %d, then %d. If it keeps falling by the same amount, what comes next?\nA\tThe next reading is %d. Each reading falls by %d.\n\n",
                 high+2*take,high+take,high,high-take,take);
      else
        StrPrint(buf,"U\tI numbered three cards %d, %d and %d at a constant interval. What goes on the fourth card?\nA\tWrite %d. The interval is %d.\n\n",low,low+gain,low+2*gain,low+3*gain,gain);
      break;
  }
}

Bool ApMakeMix()
{
  U8 *base,*data;
  ApSet s;
  BpeTok *tok;
  I64 bytes=0,used,line=0,i,family;
  Bool ok=FALSE;
  if (FileFind("MIX.TSV") || !ApBpe("elijah_bpe.bin")) return FALSE;
  base=FileRead("WIDE.TSV",&bytes);
  if (!base || bytes!=28800 || ApHash(base,bytes)!=0x43F4B809459FC0D4) {
    Free(base);
    return FALSE;
  }
  data=MAlloc(bytes+1+AP_MIX_ROWS*AP_MIX_FAMILIES*512);
  MemCpy(data,base,bytes);
  Free(base);
  data[bytes]=10;
  used=bytes+1;
  for (family=0;family<AP_MIX_FAMILIES;family++)
    for (i=0;i<AP_MIX_ROWS;i++) {
      ApMixCase(data+used,family,i);
      used+=StrLen(data+used);
    }
  MemSet(&s,0,sizeof(ApSet));
  tok=CAlloc(sizeof(BpeTok));
  if (BpeLoad(tok,"elijah_bpe.bin")>=0 &&
      ApReadTurns(&s,tok,data,used,&line) &&
      s.count==192+AP_MIX_ROWS*AP_MIX_FAMILIES) {
    ok=FileWrite("MIX.TSV",data,used) && ApId("MIX.TSV",used)==ApHash(data,used);
    if (ok)
      "MIX.TSV: %d conversations, %d bytes, longest %d tokens, FNV64 %X.\n",
        s.count,used,s.longest,ApHash(data,used);
  }
  BpeFree(tok); Free(tok);
  ApReleaseSet(&s);
  Free(data);
  if (!ok) "Mixed lessons failed validation near line %d.\n",line;
  return ok;
}

ApMakeMix;
