# Run the three models on one machine

The [combined driver](../tests/DEVICE2.HC) measures Elijah, Seed and
Twice in one boot. It runs all 75 questions with Twice, repeats the
Bible and HolyC checks with the original pair and trains a separate
two-step example. It never runs the code that chat prints. Use a new
folder on a writable volume. Keep the previous tests and Home intact.

## Prepare the folder

Use commit `f3fb3e3920b3b457eabdd624fefade7659793614`. Follow the
[standalone instructions](../APOSTATE.md#prepare-a-standalone-copy).
Keep the original weights and BPE. Put the following files alongside
the standalone files. The [longer comparison](Recall.md) explains
how to make the two version 2 pairs from the training runs.

```text
learn/FRAMES.HC learn/LONG.HC learn/RESUME.HC learn/TRAIN.TSV
tests/CLOCK.HC tests/CODE.HC tests/COMPARE.HC tests/CONTEXT.HC
tests/DEVICE2.HC tests/LIVEHELP.HC tests/PAIRTEST.HC tests/QUEST.HC
tests/READ.HC tests/RECALL.HC tests/TRACEQ.HC tests/VERSES.HC
tests/heldout.tsv as HELDOUT.TSV
tests/transfer.tsv as TRANSFER.TSV
tests/novel.tsv as NOVEL.TSV
elijah_yarn.bin from the full YaRN run
SEED.BIN and SEED.AP from the first fine-tune
TWICE.BIN and TWICE.AP from the longer fine-tune
MODEL.BIN, MODEL.AP and MODEL.BPE from the same Twice pair
```

The clock test reads named files. The chat test uses the second copy
of Twice under the usual `MODEL` names. Verify all 71 inputs against
the same source files on both machines. Leave at least 64 MiB free for
outputs. In UnholyOS, change to the folder and run

```c
Cd("C:/AP192");
ExeFile("DEVICE2.HC");
```

Use the actual folder path. Wait for `Found 25 of 25 outputs.` A lower
count means something stopped early. Preserve the files and the first
error. After the test, `ExeFile("RUN.HC");` opens the original model
in its own task. Use `ExeFile("OPEN.HC");` for Twice. The test runs
leave both pairs intact.

## VMware

On 21 December 2026 UnholyOS on VMware ran the driver with four CPUs,
4 GiB and kernel FNV64 `5E4F2A7A1BD5976A`. All three pairs use BPE
`438C6D9DA6454555`, SSE2 and Q8 KV. The [checkpoint hashes](Duration.md#files-and-hardware)
identify the same files as the earlier run. The three timer samples
per model passed the [clock check](Recall.md#repeat-the-timing-check).

| Checkpoint | FNV64 | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | --- | ---: | ---: | ---: | ---: |
| [Elijah](evidence/VMware/Device2/ORIGINAL.DD) | `9BA5E0CB0028ADC6` | 0.635 | 11,396 | 271.743 | 5,577 |
| [Seed](evidence/VMware/Device2/FIRST.DD) | `4B2D2F7E59DD66EC` | 0.562 | 10,265 | 274.147 | 4,967 |
| [Twice](evidence/VMware/Device2/SECOND.DD) | `922EDDFF0B520255` | 0.578 | 10,889 | 263.650 | 5,606 |

The first warmup for Twice reported two ticks to the first sample.
That reading is implausible. All medians already exclude warmups.
The host checker now warns about a warmup below 1,000 ticks and rejects
a scored sample below that threshold. A deliberately altered second
pass failed. These are unprinted generation rates. The variation from
the [previous run](Duration.md) exceeds many differences between models.

Twice scored 0/75 alone and 24/75 with local features. The [transcripts](evidence/VMware/Device2/)
matched the previous comparison after allowing for load times and
live CPU readings. The guest matched 126 of 128 training replies
under the usual Q8 penalty. The host checked 31,102 verses and all
50 quotations in the two reading scripts. The [live help log](evidence/VMware/Device2/LIVE.DD)
shows the desktop estimate for each CPU and a second reading on request.

The [two-step test](evidence/VMware/Device2/TRAIN.DD) started from
YaRN with four workers and four draws per update. It trained on 340
targets in 1.65 guest seconds, restored the saved files and reached
640 targets after another 1.13 seconds. The two batch losses were
6.1614 and 5.8201. The first weights matched the earlier four-CPU
run. The second checkpoint had SHA-256
`5a714bed4121d37e3a6f80e9f5d896752556808352f74158be582d7d9290a9c8`.

## Physical ThinkPad W541

The W541 ran the same commit on 21 December 2026 with an i7-4710MQ,
16 GiB and kernel FNV64 `C90195EE2EEC2DB5`. All 71 files in `C:/AP192`
matched before and after the run. We recovered all 25 outputs. The
timing test used four of eight logical CPUs, SSE2, Q8 KV and BPE
`438C6D9DA6454555`. All three clock checks passed near 2.494 GHz.

| Checkpoint | FNV64 | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | --- | ---: | ---: | ---: | ---: |
| [Elijah](evidence/W541/Device2/ORIGINAL.DD) | `9BA5E0CB0028ADC6` | 0.835 | 6,664 | 385.912 | 3,556 |
| [Seed](evidence/W541/Device2/FIRST.DD) | `4B2D2F7E59DD66EC` | 0.834 | 6,705 | 385.923 | 3,563 |
| [Twice](evidence/W541/Device2/SECOND.DD) | `922EDDFF0B520255` | 0.834 | 6,685 | 385.898 | 3,570 |

The short test starts without prefill. The long test adds 1,920
tokens. All six token traces matched VMware. Setup for Twice took
47.9 ms. After setup the task heap grew by 6,157,520 bytes on the
W541 and 5,651,664 on VMware. Neither measurement captures peak RAM.
These rates exclude printing. We still need to measure interruption,
typing, audio and webcam use during chat.

| Twice on the W541 | Alone | Local | UnholyOS | HolyC | KJV | General |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| First | [0/25](evidence/W541/Device2/ALONE.DD) | [13/25](evidence/W541/Device2/LOCAL.DD) | 4/6 | 3/6 | 6/7 | 0/6 |
| Second | [0/25](evidence/W541/Device2/RAW.DD) | [5/25](evidence/W541/Device2/HELP.DD) | 0/6 | 0/6 | 5/7 | 0/6 |
| Third | [0/25](evidence/W541/Device2/PLAIN.DD) | [4/25](evidence/W541/Device2/EXTRA.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

The skill columns score the app with local features. Twice lost two
turns on the first set, giving **22/75** against **24/75** in VMware.
The W541 has the same `WebCam.HC` launcher with LF line endings
(68 bytes). The app expected the 70-byte CRLF copy. It refused the
file and then suggested `Cd("::/Demo");` when asked to open the source.
The [live test](evidence/W541/Device2/LIVE.DD) also lost the subject
with Elijah. The installed guide matched the earlier hardware copy.
The declaration for `DocPhoto` was still at line 17 of `RuntimeBMP.inc`.
We checked the CPU count and source links. We have yet to compare
the readings with the visible desktop. A [later VMware test](Live.md#two-installed-launchers)
checks the fix against both versions of the launcher.

All model-only replies matched VMware. The host checked all 31,102
verses and the 50 quotations in the two reading scripts. The HolyC
listings matched [the VMware exercises](Tracing.md). We left them
as text on the W541. All [recall decisions](evidence/W541/Device2/RECALL.DD)
matched, including 126/128 complete replies with Q8 and the penalty.

The [training test](evidence/W541/Device2/TRAIN.DD) ran one update in
2.59 guest seconds and restored the first save in the same boot.
The second update took 1.79 seconds. Both batch losses, all 640
targets and the weights, momentum and restart records at both steps
matched VMware. The highest sampled task heap was 318,704,392 bytes
on the W541 and 318,211,440 on VMware. This short test starts from
YaRN. The full 192 updates ran on VMware.

## Check the output

Copy the 17 DD reports, `VERSES.BIN`, `RECALL.BIN` and the two
sets of `.BIN`, `.MOM` and `.RST` files named `ONE` and `TWO`.
Use the [host build commands](Recall.md#host-checks) and
[verse checker](Scripture.md). From the checkout root, set `d` to
the copied results. Use the expanded installed `KJV`.

```sh
/tmp/report --clock "$d/ORIGINAL.DD" "$d/FIRST.DD" "$d/SECOND.DD"
/tmp/audit --device "$d"
/tmp/audit --recall "$d"
/tmp/verses KJV "$d/VERSES.BIN" "$d/READ.DD" "$d/CONTEXT.DD"
```

Run the three paired checks with `id=922EDDFF0B520255` and the
verified verse export. For a second machine compare the training
saves, recall decisions and token fingerprints with the first machine.
Check source links against each installation. A report count alone
does not establish that the answers or the timings are correct.
