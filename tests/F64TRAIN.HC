#include "TRAINMOD.HC"

#define AP_F64_GUARD 571.25

F64 *ApF64Input(I64 size,I64 salt)
{
  F64 *buffer=CAlloc((size+2)*sizeof(F64));
  I64 i;
  buffer++;
  buffer[-1]=buffer[size]=AP_F64_GUARD;
  for (i=0;i<size;i++)
    buffer[i]=ToF64((i*23+salt)%113-56)/73.0;
  return buffer;
}

Bool ApF64Compare(F64 *reference,F64 *value,I64 size,F64 *peak,Bool exact)
{
  I64 i;
  F64 diff,limit;
  if (reference[-1]!=AP_F64_GUARD || reference[size]!=AP_F64_GUARD ||
      value[-1]!=AP_F64_GUARD || value[size]!=AP_F64_GUARD) return FALSE;
  for (i=0;i<size;i++) {
    diff=Abs(reference[i]-value[i]);
    limit=1e-10*(1.0+Abs(reference[i]));
    if (exact) limit=0.0;
    if (!(diff<=limit)) return FALSE;
    if (diff>*peak) *peak=diff;
  }
  return TRUE;
}

Bool ApF64Shape(I64 rows,I64 width,I64 outputs)
{
  I64 nx=rows*width,ny=rows*outputs,nw=width*outputs,mode;
  F64 *x=ApF64Input(nx,1),*w=ApF64Input(nw,3),*dy=ApF64Input(ny,11);
  F64 *y1=ApF64Input(ny,5),*dx1=ApF64Input(nx,7),*dw1=ApF64Input(nw,13);
  F64 *y2=ApF64Input(ny,5),*dx2=ApF64Input(nx,7),*dw2=ApF64Input(nw,13);
  F64 peak=0.0;
  Bool exact=(width&3)!=0,ok;
  U8 *backend="SSE2",*result="fail";
  TrainLinearFwd(y1,x,w,rows,width,outputs);
  TrainLinearBwd(dx1,dw1,dy,x,w,rows,width,outputs);
  ap_train64=TRUE;
  mode=ApTrain64Open(width,rows,outputs);
  if (mode>=0) HQSSEEnd(mode);
  TrainLinearFwd(y2,x,w,rows,width,outputs);
  TrainLinearBwd(dx2,dw2,dy,x,w,rows,width,outputs);
  ap_train64=FALSE;
  ok=(exact==(mode<0)) && ApF64Compare(y1,y2,ny,&peak,exact) &&
     ApF64Compare(dx1,dx2,nx,&peak,exact) && ApF64Compare(dw1,dw2,nw,&peak,exact);
  if (exact) backend="scalar fallback";
  if (ok) result="pass";
  "F64 %dx%dx%d: %s, max difference %12.6e, %s\n",rows,width,outputs,backend,peak,result;
  Free(x-1); Free(w-1); Free(dy-1);
  Free(y1-1); Free(dx1-1); Free(dw1-1);
  Free(y2-1); Free(dx2-1); Free(dw2-1);
  return ok;
}

Bool ApF64Check()
{
  if (ap_train64 || ApTrain64Open(8,1,1)>=0) return FALSE;
  return ApF64Shape(1,4,1) && ApF64Shape(3,5,3) && ApF64Shape(5,8,7) &&
         ApF64Shape(7,128,384) && ApF64Shape(4,256,768) &&
         ApF64Shape(3,384,128) && ApF64Shape(3,768,256);
}
