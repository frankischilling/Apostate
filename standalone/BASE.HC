// veriepicc's Elijah chat, with the same SIMD ceiling as UnholyOS.
#define ELIJAH_NO_AUTORUN
#include "holyllama.HC"

// Follow veriepicc's LinearInitMP for a smaller pool. Leave the system's
// CPU count alone and keep the usual LinearStopMP cleanup.
U0 ApStart(I64 workers=0)
{
  I64 c;
  if (g_lin_active) return;
  if (workers<=0 || workers>=mp_cnt) {
    LinearInitMP;
    if (g_lin_simd_max>ELIJAH_SSE2) {
      g_lin_simd_max=ELIJAH_SSE2;
      g_lin_simd=ELIJAH_SSE2;
    }
    return;
  }
  g_lin_active=TRUE;
  g_lin_quit=0;
  g_lin_ncores=ClampI64(workers,1,ELIJAH_MAX_CORES);
  g_lin_simd_max=ELIJAH_SCALAR;
  if (ElijahSIMDLevel>=ELIJAH_SSE2) {
    g_lin_cr4=HQSSEBegin;
    if (g_lin_cr4>=0) g_lin_simd_max=ELIJAH_SSE2;
  }
  g_lin_simd=g_lin_simd_max;
  for (c=0;c<ELIJAH_MAX_CORES;c++) {
    g_lin_go[c*ELIJAH_GO_STRIDE]=0;
    g_lin_tasks[c]=NULL;
  }
  for (c=1;c<g_lin_ncores;c++) {
    g_lin_tasks[c]=Spawn(&LinearWorker,c,"ElijahW",c);
    if (!g_lin_tasks[c]) {
      g_lin_ncores=c;
      break;
    }
  }
}

U0 ApBaseline()
{
  ApStart;
  ElijahChat;
  LinearStopMP;
}
