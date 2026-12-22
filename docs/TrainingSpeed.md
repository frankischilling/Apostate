# SSE2 for native training

The forward and backward matrix loops took 112.0 of the 116.2 guest
seconds spent on two scalar pretraining updates at 7M parameters. The
same two updates with packed F64 SSE2 took 34.3 seconds. Both runs
printed the same losses and produced finite checkpoints. The short
1.5M fine-tune also ran faster, but its checkpoints gave different
replies. Use the scalar path to reproduce Elijah and to resume an
existing conversation run.

## VMware runs

On 21 December 2026 we used UnholyOS in VMware Workstation 17.6.4
build 24832109 on an i7-13700H. Each training guest had 15 vCPUs,
4 GiB of RAM, BIOS boot and no network. Chat ran in a fresh guest
with four vCPUs and 4 GiB. The Apostate source tree was at
`470d73ae2e56bfd14dc73199da082f5cffc90f94` before the experiment
patches. We used the existing UnholyOS training image and separate
FAT32 application disks. Start each VM with `vmrun -T ws start Train.vmx nogui`
from its directory. Let one training run finish before starting the next.

Both 7M runs used the compact Terry workspace, the 7M shape, the timing
patch and the same `INIT.BIN`. Each saw 15,360 targets from `BIBLE.TXT`.
The scalar checkpoints matched the [earlier workspace run](Workspace.md)
byte for byte. Both 1.5M runs used the compact workspace, the reproduced
YaRN checkpoint and the original `QNA.TXT`. Each saw 18,323 targets in
240 sampled pairs. No evaluation questions were used for training.

| Run | Scalar through save | SSE2 through save | Scalar / SSE2 | Last printed loss | Scalar / SSE2 sampled heap |
| --- | ---: | ---: | ---: | ---: | ---: |
| 7M pretraining, two updates | [117.1 s](evidence/VMware/TrainingSpeed/PreRef.LOG) | [35.2 s](evidence/VMware/TrainingSpeed/PreSSE.LOG) | 3.33× | 6.9736 | 2,308,141,968 / 2,308,164,184 bytes |
| 1.5M SFT, eight updates | [24.1 s](evidence/VMware/TrainingSpeed/SftRef.LOG) | [10.2 s](evidence/VMware/TrainingSpeed/SftSSE.LOG) | 2.36× | 3.1602 | 670,826,984 / 670,946,848 bytes |

The two 7M gradient phases together fell from 112.031 to 30.468
guest seconds. The pass over worker gradients used less than 0.15
seconds in each run. Terry took about four seconds. Heap figures are
one-second samples of the trainer task. Each timing is a single run.

The kernel check used nonzero gradients, red zones around all three
outputs and buffers offset by one F64. Six SSE2 shapes passed, including
both orientations of the 7M feed-forward matrix. The five-wide matrix
fell back to the scalar loop and matched exactly. The largest absolute
difference across the tested entries was `2.842171e-14`. Two early
lab boots stopped in the guest compiler. Removing a duplicate
`SIMD.HC` include and a conditional expression in the test fixed them.

| Checkpoint | Maximum absolute difference | Relative L2 difference | Changed stored weights |
| --- | ---: | ---: | ---: |
| 7M pretraining | `5.55112e-17` | `3.52374e-17` | 2,138,706 / 7,345,472 |
| 1.5M SFT | `1.11022e-16` | `5.68149e-17` | 534,852 / 1,509,696 |

