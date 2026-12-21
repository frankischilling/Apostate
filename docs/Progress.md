# Phase 1 log

The control is veriepicc/Elijah at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`.
The original source, training text, binary files and Unlicense remain in their
original paths. See [the roadmap](Roadmap.md) for the acceptance tests.

## Resume here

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
evaluation. No
replacement model has been selected.

## Full recipe in progress

Check the running VM before launching another job. On the Windows training
host, the separate session lives under `%LOCALAPPDATA%\Apostate\P1\Recipe`.
The VMware configuration is `Train.vmx`. The read-only reference build
and the W541 installation are separate from these working disks.

```powershell
$job = Join-Path $env:LOCALAPPDATA 'Apostate\P1\Recipe'
& 'C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe' -T ws list
Get-Content -LiteralPath "$job\run.log" -Tail 20
```

The job started with `vmrun.exe -T ws start Train.vmx nogui` using BIOS,
15 vCPUs, 4,096 MiB, the same base disk as the trial and a fresh 384 MiB
FAT32 data disk. A separate test floppy selects entry 1. The disposable
guest's Home startup script mounts the data disk at E: and runs `LAB.HC`
from its root. The script loads the original `SFT.HC` and runs stage 1
only. A guest task copies the tail of the terminal to COM1. The log has
overlapping lines. Use the last complete step, not the line count.

The unchanged command was `ElijahTrain(215, 60, 15, 0.015, 128);`.
The trainer reported 1,513,113 corpus tokens. Zero-based step 0 had loss
6.9645. At step 195 the loss was 3.1705, the average rate was 559 tokens/s
and 1,505,280 targets had been processed. Check the live log for later
steps. The host has intermediate copies in `P1\step025` through
`P1\step175` at 25-step intervals. The last of these has SHA-256
`aba20cae05ccc9f1ddb7a77de8442c4f97640bd64f82ff378c71a892fc35ddc6`.
The tokenizer matches the original. These files preserve the weights
and merges only.

Two separate test VMs are ready in `P1\Yarn` and `P1\Sft`. Both contain the
original sources and input text. Each has a one-stage `LAB.HC` and a
separate data disk. Check the VM list and inspect the disks before use.
Both still need the previous stage's verified weights and tokenizer at
the root of the data disk. Their startup scripts run the corresponding
command automatically. Skip the manual launch steps below when using them.

1. Wait for `step  214/215`, the final save and `Pretrain returned`.
   Confirm the output on disk. Do not restart an active run or edit a
   mounted disk. Only after the guest has finished, power off that test
   VM and archive its data disk, tokenizer, weights and serial log.
2. With the VM off, copy the data disk to a fresh test VM or mount it as
   a standalone disk using the [VM instructions](../APOSTATE.md). The
   training files are at `E:/` in this job. Keep the command file from
   running stage 1 again. In a fresh task, change to the training folder
   and load `#include "SFT.HC";`. Check the saved filename. If the volume
   distinguishes case, copy the verified base bytes to `ELIJAH.BIN` for
   the second command in [TRAINING.md](../TRAINING.md). Confirm six
   workers and 2,048 positions. Archive `elijah_yarn.bin`.
3. In a fresh task, load the same trainer and run the third command with
   15 workers. Record the actual sample count, losses, clocks, peak
   memory, token totals and both file hashes. Reload the result in a
   separate folder, run chat and score it against the shipped pair.
4. Keep the baseline intact. Test retrieval and the longer supervised
   examples at the same model size before considering larger models.
   Leave the distribution unchanged until the owner authorizes Phase 2.

For the ThinkPad, use the standalone test folder only. The original
`RESULT.DD` and `TRIAL.DD` are still there. Use a new folder for another
trial. Ask before a reboot or reinstall. The next session should verify
the current boot state first.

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
