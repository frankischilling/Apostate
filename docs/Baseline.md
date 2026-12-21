# First native run, 21 December 2026

Both systems trained the same three trial checkpoints byte for byte. Both
gave the same wrong answers. This establishes a working path through the
trainer and chat. The [full recipe](Recipe.md) later reproduced the
shipped files on VMware.

## What ran

* Application and native trial at `4c855bd3a98e59d4cdc2262b937ffce31bd86b7f`.
  All 31 files matched after reading each disk back. The standalone set
  occupies 16,479,800 bytes before filesystem overhead and test outputs.
* Original model, tokenizer, trainer, data and license from
  [veriepicc/Elijah](https://github.com/veriepicc/Elijah/tree/8fdcf9be524ff8a5139bae72c1f1161e79f909fc).
  The model has 1,509,696 F64 parameters. Both machines used Q8 dense
  projections, SSE2 and HolyQuant Q8 KV, with a 2,048-token context.
* VMware Workstation 17.6.4 build 24832109 on an i7-13700H, BIOS, four
  vCPUs, 4,096 MiB, networking off. The guest booted a private copy of an
  existing UnholyOS IDE image. Its original SHA-256 was
  `1cd14671d76d637544cc6db6d9607c55b215b5a641ea92c15a001ecd066a8a0d`.
  The source commit for this image is unknown. A test floppy selected
  boot entry 1. A private Home startup script mounted the separate app
  disk and ran the commands in [APOSTATE.md](../APOSTATE.md). The first
  DVD boot established kernel startup only. The reported tests used the
  hard drive and no ISO.
* Physical ThinkPad W541, i7-4710MQ, eight logical CPUs, 16 GiB.
  `Kernel.BIN.C` matched the archived W541 image for UnholyOS
  `fb4a12e5973eb69fed27c9507107aefda96e1e25` by SHA-256
  `54c539711fff3b7f734f7774f05c4f952b6e81133e3983d8f9a3b838302421b7`.
  This identifies the kernel only. The operator started the tests at the
  UnholyOS prompt. After the return to Linux, we read the reports and
  hashes from the test directory on the read-only mounted volume.

## Inference with the shipped checkpoint

| Measurement | [VMware log](evidence/VMware/RESULT.DD) | [Physical W541 log](evidence/W541/RESULT.DD) |
| --- | ---: | ---: |
| First application load, seconds | 1.112 | 0.102 |
| Short prompt, first sample in ms | 1.488 | 0.896 |
| Short prompt, tokens/s | 3,012 | 6,040 |
| 1,920-token prefill, first sample in ms | 748.213 | 398.750 |
| 1,920-token prefill, tokens/s | 2,408 | 3,517 |

The VMware host was also running a 15-vCPU training VM. The OS kernels
and CPU counts differ. Use these figures as separate observations. An
idle-host rerun is still due.

`TEST.HC` ran `/help`, `/temp 0`, `/len 8`, a question, a follow-up,
`/stats`, `/reset` and `/quit`. Both sessions went from 34 to 58 tokens,
then to zero. “What is love?” produced `the word of eth in ti`. “And why?”
produced `the wife of Isra`. The context persisted but the answers did
not make sense.

`BENCH.HC` reuses the original benchmark seed, prompt, sampler settings
and synthetic prefill. First sample includes prefill and prompt processing.
Throughput covers 50 samples and their forward passes with printing off.
The load timer covers file checks, model load and worker setup. It excludes
source compilation. Each length ran four times. Discard the first and
take separate medians over the last three. These measurements exclude
interactive redraw and per-turn worker startup. They do not establish
typing, camera or audio responsiveness.

One upstream eight-token run printed `-17256.3 tok/s`. A preliminary timing
probe also printed an implausible `74102533700.0 tok/s`. Both readings
were discarded. The current test records integer TSC deltas and the
guest's reported frequency. Recalculate the table from the raw logs with

```sh
g++ -std=c++20 -O2 -Wall -Wextra -pedantic tests/report.cpp -o /tmp/ap-report
/tmp/ap-report docs/evidence/VMware/RESULT.DD docs/evidence/W541/RESULT.DD
```

Separate VMware checks rejected a changed merge byte in a same-size BPE
and a different checkpoint under the shipped ID. Rerunning the trial in
the same folder preserved the outputs. The control rejected AVX2, and
scalar projections with F64 KV generated eight tokens and quit. The
launcher opened a separate user task at the chat prompt. The scripted
turns ran in the test task. Escape latency and interactive relaunch still
need a timed check on hardware.

## Short training trial

| Measurement | [VMware log](evidence/VMware/TRIAL.DD) | [Physical W541 log](evidence/W541/TRIAL.DD) |
| --- | ---: | ---: |
| Elapsed guest seconds through the last weight check | 109.91 | 76.69 |
| Encoded Q&A pairs | 337 | 337 |
| SFT loss before the single update | 7.0068 | 7.0068 |
| Tokens generated after loading the result | 8 | 8 |

Both used one update at each stage. Pretraining drew two 128-token
sequences on two workers, YaRN drew one 2,048-token sequence on one worker,
and SFT drew two pairs on two workers. The original SFT log omits their
exact token count. Replaying the original two RNG streams in the host
audit predicts 152 SFT targets, or 2,456 training targets in the trial. The earlier standalone training-only run in VMware
took 45.36 seconds before the full training job began. It produced the
same files. The final trial answered “What is love?” with
`; ese are the LOentselcovenantese are the sel`. Do not select these
weights for chat.

| File | SHA-256 on both machines |
| --- | --- |
| elijah_sft_2048.bin | `2d344cca12b014dac3fe2e46cf35d69b237e87cb5632ea61c44386ccfec61cda` |
| elijah_bpe.bin and TRY.BPE | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| BASE.BIN | `0921fa725826239dd42f6a8b6235f78ed3792f004c0ee7d708aa07ceb2e87676` |
| LONG.BIN | `f2c83b5130eba34b66818efc322fabd8e59768a76057eff3d6df1976e80d77ab` |
| TUNED.BIN | `7deff1044d307ac5bb74b027e106136f6a7041d18dfa87e5bb609c83ad5aa9ff` |

From the checkout, run the read-only audit. Omit the directory argument to
check just the original inputs. Supply the folder with the four trial files
to check sizes, headers, finiteness and distinct weights too.

```sh
g++ -std=c++20 -O3 -Wall -Wextra -pedantic tests/audit.cpp -o /tmp/ap-audit
/tmp/ap-audit /path/to/trial
```

The tokenizer round-tripped the 4,164,671-byte corpus in 1,513,113 tokens.
It used seven tokens for `DocPhoto`, five for `MAlloc`, three for `I64`,
two each for `->` and `!=`, 17 for `::/Misc/Bible.TXT.Z`, eight for
`~/Sight.BMP` and six for `<|end|>`. Code can contain the delimiter.

## Held-out answers

The [frozen set](../tests/heldout.tsv) has SHA-256
`8f73154b293486d5be2bb5fe5483be592e0a17d6b843afe042901ae9ab2a78e4`.
None of its 25 prompts occurred verbatim in the original Q&A. For a fresh
VMware run, copy `tests/EVAL.HC` and the TSV into the standalone folder.
Use `HELDOUT.TSV` on FAT32. The first lowercase filename failed to open.
Run `ExeFile("EVAL.HC");` from that folder. The driver passes only questions
to the original `ElijahStream`, resets between rows and retains context
within a row. It uses temperature zero, an 80-token cap and the original
system prompt. Keep the TSV and transcripts out of training.

| Skill | Original Elijah on VMware | Observation |
| --- | ---: | --- |
| UnholyOS | 0/6 | No working command, source location or useful clarification |
| HolyC | 0/6 | No compilable answer to either code request |
| KJV | 0/7 | Invented text for Jude 2:1 and missed the valid passages |
| Conversation and reasoning | 0/6 | Failed the arithmetic and the correction, left the ordering question blank |

[All 25 replies](evidence/VMware/ELVAL.DD) were scored by reading each
turn against its criterion. Two were empty. No generated code was run.
The W541 has no held-out score yet. Neither a retrained candidate nor
lookup has been scored. Peak RAM and performance under interactive load
remain unmeasured.
