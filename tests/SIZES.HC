// Use a fresh task. Count calls in the trainer without editing its files.
#include "AP.HC"

I64 requested_bytes=0;
F64 *CountF64(I64 n)
{
  requested_bytes+=n*sizeof(F64);
  return AllocF64(n);
}
#define AllocF64 CountF64
#include "SFT.HC"

// Keep 32-wide heads, two query heads per KV head and the 3x MLP.
// Count payload bytes only. Model copies include both RoPE tables.
I64 SizeParameters(I64 d,I64 layers)
{
  I64 k=d/2,h=d*3;
  return 1024*d+d+layers*(2*d*d+2*k*d+3*d*h+2*d+64);
}

I64 SizeActs(I64 d,I64 layers,I64 seq)
{
  I64 k=d/2,h=3*d;
  I64 shared=10*d+4*k+6*h+2*1024+2;
  I64 per_layer=7*d+3*k+3*h;
  return 8*seq*(shared+layers*per_layer);
}

I64 SizeModel(I64 d,I64 layers,I64 seq)
{
  return 8*(SizeParameters(d,layers)+32*seq);
}

U0 SizeEstimate(I64 d,I64 layers,I64 seq,I64 workers)
{
  // Reserve enough space for the existing offsets without changing them.
  I64 required=4*d*(3*d)+3*384*384;
  I64 scratch=MaxI64(1024*1024,required);
  I64 copies=(3+workers)*SizeModel(d,layers,seq);
  I64 act=workers*SizeActs(d,layers,seq);
  I64 bytes=copies+act+8*(layers+1)*scratch;
  "%d layers x %d, %d params, %d checkpoint bytes, %d Q8 KV bytes at 2048.\n",
    layers,d,SizeParameters(d,layers),56+8*SizeParameters(d,layers),
    2*2048*layers*(d/2+8*(d/64));
  "Seq %d, workers %d, model copies %d, activations %d, core arrays %d bytes.\n",
    seq,workers,copies,act,bytes;
  "Terry needs %d F64 slots per layer. Current limit %d. Fits %d.\n",
    required,1024*1024,required<=1024*1024;
}

// Exercise the upstream allocator only at its actual compiled dimensions.
Bool SizeMeasure(I64 seq)
{
  ElijahTrainModel m;
  ElijahTrainAct *a;
  I64 before,mid,after,model,act,asked_model,asked_act;
  I64 want_model=SizeModel(ELIJAH_DIM,ELIJAH_LAYERS,seq);
  I64 want_act=SizeActs(ELIJAH_DIM,ELIJAH_LAYERS,seq);
  requested_bytes=0;
  before=TaskMemUsed;
  ElijahAllocTrainModel(&m,seq);
  mid=TaskMemUsed;
  asked_model=requested_bytes;
  requested_bytes=0;
  a=ElijahAllocTrainAct(&m,seq);
  after=TaskMemUsed;
  asked_act=requested_bytes;
  ElijahFreeTrainAct(a,m.layers);
  ElijahFreeTrainModel(&m);
  model=mid-before;
  act=after-mid;
  "Seq %d, model requested %d, heap %d. Worker activations requested %d, heap %d.\n",
    seq,asked_model,model,asked_act,act;
  return asked_model==want_model && asked_act==want_act;
}

U0 TestSizes()
{
  if (FileFind("SIZES.DD")) {
    "Keep SIZES.DD and choose a fresh folder.\n";
    return;
  }
  DocClear(,1);
  if (ELIJAH_DIM!=128 || ELIJAH_LAYERS!=7 ||
      SizeParameters(128,7)!=1509696 || !SizeMeasure(128) || !SizeMeasure(2048)) {
    "Check the compiled model and measured heap sizes.\n";
    return;
  }
  "Estimates follow. Only the original model was allocated.\n";
  SizeEstimate(128,7,128,15);
  SizeEstimate(128,7,2048,6);
  SizeEstimate(256,9,128,15);
  SizeEstimate(256,9,2048,6);
  SizeEstimate(320,12,128,15);
  SizeEstimate(320,12,2048,6);
  ApSave("SIZES.DD");
}
TestSizes;
