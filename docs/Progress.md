# Phase 1 log

The control is veriepicc/Elijah at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`.
The original source, training text, binary files and Unlicense remain in their
original paths. See [the roadmap](Roadmap.md) for the acceptance tests.

## Native recipe

The four-vCPU VMware trial reached all three saves. The full 15-vCPU
pretraining job runs on a separate writable disk. Keep its outputs apart
from the shipped checkpoint. Record the final loss and verify the saved
weights before moving to YaRN.

## Source review

* `src/core/BPE.HC` learns 768 merges from at most the first 65,536 bytes.
  It applies those merges in order to the whole corpus. The original corpus
  contains 1,513,113 tokens. The longest original Q&A uses 108 tokens.
  `train/SFT.HC` drops pairs above 128 tokens or at least 4,096 bytes.
* Seven 128-wide layers share the embedding and output table. Each has four
  query heads, two KV heads and a 384-wide SwiGLU. Training recomputes
  attention rows in the backward pass. Terry uses sign momentum on tables
  and a warmup to five Newton-Schulz iterations on dense matrices.
* `train/TRAINMOD.HC` writes seven 64-bit header fields and 1,509,696 F64
  weights. The header omits context, tokenizer, optimizer, step and RNG state.
  Loading with a new sequence length rebuilds RoPE. Each training call
  allocates fresh momentum, restarts warmup and resets worker seeds. The
  periodic save runs after zero-based steps 25, 50 and so on. It overwrites
  the same path. SFT saves only at the end.
* `src/inference/MODEL.HC` quantizes dense matrices on load. Switching KV to
  F64 retains those Q8 matrices. The original sampler uses GodBits for chat
  and a fixed seed for benchmarks. The upstream loader can fall back to
  other filenames. Apostate should always name its pair explicitly.
* The existing UnholyOS launcher caps SIMD at SSE2. The installed KJV lives
  at `::/Misc/Bible.TXT.Z`. Terry A. Davis's `Adam/God/GodBible.HC` and the
  UnholyOS `GodBible.UCPP` use book and line tables. Check `BibleLine2Verse`,
  `BibleDoc` and `BibleVerse` against the target build. The latter searches
  forward for text and prints lines. An exact verse match needs independent
  boundary checks. Never quote the cleaned training corpus.
