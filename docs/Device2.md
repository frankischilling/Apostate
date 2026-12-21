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

All 71 inputs in `C:/AP192` matched the VMware inputs after a fresh
read-only mount. The driver has yet to run there. The [previous
comparison](Seed.md#physical-w541) used the earlier application and
Seed. Keep those results separate.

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
