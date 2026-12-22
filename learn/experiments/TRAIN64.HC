#ifndef AP_TRAIN64_HC
#define AP_TRAIN64_HC

// Enable inside an experimental training task. The reference is the default.
Bool ap_train64=FALSE;
Bool ap_train64_fell_back=FALSE;

I64 ApTrain64Open(I64 width,I64 rows,I64 outputs)
{
  I64 mode=-1;
  if (!ap_train64) return mode;
  if (width>=4 && !(width&3) && rows>0 && outputs>0 && ElijahSIMDLevel()>=ELIJAH_SSE2)
    mode=HQSSEBegin;
  if (mode<0) ap_train64_fell_back=TRUE;
  return mode;
}

asm {
// Preserve the caller's XMM registers and MXCSR. Use F64 round-to-nearest
// with exceptions masked and gradual underflow for each complete matrix.
_AP_TRAIN64_FWD::
  PUSH RBP
  MOV RBP,RSP
  PUSH RBX
  PUSH RSI
  PUSH RDI
  SUB RSP,72
  DU8 0x66,0x0F,0x11,0x04,0x24;                       // movupd [rsp],xmm0
  DU8 0x66,0x0F,0x11,0x4C,0x24,0x10;                  // movupd [rsp+16],xmm1
  DU8 0x66,0x0F,0x11,0x54,0x24,0x20;                  // movupd [rsp+32],xmm2
  DU8 0x66,0x0F,0x11,0x5C,0x24,0x30;                  // movupd [rsp+48],xmm3
  DU8 0x0F,0xAE,0x5C,0x24,0x40;                       // stmxcsr [rsp+64]
  DU8 0xC7,0x44,0x24,0x44,0x80,0x1F,0x00,0x00;        // mov dword [rsp+68],0x1f80
  DU8 0x0F,0xAE,0x54,0x24,0x44;                       // ldmxcsr [rsp+68]
  MOV RDI,U64 [RBP+16]
  MOV RSI,U64 [RBP+24]
  MOV RBX,U64 [RBP+32]
  MOV R10,U64 [RBP+40]
  MOV R11,U64 [RBP+48]
  SHL R11,3
@@ft:
  MOV RAX,RBX
  MOV RDX,U64 [RBP+56]
@@fo:
  DU8 0x66,0x0F,0xEF,0xC0;                            // pxor xmm0,xmm0
  DU8 0x66,0x0F,0xEF,0xC9;                            // pxor xmm1,xmm1
  XOR ECX,ECX
@@fi:
  DU8 0x66,0x0F,0x10,0x14,0x0E;                       // movupd xmm2,[rsi+rcx]
  DU8 0x66,0x0F,0x10,0x1C,0x08;                       // movupd xmm3,[rax+rcx]
  DU8 0x66,0x0F,0x59,0xD3;                            // mulpd xmm2,xmm3
  DU8 0x66,0x0F,0x58,0xC2;                            // addpd xmm0,xmm2
  DU8 0x66,0x0F,0x10,0x54,0x0E,0x10;                  // movupd xmm2,[rsi+rcx+16]
  DU8 0x66,0x0F,0x10,0x5C,0x08,0x10;                  // movupd xmm3,[rax+rcx+16]
  DU8 0x66,0x0F,0x59,0xD3;                            // mulpd xmm2,xmm3
  DU8 0x66,0x0F,0x58,0xCA;                            // addpd xmm1,xmm2
  ADD RCX,32
  CMP RCX,R11
  JB @@fi
  // Match the original four accumulators and pairwise reduction.
  DU8 0x66,0x0F,0x28,0xD0;                            // movapd xmm2,xmm0
  DU8 0x66,0x0F,0x15,0xD2;                            // unpckhpd xmm2,xmm2
  DU8 0xF2,0x0F,0x58,0xC2;                            // addsd xmm0,xmm2
  DU8 0x66,0x0F,0x28,0xD1;                            // movapd xmm2,xmm1
  DU8 0x66,0x0F,0x15,0xD2;                            // unpckhpd xmm2,xmm2
  DU8 0xF2,0x0F,0x58,0xCA;                            // addsd xmm1,xmm2
  DU8 0xF2,0x0F,0x58,0xC1;                            // addsd xmm0,xmm1
  DU8 0xF2,0x0F,0x11,0x07;                            // movsd [rdi],xmm0
  ADD RDI,8
  ADD RAX,R11
  DEC RDX
  JNZ @@fo
  ADD RSI,R11
  DEC R10
  JNZ @@ft

  DU8 0x0F,0xAE,0x54,0x24,0x40;                       // ldmxcsr [rsp+64]
  DU8 0x66,0x0F,0x10,0x5C,0x24,0x30;                  // movupd xmm3,[rsp+48]
  DU8 0x66,0x0F,0x10,0x54,0x24,0x20;                  // movupd xmm2,[rsp+32]
  DU8 0x66,0x0F,0x10,0x4C,0x24,0x10;                  // movupd xmm1,[rsp+16]
  DU8 0x66,0x0F,0x10,0x04,0x24;                       // movupd xmm0,[rsp]
  ADD RSP,72
  POP RDI
  POP RSI
  POP RBX
  POP RBP
  RET1 48

_AP_TRAIN64_BWD::
  PUSH RBP
  MOV RBP,RSP
  PUSH RBX
  PUSH RSI
  PUSH RDI
  PUSH R12
  PUSH R13
  PUSH R14
  PUSH R15
  SUB RSP,56
  DU8 0x66,0x0F,0x11,0x04,0x24;                       // movupd [rsp],xmm0
  DU8 0x66,0x0F,0x11,0x4C,0x24,0x10;                  // movupd [rsp+16],xmm1
  DU8 0x66,0x0F,0x11,0x54,0x24,0x20;                  // movupd [rsp+32],xmm2
  DU8 0x0F,0xAE,0x5C,0x24,0x30;                       // stmxcsr [rsp+48]
  DU8 0xC7,0x44,0x24,0x34,0x80,0x1F,0x00,0x00;        // mov dword [rsp+52],0x1f80
  DU8 0x0F,0xAE,0x54,0x24,0x34;                       // ldmxcsr [rsp+52]
  MOV RDI,U64 [RBP+16]
  MOV R12,U64 [RBP+24]
  MOV R13,U64 [RBP+32]
  MOV RSI,U64 [RBP+40]
  MOV RBX,U64 [RBP+48]
  MOV R14,U64 [RBP+56]
  MOV R15,U64 [RBP+64]
  SHL R15,3
  MOV R11,U64 [RBP+72]
@@bt:
  MOV RAX,RBX
  MOV RDX,R12
  MOV R10,R11
@@bo:
  DU8 0xF2,0x41,0x0F,0x10,0x45,0x00;                  // movsd xmm0,[r13]
  DU8 0x66,0x0F,0x14,0xC0;                            // unpcklpd xmm0,xmm0
  ADD R13,8
  XOR ECX,ECX
@@bi:
  DU8 0x66,0x0F,0x10,0x0C,0x08;                       // movupd xmm1,[rax+rcx]
  DU8 0x66,0x0F,0x59,0xC8;                            // mulpd xmm1,xmm0
  DU8 0x66,0x0F,0x10,0x14,0x0F;                       // movupd xmm2,[rdi+rcx]
  DU8 0x66,0x0F,0x58,0xD1;                            // addpd xmm2,xmm1
  DU8 0x66,0x0F,0x11,0x14,0x0F;                       // movupd [rdi+rcx],xmm2
  DU8 0x66,0x0F,0x10,0x0C,0x0E;                       // movupd xmm1,[rsi+rcx]
  DU8 0x66,0x0F,0x59,0xC8;                            // mulpd xmm1,xmm0
  DU8 0x66,0x0F,0x10,0x14,0x0A;                       // movupd xmm2,[rdx+rcx]
  DU8 0x66,0x0F,0x58,0xD1;                            // addpd xmm2,xmm1
  DU8 0x66,0x0F,0x11,0x14,0x0A;                       // movupd [rdx+rcx],xmm2
  ADD RCX,16
  CMP RCX,R15
  JB @@bi
  ADD RAX,R15
  ADD RDX,R15
  DEC R10
  JNZ @@bo
  ADD RDI,R15
  ADD RSI,R15
  DEC R14
  JNZ @@bt

  DU8 0x0F,0xAE,0x54,0x24,0x30;                       // ldmxcsr [rsp+48]
  DU8 0x66,0x0F,0x10,0x54,0x24,0x20;                  // movupd xmm2,[rsp+32]
  DU8 0x66,0x0F,0x10,0x4C,0x24,0x10;                  // movupd xmm1,[rsp+16]
  DU8 0x66,0x0F,0x10,0x04,0x24;                       // movupd xmm0,[rsp]
  ADD RSP,56
  POP R15
  POP R14
  POP R13
  POP R12
  POP RDI
  POP RSI
  POP RBX
  POP RBP
  RET1 64
};

_extern _AP_TRAIN64_FWD U0 ApTrain64Fwd(F64 *y,F64 *x,F64 *w,I64 rows,I64 width,I64 outputs);
_extern _AP_TRAIN64_BWD U0 ApTrain64Bwd(F64 *dx,F64 *dw,F64 *dy,F64 *x,F64 *w,
                                      I64 rows,I64 width,I64 outputs);

#endif
