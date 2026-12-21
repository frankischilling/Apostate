// Run with the workspace patch in a fresh task.
#include "TERRY.HC"

Bool ApScratchBounds(I64 rows,I64 cols)
{
  TerryOpt opt;
  I64 i,words=TerryMatrixCells(rows,cols),n=rows*cols;
  U64 fence=0x7363726174636841;
  F64 *scratch=AllocF64(words+2),*p=AllocF64(n),*g=AllocF64(n),*mom=AllocF64(n);
  Bool ok;
  MemSet(&opt,0,sizeof(TerryOpt));
  opt.beta=0.95;
  opt.wd=0.01;
  for (i=0;i<n;i++) {
    p[i]=0.25;
    g[i]=ToF64(i%31-15)/32;
  }
  ZeroF64(mom,n);
  scratch(U64 *)[0]=scratch(U64 *)[words+1]=fence;
  TerryUpdateMatrixScr(&opt,p,g,mom,rows,cols,0.003,0.2,5,1.0,scratch+1);
  ok=scratch(U64 *)[0]==fence && scratch(U64 *)[words+1]==fence &&
    p[0]!=0.25 && mom[0]<0 && mom[n-1]==(1.0-opt.beta)*g[n-1];
  "%d x %d, %d F64 workspace entries, guard and update %d.\n",rows,cols,words,ok;
  Free(mom); Free(g); Free(p); Free(scratch);
  return ok;
}

Bool ApScratchTest()
{
  Bool forward=ApScratchBounds(ELIJAH_DIM,ELIJAH_MLP_HID);
  Bool transpose=ApScratchBounds(ELIJAH_MLP_HID,ELIJAH_DIM);
  return forward && transpose;
}
