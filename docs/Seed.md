# First instruction run

[The longer run](Duration.md) tests both checkpoints with the current reader.

The first Apostate fine-tune scored **0/25** on its own and **4/25**
with local features. Elijah earned the same scores. All four passes
came from the Bible reader. Keep the shipped pair as the control.
Do not rely on either model for a command or a quotation.

## Run it in UnholyOS

For either test below on current main, copy `learn/RESUME.HC` alongside
`LONG.HC`. The historical commits below predate [restart support](Restart.md).

Use commit `2f0bc3e380ef561a59be34735793e1f8ed9a66ab`. Follow the
[training disk instructions](Recipe.md) with 15 CPUs and 4 GiB of RAM.
Use the output of the full YaRN stage and the original BPE. Keep the
test questions off the training disk. Put these files side by side
in a fresh directory on the training volume.

```text
src/holyllama.HC
src/core/*
src/inference/*
src/x86/*
src/ui/*
train/*.HC
standalone/PAIR.HC
standalone/BIND.HC
standalone/TURN.HC
learn/FRAMES.HC
learn/LONG.HC
learn/TRAIN.TSV
LICENSE
elijah_yarn.bin
elijah_bpe.bin
```

At the HolyC prompt in that directory, enter

```c
ExeFile("LONG.HC");
ApFineTune("TRAIN.TSV","elijah_yarn.bin","SEED.BIN",96,15,15,0.003);
```

The [dataset](Instructions.md) has 96 conversations. Each of 15
workers drew one conversation per step for 96 steps. The original
Terry optimizer started with fresh momentum. The [format](LongSamples.md)
and schedule differ from the original 150-step, 30-draw SFT. This
comparison tests the whole change. It cannot isolate the effect of
the new examples.

| File | SHA-256 |
| --- | --- |
| `elijah_yarn.bin` | `ab9754dd22f596711277167d4cba029e2044d368bda9c6e98ebc0b5fc2d2644d` |
| `SEED.BIN` or `MODEL.BIN` | `3b88a42b0037f01a03d809f4a01e149ed577e59735ccbc6c79307f031627dd4d` |
| `elijah_bpe.bin` or `MODEL.BPE` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| `MODEL.AP`, version 2 | `868a6f7981c8061458f84614d124a798f67e1d310f7b5ed39e6653d846eae834` |

The 1,509,696 F64 weights passed the finite-value check. Preserve
`SEED.BIN` and its BPE together. Each call to `ApFineTune` starts over
with a fresh schedule and random streams. For a [standalone copy](Models.md)
in a new folder with both files, use

```c
#include "BIND.HC";
BindModel("SEED.BIN","elijah_bpe.bin",TRUE);
ExeFile("OPEN.HC");
```

## VMware training

On 21 December 2026 [UnholyOS on VMware](Recipe.md) processed 103,079
targets in 203.81 guest seconds through the last update. The independently
replayed draws agreed. The [serial log](evidence/VMware/Seed/TRAIN.LOG)
includes overlapping snapshots of one terminal. Step 0 reported loss
6.0576 and step 95 reported 0.5845. The samples changed at each step.
These are training losses. The largest sampled trainer task heap was
877,613,192 bytes. Other tasks and allocations between samples can raise
peak memory further. The monitor warned about an unused argument.

## VMware answers

The [four-CPU comparison](Replay.md) ran each question at temperature
zero, with a limit of 80 tokens per answer. Only the first turn of a
conversation started with a fresh context.

| Skill | Elijah [alone](evidence/VMware/Seed/ELMODEL.DD) | Elijah [with lookup](evidence/VMware/Seed/ELLOCAL.DD) | Seed [alone](evidence/VMware/Seed/ALONE.DD) | Seed [with lookup](evidence/VMware/Seed/LOCAL.DD) | Seed [F64 alone](evidence/VMware/Seed/FULL.DD) |
| --- | ---: | ---: | ---: | ---: | ---: |
| UnholyOS | 0/6 | 0/6 | 0/6 | 0/6 | 0/6 |
| HolyC | 0/6 | 0/6 | 0/6 | 0/6 | 0/6 |
| KJV | 0/7 | 4/7 | 0/7 | 4/7 | 0/7 |
| General | 0/6 | 0/6 | 0/6 | 0/6 | 0/6 |
| Total | 0/25 | 4/25 | 0/25 | 4/25 | 0/25 |

The new model suggested `Cd(I64 return x)` for a question about processor
load. It cited `Jonah 6:20-15` during an arithmetic problem. Both failed.
We printed the replies as text. No command from the model ran.
Lookup changed 12 replies. The same four [Bible turns](Paired.md)
passed. A search for a function still returned the unrelated symbol
`Mount`. The new weights did nothing to correct that match.

| Four CPUs, SSE2 and Q8 KV | Setup, ms | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Seed](evidence/VMware/Seed/CAND.DD) | 56.24 | 0.603 | 11,184 | 257.331 | 5,763 |
| [Elijah](evidence/VMware/Seed/CONTROL.DD) | 35.79 | 0.717 | 10,262 | 254.529 | 4,705 |

The long case includes a 1,920-token prefill. Generation excludes
printing. The two runs used different token sequences and measured
clock rates. The [repeat](evidence/VMware/Seed/REPEAT.DD) and its
[control](evidence/VMware/Seed/ELCHECK.DD) also varied. We cannot
conclude the weights made inference faster. Both used 5,651,664 bytes
of additional resident task heap after setup. The pair takes 12,086,896
bytes on disk. Both the [first window](evidence/VMware/Seed/WINDOW.DD)
and [relaunch](evidence/VMware/Seed/REOPEN.DD) replied, reset and quit.

