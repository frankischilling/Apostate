# Results from the larger instruction set

## Training on VMware

On 21 December 2026 UnholyOS ran the [192-conversation schedule](Wide.md)
at `8bb0c466907f62b762a2dadadc372c54556e2163` with 15 virtual CPUs
and 4 GiB. We kept the 1,509,696 parameters, full YaRN starting
weights, original BPE `438C6D9DA6454555` and 192 updates used for
[Twice](Duration.md). Wide is the name of this data experiment.
The network width stayed at 128.

| Checkpoint | Conversations | Prediction targets | Training seconds | First and last batch loss | Highest sampled trainer heap |
| --- | ---: | ---: | ---: | --- | ---: |
| [Twice](evidence/VMware/Duration/TRAIN.LOG) | 96 | 207,395 | 525.40 | 6.0576, 0.0874 | 877,648,400 bytes |
| [Wide](evidence/VMware/Wide/TRAIN.LOG) | 192 | 222,285 | 469.13 | 6.1169, 0.2843 | 877,697,752 bytes |

The two Wide segments took 247.45 and 221.68 guest seconds. The
terminal reported 472.66 seconds including setup and saves. Other
guest tests shared the host for part of the run. The times cannot
establish a speedup. The batch losses come from different examples.
The heap number excludes other tasks and can miss brief peaks.

The trainer warned about a register variable in `ApRunNames` and
an unused argument in the observer. The serial log repeats the
last few lines while the guest works. After shutdown the host
checked 110,132 targets at step 96 and 222,285 at step 192, including
the RNG positions, schedule, weights and momentum in both saves.

| File | SHA-256 |
| --- | --- |
| `WIDE.TSV` | `b313a3b3f8b7cd1907e155e75e4a540dc1f36a857dc11cf1df5bf8097ed0567b` |
| `MID.BIN` | `4ad8ac0dee6398e3b07f2c55fccb529d6f11deaca9f2d364d6348094cef41dd1` |
| `WIDE.BIN` or `MODEL.BIN` | `fe65df6cf3d42ebd681b3fb8b945db26b4b210f7847168ac504114af3004dd31` |
| `MODEL.BPE` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| `MODEL.AP` | `467b8b826b3194f55606810e980bbf64edbb7cf71bf87d2b452885c48cba8635` |

## Answer quality on VMware

Wide earned **0/75 alone and 24/75 with local help**. On the separate
25 turns about the added lessons, it earned **0/25 and 4/25**. Keep
Elijah as the default. These results give us no reason to scale up
this dataset to a larger model.

The [test driver](../tests/WIDETEST.HC) at
`f4388278d55182811f526fdf83f854bb45e0827e` ran in UnholyOS with
four virtual CPUs, 4 GiB and kernel FNV64 `5E4F2A7A1BD5976A`. Wide
uses format 2, weights `CC683F940849ABD1` and the original BPE.
The four-worker chats used SSE2, Q8 KV, temperature zero, penalty
1.12 and an 80-token limit. Each row started with empty context.

