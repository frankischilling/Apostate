# Phase 1 log

The control is veriepicc/Elijah at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`.
The original source, training text, binary files and Unlicense remain in their
original paths. See [the roadmap](Roadmap.md) for the acceptance tests.

## Resume here

The [4 GiB and 8 GiB VMware runs](MemoryProfiles.md) used the rebuilt
stock UnholyOS disk. The shipped model's focused replies and
inference traces matched across both guests. The new desktop probe
finished 128 prompts in both guests and accepted Enter during a
reply in the 4 GiB run. The later Enter in the 8 GiB run arrived
after chat closed. Reserve the ThinkPad for the finished build.

The [count calculator](Conversation.md#count-items-across-follow-ups)
passed 144 three-turn checks and ten boundary cases in VMware. The
first mixed set now gives 37 items and then 39 when two are returned.
The combined mixed score is 37/75. All 100 model-only replies across
the mixed and related sets matched the control. The [ThinkPad replay](Escape.md#thinkpad-one-command-results)
used the earlier chat revision.

The [SSE2 training comparison](TrainingSpeed.md) took 35.2 guest seconds
for two 7M pretraining updates and 10.2 seconds for eight 1.5M SFT
updates. The scalar controls took 117.1 and 24.1 seconds. The SFT
checkpoints gave different model-only replies and both failed the
held-out tasks. SSE2 remains optional and the shipped model stays the
default.

The earlier 7M pretraining disk and partial checkpoints were wiped.
The rebuilt trainer reproduced the [workspace seed](Workspace.md#repeat).
It [saved and verified long-context checkpoints](MemoryProfiles.md#train-the-7m-shape-for-one-long-context-update)
with two workers at 4 GiB and four workers at 8 GiB. Six workers
ran out of memory at 8 GiB with the original activation layout. The
optional shared SwiGLU buffer reduced sampled heap by 36 MiB and
matched the short control checkpoint byte for byte.

Both RAM profiles opened the same provisional 7M pair in standalone
chat. The KJV reader worked and the model's river reply was garbled.
The [75-turn replay](MemoryProfiles.md#score-the-one-update-checkpoint)
scored 0/75 with the model alone and 37/75 with local features,
the same assisted score as the shipped pair.
Full pretraining restarted on Windows VMware in
`Pretrain7M/Train.vmx` with 8 GiB and 15 vCPUs. It uses the original
Bible, BPE, seed and 215-update schedule with the compact Terry
workspace and SSE2. The application disk contains the exact command
in `RUNTRAIN.HC`. Wait for step 214 and the final `OUT.BIN`
save in `run.log` before extracting the weights for the context
extension. Keep the 1.5M pair as the standalone default.

The [pretraining restart test](PretrainRestart.md#what-ran-on-vmware)
matched the uninterrupted 7M weights, momentum and worker states
after a fresh VMware boot. The test used 128 positions. The
two-update conversation trainer check also matched the previous
code byte for byte. The local `Yarn7M/Train.vmx` folder has the
tested trainer and a 1 GiB app disk. After pretraining finishes,
verify the final weights and copy them there as `PRE.BIN`. The
staged command saves at updates 1, 5, 10, 15 and 20.
The local `Advance-Pretrain7M.ps1` runner waits for the final
pretraining save, checks the weights and BPE, then starts context
extension. Its log records whether it reached the handoff.

The [original Q&A fine-tuning patch](SftRestart.md) passed a 7M
cross-boot comparison. The usual call, uninterrupted segment and
resumed segment saved identical weights. A separate 4 GiB guest
saved one 30-sample update with eight workers. The local
`Sft7M/Train.vmx` is staged with the same trainer and saves every
25 updates. The local `Advance-Yarn7M.ps1` runner waits for update 20,
checks its files, copies the weights as `YARN.BIN` and starts that
fine-tune. Use the finished Q&A model as the 7M control before
testing Apostate's longer lessons. Compare both on the frozen
question sets with and without local features.

The local `Advance-Sft7M.ps1` runner checks the 150-update save
against the 345,618-target replay and stages it in
`FinalEval7M/Train.vmx`. That 4 GiB guest runs the three mixed
question sets, the three reasoning sets and the answer-order test
from a separate app disk, then archives the reports under `results`.
The rehearsal used the one-update checkpoint `D90B2B5616C8C7B5`
on a copy of that disk. It saved all 11 reports. The host counted
225 chat turns across nine transcripts, verified the model ID in
every conversation and matched the four earlier benchmark traces.
The answer-order report also matched its earlier run byte for byte.

The [balanced instruction comparison](BalancedLessons.md) uses the
same 384 lessons in both 1.5M runs. A four-update check matched the
balanced restart byte for byte. The uniform control saved all 192
updates in `MixUniform15`. The local `Advance-Mix15.ps1` runner
collects its files, starts `MixBalanced15`, then checks both sets of
restart records and stages the weights in `MixEval15`. Its log and
the per-guest `run.log` files are under `%LOCALAPPDATA%\Apostate\VMware`.
The paired results will determine whether to try the sampler with the
finished 7M Q&A checkpoint.

The [answer-order test](ChoiceProbe.md) gives the shipped Q8 model
2/12 questions correct in both orders and the provisional 7M model
1/12. Use it to see which answer preferences change between F64 and
Q8 when comparing the trained candidates.

The [Scripture search check](ScriptureSearch.md) passed 25/25 focused
turns with local features and 0/25 with the model alone. It verified
all quoted words, including phrases across verse breaks and ranges
across chapters. The reader now lets you pick from repeated matches.
Earlier mixed and related scores stayed at 35/75 and 5/25. The
current one-command kit includes the Scripture check and passed its
VMware rehearsal. The [ThinkPad replay](Escape.md#thinkpad-one-command-results)
returned all 13 reports from `C:/APSC26F`, with all 57 inputs verified.
The 33 printed verses, 25 runtime declaration links and 12 guide
links checked out. The story load finished before Enter, leaving
typing under load unverified in this run.

The [runtime lesson check](RuntimeLessons.md) passed 25/25 turns with
local features and 0/25 with the shipped weights alone on VMware.
The mixed score rose from 31/75 to 35/75. All five printed functions
compiled and ran in a disposable guest. The [one-command test](Escape.md#run-the-checks-with-one-command)
now includes the runtime suite. The [ThinkPad results](RuntimeLessons.md#physical-thinkpad-w541)
cover the same runtime answers and the links on that build.

The [compact Terry workspace](Workspace.md) reduced sampled heap by
50 MiB and matched all three 1.5M checkpoints, momentum and restart
record byte for byte. A short 7M run fit in the 4 GiB VMware guest.
Its fresh eight-worker conversation stage and standalone launch
passed. Its generated river reply was unusable. Keep the 1.5M pair
for the W541 and compare larger models only after longer training.

The [one-command desktop check](Escape.md#run-the-checks-with-one-command)
passed its VMware rehearsal. It combines the current guide and
comparison tests and accepts one Enter while chat runs. The W541
used the shipped pair in the later one-command replay above.

The [mixed lesson run](MixedLessons.md) finished 192 updates and resumed
at 96 on VMware. The candidate scored 0/75 on its own and 31/75 with
local features. It missed all 25 new transfer turns. Its Q8 recall on
the original lessons dropped to 85/259. Keep Elijah as the default.
Use fresh problem families and measure retained skills on the next
training trial. The W541 comparison build and measured typing check
remain open.

The [comparison check](Ordering.md) on VMware at
`8fa344174cd31cf10a63b8b211a42f5db8259335` passed 25/25 turns with
local help and 0/25 with the shipped model alone. The mixed score rose
to 31/75. The app keeps corrections, points out conflicting premises
and asks for missing ones. The W541 has run the same model files in
the guide build. The comparison build has only run in VMware.

The [chat-start training run](ChatStart.md) reached 192 updates in
VMware and recalled 217/259 training replies, up from 170/259 with
the YaRN start. It scored 0/75 alone and 0/25 on each reasoning set.
Both pairs scored 30/75 with local features. Keep the shipped Elijah
pair. Use fresh examples and problem families for another training test.

The [guide follow-up check](Help.md#manual-titles-and-follow-ups) at
`42bcab4f07c1635e160ae888f8494b399aeed6da` passed on VMware and the W541.
On VMware all four sets of model-only replies matched the earlier run.
Local features scored 30/75. Two new passes came from finding and
reopening the File Manager guide. Leave `C:/APGUIDE` intact. The W541
returned to Linux after the [live check](Escape.md#typing-music-and-video).

The [reply-only training run](ReplyTraining.md) reached 192 updates and
137,015 reply targets in VMware. It recalled 170 of 259 replies under
the usual Q8 settings, up from Wide's 97. All three models missed the
25 new reasoning turns. Keep Elijah as the default. Use fresh problem
families for the next blind test.

The [Escape check](Escape.md) at `e98cc5a965601d08c682bb98eabf494b0b6e3f39`
passed in VMware and on the W541 with the original pair. Both caught the
first prompt batch, kept the partial reply and stopped the workers. The
VMware rerun matched the earlier answers apart from load times and live
CPU readings. The W541 returned to Linux. Leave `C:/APESC` intact. The
conversation suite and a measured typing run still need hardware logs.

The [W541 comparison](Breadth.md#physical-thinkpad-w541) is complete.
Leave `C:/APWIDE` and the earlier test folders intact. Ask before
each physical reboot. Include the newer conversation checks in the
next hardware run.

The [conversation check](Conversation.md) at
`86e2cef8e5d2e94375805000a4c10db3ac88a516` used the original Elijah
pair on four VMware CPUs. Local features scored 28/75. Corrections and
two separate labels account for the four new passes. The model alone
still scored zero. The third set and the 25 related turns did not
improve. Use new situations before claiming broader gains.

## Expanded training

The [expanded run](Breadth.md) finished in UnholyOS on VMware.
Trainer `8bb0c466907f62b762a2dadadc372c54556e2163` used 192 conversations,
192 updates and 222,285 targets. Both saves passed `audit --wide`.
The [test driver](../tests/WIDETEST.HC) at
`f4388278d55182811f526fdf83f854bb45e0827e` tested Wide
`CC683F940849ABD1` with the original BPE and version 2 framing.
Wide scored 0/75 alone and 24/75 with local features on both systems.
All 65 inputs matched and the W541 produced all 18 outputs.
Keep the 25 [related questions](../tests/related.tsv) separate.
Elijah, Twice and Wide each scored zero alone and four with the reader
on that set. Keep Elijah as the default.

The [launcher fix](Live.md#two-installed-launchers) at
`240c189b568b2c480d8807040cb02a3a9877e945` passed in three disposable
VMware guests. The two shipped versions gave the same answers. The
edited file produced a warning on both turns. On the W541, Wide recognized
the installed launcher on both turns and printed the editor command.

The [combined driver](Device2.md) at
`f3fb3e3920b3b457eabdd624fefade7659793614` produced all 25 outputs
on both machines. All 71 inputs matched on the W541 after the test.
Keep `C:/AP192` and the earlier runs intact. The machine returned to
Linux. Ask before each physical reboot.

Twice scored 0/75 alone on both. With local features it scored
24/75 on VMware and 22/75 on the W541. The two lost turns exposed
a line-ending check on `WebCam.HC`.
The two short training saves matched byte for byte across machines.

## Training duration

[Twice](Duration.md) finished on VMware. Trainer `7ea889590f59aacc7d3c27c8bf17a69dadbf2567`
ran 192 updates over 207,395 targets. Use `tests/QUEST.HC` and
`tests/RECALL.HC` at `64abc1c219ecc786131f874eb4921965265a3775`.
The [clock check](Recall.md#repeat-the-timing-check) and host tools
are at `ad6edd8ae410738c0bf12685480634b5b97440ee`. Twice uses the
original BPE, format 2 and FNV64 `922EDDFF0B520255`. Training recall
rose to 126/128 with Q8 and the usual penalty. In VMware all three models
scored 0/75 alone and 24/75 with local features. Keep Elijah as the default.

Keep the question sets out of training and retrieval. The expanded run
doubled the number of conversations at the same model size.

## Earlier VMware checks

[The array tests](Tracing.md) at
`7a4d17ec27057225d0d9c7fd10d9a394b87078a9` passed 19 checks on VMware.
The original model scored zero on both sets. Local features scored
15/25 and 5/25. Both sets now measure known failures. The W541 later
printed the same listings in the combined test.

[The restart test](Restart.md) at
`820fb22484da4fa662b702a7f316f9cceae4891a` matched all three files
after one more update on a fresh VMware boot. Use `ApSegment` with
a new name and the same total steps for each save. This applies to
the conversation trainer. Keep the original Elijah sources unchanged.

[The passage test](Passages.md) at
`c06c41a956e3ca7e0da493e2049a58fb10a32b39` used the shipped pair on
four VMware CPUs. Local answers scored 12/25 and 5/25 on the two sets.
Both model-only scores remained zero. The [live help test](Live.md)
had clock readings that disagreed. Check the guest clock before
comparing speeds. The W541 passed both reading scripts in the
combined test. Compare its live CPU estimate with the desktop display.

## First instruction run

The [first instruction run](Seed.md) trained in UnholyOS on VMware at
`2f0bc3e380ef561a59be34735793e1f8ed9a66ab`. It used [96 original
conversations](Instructions.md) and the full YaRN checkpoint. The
15-CPU trainer made 96 updates over 103,079 targets. Its version 2
pair has FNV64 `4B2D2F7E59DD66EC` for the F64 file and
`438C6D9DA6454555` for the tokenizer.

Seed scored 0/25 in F64 and Q8 alone and 4/25 with local features.
Keep Elijah as the default. Investigate invented commands. Expand the data by source
family and measure transfer on fresh questions before scaling.

The combined driver at `87c63436a8b87d76c5dd3b683f7000c1a78be84a`
produced all 17 outputs on [both machines](Seed.md#physical-w541).
The four-CPU training step and precision report matched byte for byte.
Preserve `C:/APSEED` and the earlier folders. The W541 returned to
Linux. Ask before each reboot.

## Reproducing Elijah

On 21 December 2026 UnholyOS on VMware reproduced both original files
byte for byte. Read [the recipe](Recipe.md) and [the comparison](Replay.md).
No training VM needs a restart. The tested application and driver are
at `4502ec4e2dfcfeb527613bc565dedbee9172c6b1`. Both copies of the model
scored 0/25 alone and 4/25 with local features. All four passes were
Bible questions. No improved checkpoint has been selected.

The W541 finished the same replay. Its 55 inputs matched the VMware
files, and all 14 outputs passed the comparison checks. The [hardware
report](Replay.md#physical-thinkpad-w541) gives the timings, scores and
raw answers. Its training run was the short trial. VMware ran the
full training recipe.

The [longer training check](LongSamples.md) passed on VMware at
`8702b3f6c320604892fdae419dac6356500c2271`. The trainer matched the
original one-step weights and then handled a 377-token listing. Version 2
uses separate role IDs. The test weights are disposable.
Keep the frozen prompts, their answers and all private material out of
training. Use fresh families for blind scoring after working on failures.

## Earlier checks

VMware tested the [checkpoint loader](Models.md) at `873736863e5f3c0d5e2755fc3704e7ea8fed4863`
with the short trial. Two launch attempts passed after fixes for control
bytes and dollar signs. At `1f6606eadd0d4e76fbbe47deff7d326b9f2f75b6`,
`BindModel` prepared all three files in HolyC. They matched the host
copies byte for byte. The W541 later ran the reader with the full model.

[The size check](Sizes.md) at `9da8ea29df3fa6736135b36c22b5d63855d2a781`
matched the original trainer's F64 allocation requests. The two larger
designs exceed the current Terry workspace. Neither has been trained.
Check workspace sizing before attempting either one.

The [tokenization test](TokenCost.md) at
`1351f4d5adf343ae42aa2cbff4480a064ba0b2fd` found that 1,352 of 1,359
function names split. A 399-token HolyC example round-tripped exactly
but exceeds the original SFT limit. A literal role marker split a single sample
in two. Keep the original recipe intact for the control.

Chat now accepts `/cpus 4`. The [VMware pool
test](Workers.md#changing-the-count-in-chat) at
`dd39c5030eef691441279d68004e9718fabd3da6` verified the count, context
reset and worker shutdown. The W541 repeated this in the full replay.

On VMware the [paired evaluation](Paired.md) at
`86c5522b1a7922e33423279ee6de4244a49b5026` reproduced all 25 original
answers with local features off. With them on, four Bible turns passed
and the other 21 turns failed. Keep the test questions and replies
separate from training.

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
model-only score. The W541 passed the same schedule checks.

VMware compiled and ran all seven [array listings](Exercises.md) from
the transcript at `1218d30b773989744340ee0b56617d7edaec4e25`. The guest
also passed the installed-help and KJV regression checks. Keep the
compiler diagnostics with the tests. The W541 later printed matching code.

VMware ran the [installed help checks](Help.md) at
`610736f6586eff9b159a69a94c02a2aa04ed4a8a`. The test covered 14 replies,
eight file links, three declaration links and two separate photo commands.
The W541 passed the same source checks during the full replay.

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
`Replay01` holds the VMware run. `HWFull` holds the laptop reports and
copies of the four files for checking links. `KJV` is the expanded Bible
used by the host checker. The fork carries the source, tests and logs.
The original shipped weights already match the full run. `Frame02` and
`Learn04` hold the longer training tests. `Regress` holds the repeat
of the version 1 comparison.

`TeachDone` holds the instruction run, training disk and `SEED.BIN`.
`SeedPair` holds the version 2 pair and manifest. `SeedTest` holds the
first evaluation. `Drift01` and `Drift02` compare logits. `Teacher1`
holds the F64 answers. `Both1` holds the combined run. `APSEED` and
`apseed-inputs.sha256` identify the files sent to the W541. `HWSeed`
contains the hardware results and four source files. `Unseen01`
holds the initial transfer run. `Live02` holds both sets with live help.
`Context2` has the passage tests. `Stop02` and `Resume01` are the two
boots for `audit --resume`. `Regress1` holds the repeated one-step checks.
`Trace03` holds the array and score transcripts. `Proof01` holds the
reviewed code, test drivers and results from the second guest.

`TwiceDone` contains the two complete saves and original disk.
`TwicePair` holds the new version 2 pair. `Ask01`, `Ask02` and
`Ask03` hold Elijah, Seed and Twice. `Recall01` has Seed's recall
test. `Ask03` contains the Twice recall test. `ClockIn` and `Clock01`
contain the inputs and reports from the combined clock run.
`AP192` and `ap192-inputs.sha256` identify the 71 verified inputs.
`Dev192` holds the VMware results. `HW192` holds the W541 reports,
verse export, recall decisions and both sets of training files.
`CamChecks` holds the three launcher files. `CamLF`, `CamCR` and
`CamEdit` hold the corresponding VMware runs.
See [the test commands](Recall.md) before starting another run.

`Learn02` holds the eight new functions and three expanded manuals.
`WideSet` holds the combined file written by UnholyOS. `Rel01` and
`Rel02` are the Elijah and Twice controls. `WideCtl` has the recall
test for Twice on the combined set. `WideDone` holds the two verified
saves and training disk. `Rel03` stopped with a compiler exception.
`Rel04` has the full VMware comparison and paired model. `APWIDE` and
`apwide-inputs.sha256` identify the 65 inputs for the physical run.
`WideCode` holds the tested revision. `HWWide` has all 18 outputs.
`Fact02` exposed a missing preposition. `Fact03` holds the corrected
chat test, time checks and all four sets of paired replies.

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