## Did quantization cause the failures?

On four VMware CPUs, [PREC.HC](../tests/PREC.HC) used the F64 trainer
in forward-only mode as the reference. It compared the next-token scores
with the Q8 matrices and Q8 KV cache used by chat. Both paths saw the
same input at every position. We recorded the highest score before
repetition penalties or sampling. We used only the opening prompt in
each row. The two formats use different numbers of tokens.

| Model | Same top ID across prefixes | Same top ID at prompt end | Mean absolute logit error | Largest error |
| --- | ---: | ---: | ---: | ---: |
| [Seed](evidence/VMware/Seed/PREC.DD) | 357/408 | 10/16 | 0.211658 | 2.003809 |
| [Elijah](evidence/VMware/Seed/ELPREC.DD) | 628/675 | 16/16 | 0.201929 | 2.331358 |

[FULL.HC](../tests/FULL.HC) then generated all 25 Seed answers in F64
with the same role IDs, 64-token history, repetition penalty of 1.12
and greedy sampling. It recomputes the entire prefix for each token,
so its elapsed time tells us little about interactive performance.
Every answer differed from Q8. Both versions earned zero. The F64 run
also produced invalid HolyC and cited a nonexistent chapter of Daniel.
Changing precision alone did not solve the problem.

## Repeat the four-CPU test

The combined driver at `87c63436a8b87d76c5dd3b683f7000c1a78be84a`
adds a numerical comparison and one independent training step. Use a
fresh [replay folder](../APOSTATE.md#compare-a-full-training-run-with-the-shipped-model)
with the shipped files and the version 2 Seed pair. Add `tests/SEED.HC`,
`tests/PREC.HC`, `learn/FRAMES.HC`, `learn/LONG.HC`, `learn/TRAIN.TSV`
and the original `elijah_yarn.bin`. In that directory enter

```c
ExeFile("SEED.HC");
```

Wait for `Found 17 of 17 outputs.` The [14 replay files](Replay.md)
come first, then `PREC.DD`, `SINGLE.DD` and `SINGLE.BIN`. The [short
training check](evidence/VMware/Seed/SINGLE.DD) draws four examples
on four CPUs starting from YaRN. It leaves the candidate alone.
On VMware it processed 340 targets in 1.74 guest seconds. Its loss was
6.1614 and the saved file had SHA-256
`7e8120057c078165fae06f6c3462a395bab2f74714edd4a96fc60489d3079e8d`.
The 25 candidate replies in each setting matched the first run. The
precision report matched byte for byte.

For the slow F64 replay in a disposable guest, add `tests/FULL.HC` to
a copy of the version 2 evaluation folder. In a fresh terminal there,
run `ExeFile("FULL.HC");`. Look for `Finished 16 rows and 25 turns.`
in `FULL.DD`. To compare Elijah's raw scores in another folder, use a
version 1 pair and run `ExeFile("PREC.HC");`.

Use the [host checks](Replay.md#repeat-the-checks) on the archived
reports with `d=docs/evidence/VMware/Seed`. Omit the optional
`ELVAL.DD` argument for the Seed answers. Keep it for the Elijah pair.
Read both transcripts using the [rubric](../tests/heldout.tsv).

## Physical W541

On 21 December 2026 the W541 ran the combined driver at
`87c63436a8b87d76c5dd3b683f7000c1a78be84a` from `C:/APSEED`.
All 62 inputs matched the VM before and after boot. We recovered
all 17 outputs. The kernel fingerprint was `C90195EE2EEC2DB5`.
This comparison predates [live CPU help](Live.md).

| Four CPUs, SSE2 and Q8 KV | Setup, ms | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Seed](evidence/W541/Seed/CAND.DD) | 72.22 | 0.828 | 6,724 | 385.711 | 3,562 |
| [Elijah](evidence/W541/Seed/CONTROL.DD) | 74.28 | 0.846 | 6,621 | 386.818 | 3,550 |

The comparable VMware repeat gave 11,461 and 5,519 tokens/s for Seed.
Both machines matched the same short and long fingerprints for each
checkpoint. Each model added 5,651,664 resident bytes to its task
heap at setup. We did not measure peak system memory.

| Model | Alone | With local help | UnholyOS | HolyC | KJV | General |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Seed | [0/25](evidence/W541/Seed/ALONE.DD) | [4/25](evidence/W541/Seed/LOCAL.DD) | 0/6 | 0/6 | 4/7 | 0/6 |
| Elijah | [0/25](evidence/W541/Seed/ELMODEL.DD) | [4/25](evidence/W541/Seed/ELLOCAL.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

The skill columns include local help. Both models alone scored zero in
each skill. The laptop gave the same answers as VMware. Three Seed
links changed drive or line number. All 11 [source test links](evidence/W541/Seed/SOURCES.DD)
resolved against the installed files. The [array listings](evidence/W541/Seed/CODE.DD)
matched the reviewed code. The [calculator](evidence/W541/Seed/PLAN.DD)
passed its 505 checks. [Workers](evidence/W541/Seed/POOL.DD) stopped
after quit. The [first chat](evidence/W541/Seed/WINDOW.DD) and
[relaunch](evidence/W541/Seed/REOPEN.DD) gave the same short response.

The [one-step training test](evidence/W541/Seed/SINGLE.DD) took
2.58 guest seconds on the W541 and 1.74 on VMware. The W541 processed
340 targets with loss 6.1614. Its sampled task heap reached 317,948,552
bytes. Its checkpoint matched the VMware file byte for byte. The
[precision report](evidence/W541/Seed/PREC.DD) also matched byte for
byte. The full 96-step run and F64 answer replay ran only on VMware.
