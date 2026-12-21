// veriepicc's Elijah chat, with the same SIMD ceiling as UnholyOS.
#define ELIJAH_NO_AUTORUN
#include "holyllama.HC"

U0 ApStart()
{
  LinearInitMP;
  if (g_lin_simd_max>ELIJAH_SSE2) {
    g_lin_simd_max=ELIJAH_SSE2;
    g_lin_simd=ELIJAH_SSE2;
  }
}

U0 ApBaseline()
{
  ApStart;
  ElijahChat;
  LinearStopMP;
}
