# What changed after 192 updates?

The longer fine-tune learned to reproduce almost every training reply.
It still missed all 75 evaluation turns on its own. Keep Elijah as the
default. The next training experiment needs a wider range of problems
and language. These results give us little reason to repeat the same
96 conversations on a larger model.

## VMware answers

On 21 December 2026 we tested three pairs in UnholyOS on VMware.
Each chat used four CPUs, 4 GiB, SSE2, Q8 KV, temperature zero and
an 80-token answer limit. The guest driver and third set are at
`64abc1c219ecc786131f874eb4921965265a3775`. The [repeat instructions](Recall.md)
include the training commands, input files and host checks.

| Set | Model alone, each | With local features, each | UnholyOS | HolyC | KJV | General |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [First](../tests/heldout.tsv) | 0/25 | 15/25 | 6/6 | 3/6 | 6/7 | 0/6 |
| [Second](../tests/transfer.tsv) | 0/25 | 5/25 | 0/6 | 0/6 | 5/7 | 0/6 |
| [Third](../tests/novel.tsv) | 0/25 | 4/25 | 0/6 | 0/6 | 4/7 | 0/6 |

The skill columns score the complete app. We counted each turn once
against the criterion in its row. The first two sets guided changes
to the reader and exercises. We wrote and froze the third set in this
project after starting the training run, before looking at the replies.
The third set tests new questions. It shares the installed Bible with
the reader and the original pretraining corpus. An existing study note
also covers Ecclesiastes 3. None of the three sets entered training.

On the third set the app quoted Ecclesiastes 3:1, continued to 3:2,
rejected Song of Solomon 12:2 and located Hebrews 12:1. It could
neither explain the race in Hebrews nor identify the man in the
sycomore tree. A link to `HolyC.DD.Z` earned no credit for a switch
statement. The [first set's passing listings](Tracing.md) still
matched the tested text.

| Transcripts | First | Second | Third |
| --- | --- | --- | --- |
| Elijah | [Alone](evidence/VMware/Duration/Elijah/ALONE.DD), [local](evidence/VMware/Duration/Elijah/LOCAL.DD) | [Alone](evidence/VMware/Duration/Elijah/RAW.DD), [local](evidence/VMware/Duration/Elijah/HELP.DD) | [Alone](evidence/VMware/Duration/Elijah/PLAIN.DD), [local](evidence/VMware/Duration/Elijah/EXTRA.DD) |
| Seed | [Alone](evidence/VMware/Duration/Seed/ALONE.DD), [local](evidence/VMware/Duration/Seed/LOCAL.DD) | [Alone](evidence/VMware/Duration/Seed/RAW.DD), [local](evidence/VMware/Duration/Seed/HELP.DD) | [Alone](evidence/VMware/Duration/Seed/PLAIN.DD), [local](evidence/VMware/Duration/Seed/EXTRA.DD) |
| Twice | [Alone](evidence/VMware/Duration/Twice/ALONE.DD), [local](evidence/VMware/Duration/Twice/LOCAL.DD) | [Alone](evidence/VMware/Duration/Twice/RAW.DD), [local](evidence/VMware/Duration/Twice/HELP.DD) | [Alone](evidence/VMware/Duration/Twice/PLAIN.DD), [local](evidence/VMware/Duration/Twice/EXTRA.DD) |

We counted one easily recognized error pattern in model-only replies.
Seed used `HolyC prompt, type` followed by a newline six times. Twice
did so once, and Elijah never did. None gave a valid instruction for
the question. The one from Twice told the user to type an unfinished
directory command when asked about a nonexistent Bible chapter. This
narrow count misses other invented advice. Twice also printed a function
to convert hours to minutes when asked to print the alphabet. No
untested reply ran as code.

## Training and recall

| Run | Updates | Targets | Guest seconds through updates | First and last batch loss | Highest sampled trainer heap |
| --- | ---: | ---: | ---: | --- | ---: |
| [Seed](Seed.md) | 96 | 103,079 | 203.81 | 6.0576, 0.5845 | 877,613,192 bytes |
| [Twice](evidence/VMware/Duration/TRAIN.LOG) | 192 | 207,395 | 525.40 | 6.0576, 0.0874 | 877,648,400 bytes |

The two segments took 235.84 and 289.56 guest seconds. The terminal
reported 532.01 seconds including setup and saves. Other VMs ran
during part of the experiment. Timing includes scheduling delays.
The task heap samples exclude other tasks and can miss transient peaks.
The training log repeats the tail of the terminal while it changes.
The monitor warned about its unused argument. Independent checks matched
all 15 random streams and both target counts.

With each correct prefix supplied, the models predicted the following
numbers of complete training answers, including the end marker.

| Model | F64 | F64 with penalty | Q8 | Q8 with penalty |
| --- | ---: | ---: | ---: | ---: |
| [Seed](evidence/VMware/Duration/Seed/RECALL.DD) | 15/128 | 13/128 | 15/128 | 14/128 |
| [Twice](evidence/VMware/Duration/Twice/RECALL.DD) | 127/128 | 127/128 | 127/128 | 126/128 |

The penalty was 1.12. In that Q8 setting, Twice matched 4,351 of
4,353 answer tokens. The large gain in recall alongside zero passes
on new questions is evidence of memorization. The F64 test here
measures next-token recall. We did not score free-running F64 chat
for Twice.

## VMware speed

The [clock check](Recall.md#repeat-the-timing-check) ran all three
models in one guest at `ad6edd8ae410738c0bf12685480634b5b97440ee`.
The three measured rates were 2.943, 2.951 and 2.942 GHz. The rate
printed at setup reached 3.470 GHz on Seed. We used the measured rates
and discarded the timings from the separate question runs.

| Model | Setup, ms | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Elijah](evidence/VMware/Duration/Clock/ORIGINAL.DD) | 60.68 | 0.669 | 6,497 | 412.141 | 3,819 |
| [Seed](evidence/VMware/Duration/Clock/FIRST.DD) | 46.22 | 0.688 | 7,300 | 350.190 | 4,135 |
| [Twice](evidence/VMware/Duration/Clock/SECOND.DD) | 35.18 | 0.730 | 8,449 | 341.945 | 3,723 |

Each used 5,651,664 bytes of additional task heap after setup. The
long prompt adds 1,920 prefill tokens. The test excludes printing.
The models generated different token sequences in a fixed test order.
These differences alone do not establish a speed advantage.

## Files and hardware

The [original](Replay.md#inputs) and [Seed](Seed.md#run-it-in-unholyos)
hashes remain unchanged. The new version 2 inference pair occupies
12,086,896 bytes. The full saves stay in the training archive.

| File | SHA-256 |
| --- | --- |
| `MID.BIN` | `bb9849fae9044c3aa1c79deb624c6a2949201774470fbb5692e79cd7aee4b242` |
| `TWICE.BIN` or `MODEL.BIN` | `bd627af1d6d46cec489ce5a967d9723da43e57409c70e3c77a8421cd286760cb` |
| `elijah_bpe.bin` or `MODEL.BPE` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| `MODEL.AP` | `206ad342c714d23bc94e03ddfc6e373c4f5436f2461a9213ee6fa93a31c4185c` |

The W541 has run [Elijah](Replay.md) and [Seed](Seed.md#physical-w541)
with earlier versions of the app. There is no physical result for
Twice in this comparison. See [the combined test](Device2.md) for the
next application run and its separate hardware status.
