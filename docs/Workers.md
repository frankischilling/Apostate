# Worker counts and sample reproducibility

The test at `63b917963f79c76835fafc4b6996bf5284ba9b7a` uses the original
Elijah 1.5M checkpoint and byte-level BPE. The files came from
veriepicc/Elijah at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`.
Both systems used SSE2, Q8 dense projections and HolyQuant Q8 KV.
The model has SHA-256
`2d344cca12b014dac3fe2e46cf35d69b237e87cb5632ea61c44386ccfec61cda`.
The BPE has SHA-256
`04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498`.

For the later four-worker timings of all three checkpoints, see the
[combined test](Device2.md). It brackets each run with clock samples.

## VMware

The four-vCPU, 4 GiB guest ran on the same image as [the baseline](Baseline.md).
The host also ran the full pretraining job. The guest reported a different
TSC frequency for each group. The table uses the frequency recorded in
that group. These are [measurements under load](evidence/VMware/Device/WORKERS.DD).

| CPUs | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 1.985 | 3,680 | 1,423.443 | 933 |
| 2 | 0.757 | 2,579 | 943.040 | 1,276 |
| 4 | 1.133 | 1,774 | 1,404.959 | 1,515 |

The reported task heap grew by 5,651,664 bytes after model setup in each
group. That excludes temporary loading buffers, the stacks of other tasks
and the Bible reader. Peak RAM still needs separate measurement.

## Physical ThinkPad W541

On 21 December 2026 the operator ran `DEVICE.HC` from a new standalone
folder on the i7-4710MQ with 16 GiB and eight hardware threads. The kernel
and hardware are described in [the first report](Baseline.md). All 39
input hashes matched the tested files on both machines. After the operator
returned to Linux, the installation was mounted read-only to verify the
inputs and collect the results.

| CPUs | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 2.266 | 2,563 | 1,230.211 | 1,080 |
| 2 | 1.157 | 4,913 | 621.910 | 2,106 |
| 4 | 0.836 | 6,650 | 390.328 | 3,509 |
| 8 | 0.890 | 6,079 | 399.071 | 3,527 |

[Four CPUs](evidence/W541/Device/WORKERS.DD) gave the fastest first sample
at both lengths and the best throughput after a short prompt. Eight gained
about 0.5% on long generation. Its long trace changed to
`935EB4C3047C4376`. The four-CPU trace matched the two-CPU trace on both
machines. Try four for interactive use next. This sweep ran with printing
off. It cannot establish whether music, webcam and typing stay responsive.

## Answer checks

The independent checker matched every verse record from both systems.
Each `VERSES.BIN` had SHA-256
`7b0f1472dfc83fe8eda409172f3f9326105e3a44232eefba2a049422c1215085`.
The [VMware reader run](evidence/VMware/Device/READ.DD) and
[W541 reader run](evidence/W541/Device/READ.DD) passed the same 24 checks
and printed 41 exact quotations apiece. The transcripts differed only in
the CPU count and load time. The Bible test followed the worker sweep,
so neither load was cold.

The model-only answers on both machines matched the original
`ELVAL.DD` byte for byte. Both scored 0/25. The common SHA-256 was
`363f4801354a668606e31379fccad9db5edcefdd14bc3dadbf0257dc38d2166b`.
The KJV reader has separate public tests. The [later replay](Replay.md)
scored 4/25 with lookup enabled on both machines.

## Why sample IDs matter

All four repetitions at each setting returned the same two fingerprints.
One CPU gave `532E7C443C0F2FDA` and `7AF2E510B66696A7`. Two and four gave
`2BC3B5ADB215FB19` and `1F532343A476CF4B`. More speed on a different
sequence does not establish equal quality.

In a separate disposable copy, we removed only the `g_lin_ncores<2 ||`
condition in `ElijahFFNTry` in `MODEL.HC`. This let the single CPU run the
same feed-forward worker as the other settings. The first attempt to load
the files separately raised `Except:Compiler`. A single command file with
both includes worked.

```c
#include "AP.HC"
#include "BENCH.HC"
ApBench(1,TRUE);
```

The [resulting one-CPU run](evidence/VMware/Device/ONEFFN.DD) matched both
multi-CPU fingerprints on all four repetitions. The experiment isolates
the choice of feed-forward path. It does not identify a specific rounding
operation or prove which path gives better answers. The original guard
remains in the fork. Eight CPUs also enable a split attention path at
long contexts.

## Changing the count in chat

On 21 December 2026 the four-vCPU VMware guest ran
`dd39c5030eef691441279d68004e9718fabd3da6` with the same original weights
and tokenizer. To repeat it, add `tests/POOL.HC` to a fresh standalone
folder on a system with at least four CPUs. Run `ExeFile("POOL.HC");`
there. The [transcript](evidence/VMware/POOL.DD) records the five
status checks, including one before the first question. Each showed the
worker pool had stopped. A final check passed after quit. The check reads
the pool flag, worker slots, work flags, CPU count and saved CR4 field.
It does not measure total CPU use or UI latency.

The single-CPU reply ended in “H” and the two- and four-CPU replies
ended in “ti”. The model context stayed at 34 tokens after repeating the
same limit and after five invalid counts. Switching from one CPU to two
cleared it. A change during Bible study kept the reading position from
John 11:35 to 11:36. All 25 default model replies still matched Elijah.
The [W541 run](evidence/W541/Recipe/POOL.DD) also switched worker
counts and stopped the workers on quit. The [comparison](Replay.md)
used four CPUs. Chat still defaults to all available CPUs. Measure
responsiveness alongside other applications before changing that.

[The later clock test](Recall.md#repeat-the-timing-check) checks the counter
against the guest timer before converting ticks into seconds.

## Repeat the comparison

Run [the device driver](../APOSTATE.md) in a fresh folder. Each CPU count
includes the caller. The test stops the pool between groups. For each
count the driver samples 50 token IDs from a fixed seed after a short
prompt and after a synthetic 1,920-token prefill. It folds the IDs into
a 64-bit fingerprint after timing. Discard the first pair of timings and
take the median of the other three as in the baseline.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/report.cpp -o /tmp/workers
/tmp/workers WORKERS.DD
```

The reader rejects missing rows and inconsistent traces within a group.
It flags differences between groups. Changing the first fingerprint in
a copy of the report caused the check to fail. The original short and long
baseline reports still give the same medians. Use [the verse checker](Scripture.md)
for `READ.DD` and `VERSES.BIN`. Compare the raw `ELVAL.DD` with
[the original model-only replies](evidence/VMware/ELVAL.DD).
