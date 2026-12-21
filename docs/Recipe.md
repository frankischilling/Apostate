# Reproducing Elijah in UnholyOS

The control is veriepicc/Elijah at
`8fdcf9be524ff8a5139bae72c1f1161e79f909fc`. The 21 December 2026 VMware
run uses the original HolyC sources, Bible text, Q&A, byte BPE and Terry
optimizer. The training disk started without a tokenizer or checkpoint.
The evaluation questions, study notes and lookup code stayed off it.

## Run the stages

Use [the standalone disk instructions](../APOSTATE.md) and a new data
disk for each stage. Put the original files from `src/` and its
subdirectories, `train/`, `data/` and `LICENSE` side by side. Leave the
shipped weights on the control disk. At the HolyC prompt, change to the
training folder, load `#include "SFT.HC";` in a fresh task, then run
only that stage's command from [TRAINING.md](../TRAINING.md).

1. Pretraining learns the tokenizer and writes `elijah.bin`. Preserve
   `elijah_bpe.bin` with every checkpoint. From step 25 onward, the
   trainer overwrites the same weights file every 25 steps. Step numbers
   start at zero. The last save follows step 214.
2. Copy the verified base weights to `ELIJAH.BIN` and retain the
   tokenizer's exact name. YaRN reloads the model at 2,048 positions.
   It uses 18 sequences on six workers for each of 20 updates.
3. Copy `elijah_yarn.bin` and the tokenizer into the third folder. SFT
   uses 15 workers and a batch of 30. The 150 updates sample 4,500
   pairs with replacement. Keep the resulting `elijah_sft_2048.bin`
   separate from the shipped file of the same name. Use [the HolyC
   command](Models.md#prepare-a-pair-inside-unholyos) to verify the
   pair before opening chat with `ExeFile("OPEN.HC");`.

Each invocation starts fresh momentum, schedule and worker random streams.
A saved file can initialize a new run. It cannot restore the next update
of a partially completed run. Preserve an interrupted session before
trying to recover it.

## Check a checkpoint and its log

From the project root on the host, substitute the paths to your files.

```sh
g++ -std=c++20 -O3 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/recipe.cpp -o /tmp/recipe
/tmp/audit --pair elijah.bin elijah_bpe.bin
/tmp/recipe pretrain docs/evidence/VMware/Recipe/PRETRAIN.LOG
```

The first check reads the seven-field header, verifies all 1,509,696
F64 values are finite and compares the tokenizer with the original bytes.
Record SHA-256 separately. A valid layout does not prove that the weights
were trained or identify the training step.

The second check reads the guest's terminal log. Its first argument can
be `pretrain`, `yarn` or `sft`. The monitor prints overlapping lines.
The checker keeps one copy per step, rejects conflicting measurements
and requires the expected configuration, each scheduled progress line
and the final save. A log without that save cannot certify a finished
stage. Always verify the files on disk too.

## VMware pretraining

VMware Workstation 17.6.4 ran a private copy of the same IDE image as
[the control](Baseline.md) with BIOS, 15 virtual CPUs, 4,096 MiB of RAM
and networking disabled. The test floppy selected boot entry 1. A Home
startup script on the private copy mounted the 384 MiB data disk at E:.
A separate HolyC task sampled the terminal every three seconds and wrote
the tail to COM1. Other test VMs shared the host during parts of the run.

```c
ElijahTrain(215, 60, 15, 0.015, 128);
```

The guest encoded 1,513,113 corpus tokens and sampled 1,651,200 training
targets. The [native log](evidence/VMware/Recipe/PRETRAIN.LOG) records
44 distinct progress lines. Batch loss fell from 6.9645 at step 0 to
3.1483 at step 214. The guest reported 555 tokens/s and 2,973.5 seconds
through the last update. With the final save, the trainer reported
2,973.7 seconds. About 63 minutes elapsed on the host from power-on to
the last terminal capture. The loss is the training batch mean. It cannot establish
chat quality. We did not measure peak guest memory for this stage.

The 9,232-byte BPE matched the shipped tokenizer byte for byte. Its SHA-256
is `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498`.
Each checkpoint occupied 12,077,624 bytes. The table uses the trainer's
zero-based step numbers.

| Last step | SHA-256 of the weights |
| ---: | --- |
| 25 | `fe476803f2370191ab063ff3b96a92b074a1abff907912a68711abbfbd44f311` |
| 50 | `04f1b30f7cedc64f868d3083e22370973294feae4be7aa457e614a49de27d986` |
| 75 | `9cd8461323aba75b020daf831d30063a6d23edb51aa5a370f8b9e6751a4cf719` |
| 100 | `ec537d7334962dc7053314dbb4a473a9fa43a82e43cd1b86043b5482ac6bc360` |
| 125 | `557530745da78d6dffb05f30f1673f8484d06d61bf9a3ecfe5cf652a950e9ce8` |
| 150 | `b8f93fbd8cd64b212a4912bb526c9de09d39fe1b5034f015be0d701614828288` |
| 175 | `aba20cae05ccc9f1ddb7a77de8442c4f97640bd64f82ff378c71a892fc35ddc6` |
| 200 | `6bbff44290b3343553e7b02938d3612e26aee4a6924577bbef23c8692dbf8fec` |
| 214 | `5728ec7c42a5fec11bae8a0a05f3c816b1e9cf711d303496eda77ec12a8a1bbd` |

The physical W541 ran [the shorter three-stage trial](Baseline.md).
All full-length training times on this page are VMware measurements.