Both runs used the original BPE, SHA-256
`04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498`.
The 7M input was `INIT.BIN` from the [workspace trial](Workspace.md#run-the-7m-shape).
The 1.5M input was `elijah_yarn.bin` from the [native YaRN run](Recipe.md#vmware-context-extension).

| Output | Scalar SHA-256 | SSE2 SHA-256 |
| --- | --- | --- |
| 7M `PRE.BIN` | `ec1968201930a7b41920e165bfdc8057279934d1bf8f06b8ae95465151819374` | `781d04134bb5b11330b13255fc9f6aff9c145266e126daad32b87b667d00c61b` |
| 1.5M `SFT8.BIN` | `80c699b11f5cb034e48beafa4bcd42e4a38b90801cbe29a79b1216c9b6ad06d6` | `47263f9d7240ae8e9e91a2868060568188e3b926a9575b8625b222ba6afbe715` |

## What chat printed

Both SFT checkpoints loaded in standalone Apostate with SSE2 and Q8
KV. With `/temp 0` and `/len 80`, only 4 of 25 model-only replies
matched byte for byte. In a fresh boot with the order reversed,
each checkpoint repeated all 25 of its own replies exactly. Both
missed the model-only tasks. For example, both gave unrelated prose
when asked to count negative numbers in a HolyC array or quote Psalm
23:4. With local features enabled, 22 of 25 replies matched exactly.
One further reply differed only in live CPU load percentages. The
other two changes were generated replies to a follow-up arithmetic
question and a question about travel time. Both models missed both.

The small differences in weights and matching printed losses are
insufficient to predict the generated text. Keep the shipped 1.5M
model as the default. The SSE2 trainer is available for experiments.
These measurements are from VMware. The ThinkPad has yet to run the
SSE2 training check.

| Checkpoint | Model only | Local help | Repeated model only |
| --- | --- | --- | --- |
| Scalar | [25 turns](evidence/VMware/TrainingSpeed/REFRAW.DD) | [25 turns](evidence/VMware/TrainingSpeed/REFHELP.DD) | [25 turns](evidence/VMware/TrainingSpeed/REF2.DD) |
| SSE2 | [25 turns](evidence/VMware/TrainingSpeed/SSERAW.DD) | [25 turns](evidence/VMware/TrainingSpeed/SSEHELP.DD) | [25 turns](evidence/VMware/TrainingSpeed/SSE2.DD) |

## Repeat the comparisons

Use separate [training disks](Recipe.md#run-the-stages) and fresh
tasks. For the 7M trials, apply the first three patches in both source
copies. For the 1.5M SFT trials, apply only the Terry workspace patch
to both. In each SSE2 copy, apply `train-sse2.patch` last.

```sh
patch -p1 < learn/experiments/terry-workspace.patch
# 7M pretraining only
patch -p1 < learn/experiments/shape-7m.patch
patch -p1 < learn/experiments/train-timing.patch
# SSE2 copy only
patch -p1 < learn/experiments/train-sse2.patch
```

Copy `learn/experiments/TRAIN64.HC` and `tests/F64TRAIN.HC` into each
SSE2 training folder beside `TRAINMOD.HC`. Use `INIT.BIN` from the
[7M workspace instructions](Workspace.md#repeat) for pretraining, and
use the reproduced YaRN checkpoint for SFT. In the SSE2 folder, load
the checks before training.

```c
#include "F64TRAIN.HC";
ApF64Check;
```

When all seven cases pass, set `ap_train64=TRUE;` in that task. Load
`#include "SFT.HC";` in both copies. Run the command that matches the
weights in each folder. Set `ap_train64=FALSE;` after the experiment.
The patch leaves SSE2 off by default and uses scalar math on CPUs
without SSE2 or when the input width is outside the kernel's supported
multiples of four. `ApSegment` requires the scalar
path so resumed segments retain the recorded arithmetic.
`ApPretrainSegment` can [save and restore](PretrainRestart.md) an SSE2
run with the same backend.

```c
ElijahTrain(2,60,15,0.015,128,"INIT.BIN","BIBLE.TXT","PRE.BIN");
ElijahSft(8,30,15,0.003,"elijah_yarn.bin","elijah_bpe.bin","QNA.TXT","SFT8.BIN");
```

Build `tests/audit.cpp` as shown in [the recipe](Recipe.md#check-a-checkpoint-and-its-log).
Run `--pair` for 1.5M or `--pair-7m` for 7M with each checkpoint and
its tokenizer. Run the matching weight comparison from the host.

```sh
/tmp/audit --compare-7m scalar/PRE.BIN sse2/PRE.BIN
/tmp/audit --compare scalar/SFT8.BIN sse2/SFT8.BIN
```

For the reply comparison, copy the two 1.5M files to a fresh
[standalone folder](../APOSTATE.md#prepare-a-standalone-copy) as
`REF.BIN` and `SSE.BIN`. Add `tests/COMPARE.HC` and copy
`tests/heldout.tsv` as `HELDOUT.TSV`. Run the evaluator in a fresh task.

```c
#include "COMPARE.HC";
ApCompare("REF.BIN","elijah_bpe.bin",ApWeightId("REF.BIN"),4,"REFRAW.DD","REFHELP.DD");
ApCompare("SSE.BIN","elijah_bpe.bin",ApWeightId("SSE.BIN"),4,"SSERAW.DD","SSEHELP.DD");
```
