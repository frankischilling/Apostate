# Phase 1 log

The control is veriepicc/Elijah at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`.
The original source, training text, binary files and Unlicense remain in their
original paths. See [the roadmap](Roadmap.md) for the acceptance tests.

## Resume here

On 21 December 2026 UnholyOS on VMware reproduced both original files
byte for byte. Read [the recipe](Recipe.md) and [the comparison](Replay.md).
No training VM needs a restart. The tested application and driver are
at `4502ec4e2dfcfeb527613bc565dedbee9172c6b1`. Both copies of the model
scored 0/25 alone and 4/25 with local features. All four passes were
Bible questions. No improved checkpoint has been selected.

The W541 has all 55 verified inputs in `C:/APFULL`. The two earlier
test directories are intact. Ask before each reboot. Once in UnholyOS,
use [the replay commands](../APOSTATE.md#compare-a-full-training-run-with-the-shipped-model).
Keep all 14 files, read them back after returning to Linux and compare
them separately. Do not overwrite the evidence.

Next, build the training split and test role boundaries and longer
samples. Keep the frozen prompts, their answers and all private material
out of the data. Compare at 1,509,696 parameters first. Use fresh
families for blind scoring once prior failures inform a change.

## Earlier checks

VMware tested the [checkpoint loader](Models.md) at `873736863e5f3c0d5e2755fc3704e7ea8fed4863`
with the short trial. Two launch attempts passed after fixes for control
bytes and dollar signs. At `1f6606eadd0d4e76fbbe47deff7d326b9f2f75b6`,
`BindModel` prepared all three files in HolyC. They matched the host
copies byte for byte. The W541 has yet to run this revision.

[The size check](Sizes.md) at `9da8ea29df3fa6736135b36c22b5d63855d2a781`
matched the original trainer's F64 allocation requests. The two larger
designs exceed the current Terry workspace. Neither has been trained.
Check workspace sizing before attempting either one.

The [tokenization test](TokenCost.md) at
`1351f4d5adf343ae42aa2cbff4480a064ba0b2fd` found that 1,352 of 1,359
function names split. A 399-token HolyC example round-tripped exactly
but exceeds the SFT limit. A literal role marker split a single sample
in two. Keep the original recipe intact for the control.

Chat now accepts `/cpus 4`. The [VMware pool
test](Workers.md#changing-the-count-in-chat) at
`dd39c5030eef691441279d68004e9718fabd3da6` verified the count, context
reset and worker shutdown. Include `POOL.HC` in the next W541 test.

On VMware the [paired evaluation](Paired.md) at
`86c5522b1a7922e33423279ee6de4244a49b5026` reproduced all 25 original
answers with local features off. With them on, four Bible turns passed
and the other 21 turns failed. Run `SCORE.HC` on the W541 with the next
candidate. Keep the test questions and replies separate from training.

Standalone commit
`35aad8260298357b280614a115e33ab21a2d4dd3` also passed the
[time budget exercise](evidence/VMware/PLAN.DD) in the four-vCPU VMware
guest with the same shipped model and BPE as [the device tests](Workers.md).
The guest completed 500 three-turn schedules and five boundary checks.
The public example took 41 minutes, then 53 after doubling one job.
The first version mistook “15 minutes each in 1 hour” for two task lengths.
The rerun recognized the 60-minute limit. For a repeat, put
`tests/PLAN.HC` in a fresh standalone folder and run `ExeFile("PLAN.HC");`.
Keep `PLAN.DD`. The calculator, code examples and local reader all run
outside the neural model. Their results are separate from the held-out
model-only score. The W541 still needs the schedule test.

VMware compiled and ran all seven [array listings](Exercises.md) from
the transcript at `1218d30b773989744340ee0b56617d7edaec4e25`. The guest
also passed the installed-help and KJV regression checks. Keep the
compiler diagnostics with the tests. The W541 has yet to run `CODE.HC`.

VMware ran the [installed help checks](Help.md) at
`610736f6586eff9b159a69a94c02a2aa04ed4a8a`. The test covered 14 replies,
eight file links, three declaration links and two separate photo commands.
Repeat `SOURCES.HC` on the W541 during the next hands-on session.
The W541 is back in Linux after the previous run. Check the current
boot state and ask before rebooting.

Both VMware and the W541 ran commit
`63b917963f79c76835fafc4b6996bf5284ba9b7a` with the original pair and
the KJV reader. Both matched 31,102 verse records and all 41 printed
quotations. The 25 original model-only answers were byte-identical and
scored zero on both systems. [The worker report](Workers.md) gives the
numbers for each CPU count. [The reader report](Scripture.md) covers the
earlier implementation and the independent check. Keep the test folders
on the W541 intact. Try four CPUs in interactive chat, measure interrupt
latency and check responsiveness alongside music and the webcam.

On 21 December 2026, standalone commit
`4c855bd3a98e59d4cdc2262b937ffce31bd86b7f` passed the scripted chat
and native three-stage trial on VMware and the physical W541. Both
produced identical checkpoints, tokenizer and greedy replies.
[The report](Baseline.md) includes raw logs, command lines, timings,
hashes and failures. The original model scored 0/25 on the VMware
evaluation. No replacement model has been selected.

## Local archives

On the Windows host, `%LOCALAPPDATA%\Apostate\P1` holds the training
artifacts. The folders `RecipeDone`, `YarnDone` and `SftDone` preserve
the three data disks, startup scripts, serial logs, weights and BPEs.
The eight earlier saves are in `step025` through `step200`. A saved
checkpoint restores weights only. Keep the archives intact.

`FullCode` holds the tested source archive. `APFULL` and
`apfull-inputs.sha256` identify the 55 files copied to both machines.
`Replay01` holds the VMware run. `KJV` is the expanded installed Bible
used by the host checker. The fork carries the source, tests and logs.
The original shipped weights already match the full run.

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