| Questions | Alone | With local features | UnholyOS | HolyC | KJV | General |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| First | [0/25](evidence/VMware/Wide/Rel04/ALONE.DD) | [15/25](evidence/VMware/Wide/Rel04/LOCAL.DD) | 6/6 | 3/6 | 6/7 | 0/6 |
| Second | [0/25](evidence/VMware/Wide/Rel04/RAW.DD) | [5/25](evidence/VMware/Wide/Rel04/HELP.DD) | 0/6 | 0/6 | 5/7 | 0/6 |
| Third | [0/25](evidence/VMware/Wide/Rel04/PLAIN.DD) | [4/25](evidence/VMware/Wide/Rel04/EXTRA.DD) | 0/6 | 0/6 | 4/7 | 0/6 |
| Related topics | [0/25](evidence/VMware/Wide/Rel04/NEAR.DD) | [4/25](evidence/VMware/Wide/Rel04/GUIDED.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

The skill columns cover the whole app. The scores tie [the earlier
three sets](Duration.md) and both [controls on familiar topics](Wide.md#check-the-new-wording-separately).
The reader checked three quotations and one missing reference on the
related set. The model missed both tile boundaries and offered no
useful test for the pens skipping on paper. On the second set it
printed a function returning 10 when asked for an alphabet loop.
The model-only output included three misleading introductions to
commands on the first 75 turns. No generated command ran.

## How much of the training text came back?

We measured both models on the entire combined file. Each prediction
uses the correct preceding tokens, as described in [the recall test](Recall.md#what-recall-measures).
A full match includes the end marker.

| Model | F64 | F64 with penalty | Q8 | Q8 with penalty |
| --- | ---: | ---: | ---: | ---: |
| [Twice](evidence/VMware/Wide/Rel02/RECALL.DD) | 127/259 | 127/259 | 127/259 | 126/259 |
| [Wide](evidence/VMware/Wide/Rel04/RECALL.DD) | 107/259 | 102/259 | 103/259 | 97/259 |

In Q8 with the penalty, Wide matched 47 of the original 128 replies
and 50 of the 131 additions. Twice matched 126 and zero. Wide got
8,682 of 9,210 reply tokens right, up from 5,434. Many replies still
contained at least one mistake. The count of correct tokens can rise
even as the count of complete answers falls. Neither count measures
whether the app can answer a new question.

## Speed on VMware

We stopped the training VM before measuring these four checkpoints
in one boot. All models used the same BPE, four workers, SSE2 and
Q8 KV. The short test begins without prefill. The long test adds
1,920 tokens. Each rate covers the next 50 tokens without printing.

| Model | First sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: |
| [Wide](evidence/VMware/Wide/Rel04/TIME.DD) | 0.629 | 10,446 | 255.928 | 4,666 |
| [Elijah](evidence/VMware/Wide/Rel04/ORIGINAL.DD) | 0.503 | 10,327 | 257.693 | 5,404 |
| [Seed](evidence/VMware/Wide/Rel04/FIRST.DD) | 0.549 | 10,680 | 248.098 | 5,391 |
| [Twice](evidence/VMware/Wide/Rel04/SECOND.DD) | 0.593 | 10,276 | 241.648 | 5,417 |

Wide setup took 38.0 ms. The task heap grew by 5,651,664 bytes after
setup for each model. The first Seed warmup reported only two ticks.
The [clock check](Recall.md#repeat-the-timing-check) discarded that
warmup and accepted all scored passes. Use the measured clock rates.
Different models generate different tokens, and the test order was
fixed. These measurements exclude desktop interaction.

## Physical ThinkPad W541

On 21 December 2026 the W541 ran the same standalone test at
`f4388278d55182811f526fdf83f854bb45e0827e` on its i7-4710MQ with
16 GiB and kernel FNV64 `C90195EE2EEC2DB5`. The app used four of
eight hardware threads. All 65 inputs in `C:/APWIDE` matched before
and after the run. We recovered all 18 outputs. The [Wide pair](evidence/W541/Wide/CAND.DD)
matched the VMware files byte for byte, including the version 2
header, weights `CC683F940849ABD1` and BPE `438C6D9DA6454555`.

| Questions | Alone | With local features | UnholyOS | HolyC | KJV | General |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| First | [0/25](evidence/W541/Wide/ALONE.DD) | [15/25](evidence/W541/Wide/LOCAL.DD) | 6/6 | 3/6 | 6/7 | 0/6 |
| Second | [0/25](evidence/W541/Wide/RAW.DD) | [5/25](evidence/W541/Wide/HELP.DD) | 0/6 | 0/6 | 5/7 | 0/6 |
| Third | [0/25](evidence/W541/Wide/PLAIN.DD) | [4/25](evidence/W541/Wide/EXTRA.DD) | 0/6 | 0/6 | 4/7 | 0/6 |
| Related topics | [0/25](evidence/W541/Wide/NEAR.DD) | [4/25](evidence/W541/Wide/GUIDED.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

All 100 replies in each mode matched VMware apart from load times,
drive letters, CPU counts and live load estimates. The app recognized
the installed LF copy of `WebCam.HC` on both turns. That [launcher
fix](Live.md#two-installed-launchers) accounts for the two extra
passes over the [earlier hardware run](Device2.md#physical-thinkpad-w541).
The [recall report](evidence/W541/Wide/RECALL.DD) and every recorded
prediction matched VMware. Wide still missed every unaided question.

| Model | First sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: |
| [Wide](evidence/W541/Wide/TIME.DD) | 0.825 | 6,749 | 382.430 | 3,583 |
| [Elijah](evidence/W541/Wide/ORIGINAL.DD) | 0.823 | 6,695 | 383.800 | 3,554 |
| [Seed](evidence/W541/Wide/FIRST.DD) | 0.824 | 6,752 | 382.223 | 3,569 |
| [Twice](evidence/W541/Wide/SECOND.DD) | 0.825 | 6,728 | 383.858 | 3,567 |

The same four-worker SSE2 and Q8 test produced matching short and
long token traces for all four models across machines. Wide setup
took 48.1 ms in the timed run. The task heap grew by 5,716,176 bytes
for each model. This test excludes printing and measures neither
peak RAM nor responsiveness while typing, playing music or using
the camera. The [conversation notes](Conversation.md) came later.

## Repeat the run

Use the test revision `f4388278d55182811f526fdf83f854bb45e0827e` for
the scores above. Create a fresh [standalone folder](../APOSTATE.md#prepare-a-standalone-copy).
Keep the shipped files. Add `WIDE.BIN` and `WIDE.TSV` from [the training
run](Wide.md), `SEED.BIN` and `SEED.AP` from [Seed](Seed.md), and
`TWICE.BIN` and `TWICE.AP` from [Twice](Recall.md). Use those names.
Leave the three `MODEL` output paths free. Add these files.

```text
learn/FRAMES.HC
tests/CLOCK.HC tests/WIDETEST.HC tests/COMPARE.HC tests/PAIRTEST.HC
tests/QUEST.HC tests/RECALL.HC tests/MORECALL.HC tests/RELATED.HC
tests/READ.HC tests/VERSES.HC
tests/heldout.tsv as HELDOUT.TSV
tests/transfer.tsv as TRANSFER.TSV
tests/novel.tsv as NOVEL.TSV
tests/related.tsv as RELATED.TSV
```

The 65 inputs include the two optional verse tools for checking the
installation. The first script that tried to bind and run the model raised a compiler
exception before saving any reports. Use the separate driver instead.
At the HolyC prompt in the folder enter `ExeFile("WIDETEST.HC");`.
Wait for `Saved comparison.` Save all 14 DD files, `RECALL.BIN` and the
three `MODEL` files. Follow the [host checks](Wide.md#repeat-the-comparisons)
with `id=CC683F940849ABD1`. Keep the matching `WIDE.TSV` with the
recall outputs for that command. Verify the model and BPE hashes
above, then run the timing check on all four reports.

```sh
/tmp/report --clock "$d/TIME.DD" "$d/ORIGINAL.DD" "$d/FIRST.DD" "$d/SECOND.DD"
```
