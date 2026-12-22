# Pause and resume native pretraining

`ApPretrainSegment` runs part of an existing native pretraining
schedule and saves the state needed for its next update. You can use
it after creating the initial weights and tokenizer, or to extend
the context of a finished base model. Use the original
[recipe](Recipe.md) if you want to generate the tokenizer and train
in a single invocation.

## Prepare the guest folder

Use a separate, writable copy of the [native trainer](Recipe.md#run-the-stages).
For the 7M configuration, apply the patches in this order from the
root of the source copy.

```sh
patch -p1 < learn/experiments/terry-workspace.patch
patch -p1 < learn/experiments/shape-7m.patch
patch -p1 < learn/experiments/train-timing.patch
patch -p1 < learn/experiments/train-sse2.patch
patch -p1 < learn/experiments/swiglu-workspace.patch
patch -p1 < learn/experiments/pretrain-resume.patch
```

For the original 1.5M scalar trainer, apply only `pretrain-resume.patch`.
Add `learn/RESUME.HC`, `standalone/BIND.HC` and `standalone/PAIR.HC`
alongside `TRAIN.HC`. Include `learn/experiments/TRAIN64.HC` if you
applied `train-sse2.patch`. Add `BIBLE.TXT`, the original
`elijah_bpe.bin` and initial weights that match the chosen model shape.
For a 7M run from scratch, follow the [seed instructions](Workspace.md#repeat)
first. Load `TRAIN.HC` in a fresh task. To use SSE2, follow the
[kernel check](TrainingSpeed.md#repeat-the-comparisons) and set
`ap_train64=TRUE;` before each invocation.

## Save between updates

This example trains at 128 tokens per sequence and saves after the
first of three scheduled updates.

```c
#include "TRAIN.HC";
ApPretrainSegment("PART",1,3,3,2,0.015,128,"INIT.BIN");
```

The arguments are the new save name, the update count to reach by
this save, the total planned updates, draws per batch, workers,
peak learning rate, context length and path to the initial weights.
Use an unused name of one to eight letters or digits. Wait for
`Saved PART.BIN` and a true return value. Keep these three files
together.

| File | Contents | Size for 7M |
| --- | --- | ---: |
| `PART.BIN` | Elijah F64 weights | 58,763,832 bytes |
| `PART.MOM` | Terry momentum in the same format | 58,763,832 bytes |
| `PART.RST` | Schedule, optimizer settings, context, backend, fingerprints, counters, worker random states and checksum | 280 bytes |

Allow 117,527,944 bytes per 7M save plus filesystem overhead. The
trainer writes the record last and reads it back. If a write fails,
keep the previous complete save and retry with a fresh name. An
interruption during an update can lose work since the last save.

To finish the schedule after reboot, load the trainer in the same
folder and select the same math backend. Use the previous save name
as the ninth argument.

```c
ApPretrainSegment("NEXT",3,3,3,2,0.015,128,"INIT.BIN","PART");
```

Keep the trainer revision, inputs, total updates, batch, workers,
peak rate and context length fixed. Pass the original initial path,
even on a resume. The trainer checks the input files and restores
weights and momentum from the named save. It stops without publishing
a save if SSE2 falls back to scalar inside a worker. Each resume
must advance by at least one update. After completing the schedule,
you can use its final `.BIN` to start a new plan. Keep `.MOM` for
training only.

## Extend context

Begin a separate 2,048-position plan with the final base checkpoint.
The [long-context memory trial](MemoryProfiles.md#train-the-7m-shape-for-one-long-context-update)
fit two 7M workers in 4 GiB and four in 8 GiB. Use the worker count
that fits before committing to the schedule. This is the first
segment of the planned 8 GiB run, with the original batch size of
18 across four workers.

```c
ApPretrainSegment("YARN1",1,20,18,4,0.002,2048,"PRE.BIN");
```

## What ran on VMware

On 21 December 2026, two fresh 4 GiB guests with four vCPUs used
VMware Workstation 17.6.4 on Windows. Both booted the
[stock UnholyOS IDE image](MemoryProfiles.md#repeat-in-windows-vmware)
at `648d7e8d39aa30324bb4c77251a7db9c706d19af`. Each had a
separate FAT32 app disk. The test used the 7M patches above,
two workers, batches of three at 128 positions, the original
Bible and BPE, and the [7M seed](Workspace.md#repeat).

The [first guest](evidence/VMware/PretrainRestart/FIRST.DD) saved
`PART` at update one and `WHOLE` at update three. The
[fresh guest](evidence/VMware/PretrainRestart/RESUME.LOG) received
only `PART` and the shared inputs. It restored 384 targets,
finished 1,152 and reported the same final batch loss of 6.9614.
It rejected eight requests covering output reuse, a repeated
boundary, changed training settings and a short record.

| Matching files | SHA-256 |
| --- | --- |
| `WHOLE.BIN` and `NEXT.BIN` | `d7db0ba9f8c66890439a9b4f7ee436b95ff0c0b7fe0c2f1645f10089114e8cf2` |
| `WHOLE.MOM` and `NEXT.MOM` | `a7d72ff6c15775c0698657360cdb103b49ac36c79bf2d4063191708b534dfebf` |
| `WHOLE.RST` and `NEXT.RST` | `6c830407990513b870b6f22a7982fe7ab9a21879cdb6f5736ed231457755406e` |

We also ran the existing scalar conversation trainer on its
96 training conversations and the shipped 1.5M model, with batch
two and two workers. Saving after update one and resuming through
two produced the same three files with the old and new restart code.
One scalar pretraining update at 128 positions also saved a valid
1.5M checkpoint. These runs establish restart correctness for
short sequences. The full context-extension run remains pending.

## Repeat the 7M comparison

1. Prepare two fresh copies of the 7M SSE2 training folder, both
   with the same `INIT.BIN` and a copy of `standalone/AP.HC` and its
   includes as described in the [standalone guide](../APOSTATE.md#prepare-a-standalone-copy).
   Put `tests/PREPAUSE.HC` in the first. Boot and run
   `ExeFile("PREPAUSE.HC");`. Wait for `Saved CHECK.DD`.
2. Copy all three `PART` files to the second folder. Add
   `tests/PREREAD.HC`. On a fresh boot in that folder run
   `ExeFile("PREREAD.HC");`. Wait for `Saved CHECK.DD`.
3. Copy the two result directories to the host as `first` and
   `second`. Include their `INIT.BIN`, `PART` files and reports.
   Keep `WHOLE` in the first and `NEXT` in the second. From the
   checkout root run

```sh
g++ -std=c++20 -O3 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --pretrain-resume first second
```

The host checks the schedule, input fingerprints, target count,
optimizer settings and worker random streams. It reads all F64
weights and momentum values and compares the three final files
byte for byte.

For the next stage of Elijah's recipe, use the
[original Q&A restart patch](SftRestart.md).
