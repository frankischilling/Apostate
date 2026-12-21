# Phase 1 log

The control is veriepicc/Elijah at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`.
The original source, training text, binary files and Unlicense remain in their
original paths. See [the roadmap](Roadmap.md) for the acceptance tests.

## Resume here

The full YaRN run is active on VMware. Check the guest log below before
starting a new job. Use [the checkpoint guide](Models.md) to identify the
SFT output, open it with `OPEN.HC` and run `PAIRTEST.HC` on four CPUs.
VMware tested this path at `873736863e5f3c0d5e2755fc3704e7ea8fed4863`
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

## Full recipe in progress

Pretraining finished on 21 December 2026. [The recipe report](Recipe.md)
records all eight intermediate saves, the final checkpoint, the BPE
and the test commands. The Windows host keeps the verified data disk,
HolyC script, COM1 log and weights in
`%LOCALAPPDATA%\Apostate\P1\RecipeDone`. The eight earlier saves are
in `P1\step025` through `P1\step200`. Leave the originals intact.

Check the second-stage VMware guest before running anything.

```powershell
$root = Join-Path $env:LOCALAPPDATA 'Apostate\P1'
$vmrun = 'C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe'
& $vmrun -T ws list
Get-Content -LiteralPath "$root\Yarn\run.log" -Tail 20
```

The command `vmrun.exe -T ws start Yarn.vmx nogui` boots a separate
15-vCPU, 4,096 MiB VM from the same base image. Its startup file mounts
the separate data disk on E: and runs `LAB.HC`. The disk contains the
verified base checkpoint as `ELIJAH.BIN` and the original BPE. The guest
loads `SFT.HC` and runs only the 20-step YaRN command in
[TRAINING.md](../TRAINING.md). The guest reported `loaded elijah_bpe.bin | seq=2048 | cores=6` and
`resumed ELIJAH.BIN`. Step 0 processed 36,864 targets in 255.7 guest
seconds at 144 tokens/s with loss 3.3286. Step 5 reached loss
3.2379 at 153 tokens/s after 1,448.1 guest seconds. Step 10 reached
3.2271 at 155 tokens/s after 2,619.6 guest seconds.
The COM1 monitor prints overlapping lines and samples the trainer task's
heap every second. Treat that sample as a lower bound on peak memory.

1. Wait for the final step, the save of `elijah_yarn.bin`, `Yarn returned`
   and `P1 done`. Check for errors. Keep an active VM running. Never
   edit its mounted disk. Only after it finishes, power off that test VM
   and archive its log, data disk, weights and tokenizer.
2. Check both files with `audit --pair`. With the separate `P1\Sft\Sft.vmx`
   powered off, place `elijah_yarn.bin` and `elijah_bpe.bin` in the root
   of its `App-flat.vmdk` at offset 1 MiB. Read them back and compare.
   The fresh VM already has the trainer, original data and `LAB.HC`.
   Starting it runs the 150-step SFT command automatically.
3. Archive and check the SFT outputs. Reload for chat and compare the
   model with the original pair on the frozen evaluation before changing
   training. Keep the original weights separate from the new ones.
4. Continue with installed help, HolyC exercises and the data work in
   [the roadmap](Roadmap.md). Leave distribution work for explicit approval.
   Ask before any new reboot or reinstall of the W541.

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
