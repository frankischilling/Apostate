# Fit larger Terry updates in the training guest

The original optimizer reserves 1,048,576 F64 entries for every layer.
It puts two update vectors after space for two rectangular buffers and
three 384-by-384 buffers. At width 256, the widest matrix needs
1,228,800 entries with those offsets.

The [workspace patch](../learn/experiments/terry-workspace.patch) uses the
shorter dimension of each matrix for the three square buffers. A
matrix with `n = rows * cols` and `r = min(rows, cols)` uses
`4*n + 3*r*r` entries. Each layer allocates enough for its largest
matrix. The patch also drops an unused optimizer allocation. The
Newton–Schulz steps, arithmetic order and optimizer settings stay the
same. The original files stay available for the Elijah recipe.

| Layout | Largest matrix | Old offsets require | Compact entries per layer |
| --- | ---: | ---: | ---: |
| Elijah 1.5M | 128 × 384 | 638,976 | 245,760 |
| 7M trial | 256 × 768 | 1,228,800 | 983,040 |

## Check the original model first

On 21 December 2026 we ran two updates each of pretraining, original
SFT and long-conversation SFT under UnholyOS in VMware Workstation
17.6.4 build 24832109. The guest had 15 vCPUs, 4 GiB and no network.
Both runs used the [reproduced](Recipe.md#vmware-pretraining) Elijah
base and BPE. The [original buffer run](evidence/VMware/Workspace/Old.LOG)
and [compact buffer run](evidence/VMware/Workspace/Compact.LOG) produced
identical weights after all three stages. The long trainer's momentum
and restart record matched byte for byte too.

| Output | SHA-256 shared by both runs |
| --- | --- |
| `PRE.BIN` | `5f65ddfb63fcf215ce40fa0ad3e8bcad2c77050806a52891a995b6e2c6f81d87` |
| `SFT.BIN` | `0a2ed52fa6f460636d9d27bb00e3c6eaab18b435e28cf3ead6432c5f02964361` |
| `LONGFIT.BIN` | `a7ed7a2f9e681fdc1413a77bddd88e0914e224708534d586edb9224c1c6d3a05` |
| `LONGFIT.MOM` | `c1a1d6e435ca9070168d8a653467164afe891454e4ea1f9786c1e8d611e582e5` |
| `LONGFIT.RST` | `e40cc85d66f63540bcdecd7b851c4f8cd8609f89d63874bf0057b3576a67739a` |

The sampled trainer task heap fell from 877,694,368 to 825,273,184
bytes. The [guard check](../tests/WSCHECK.HC) left a word on each side
of the workspace, ran the optimizer on the widest matrix in both
orientations and checked the guards and the update.

## Run the 7M shape

The [7M shape patch](../learn/experiments/shape-7m.patch) uses nine
layers, width 256, eight query heads and four key/value heads. The
workspace guards passed in both orientations. With 15 vCPUs and
4 GiB, the [short pretraining run](evidence/VMware/Workspace/Large.LOG)
took 191.7 guest seconds for 15,360 targets. Two supervised updates
scored 4,663 targets in 41.0 seconds. The sampled task heap peaked at 2,646,137,184
bytes. The upstream trainer still prints its original 1.5M label.
The saved header and array length identify the actual model.

The combined run stopped after saving `SFT.BIN`. Its next in-task
checkpoint check did not advance to the conversation stage. The file
passed the host audit. A [fresh 4 GiB guest](evidence/VMware/Workspace/LargeLong.LOG)
loaded it and ran two longer conversation updates on eight vCPUs
with a batch of eight. It processed 1,436 targets in 20.32 seconds
and saved weights, momentum and a restart record. The host replayed
all eight worker streams. The sampled heap
peaked at 1,630,203,368 bytes. A fresh standalone guest then loaded
the same weights.

| 7M checkpoint | SHA-256 |
| --- | --- |
| `INIT.BIN` | `e43faa4442287e86e566048010057e6fa4c1a217bdb861a350170eba9063ea82` |
| `PRE.BIN` | `ec1968201930a7b41920e165bfdc8057279934d1bf8f06b8ae95465151819374` |
| `SFT.BIN` | `87836684dbf69941d357878d244a8f19aacfb68815e875463406155ae6c84727` |
| `LONGFIT.BIN` | `f37b18e461007c6e301ad37d8bec5b3d6239339bc1902180fa426eba189a7edb` |

The host checked all 7,345,472 F64 values in each checkpoint. The
[standalone launch](evidence/VMware/Workspace/SMOKE.DD) used file ID
`465CC819AE550FCF` and BPE `438C6D9DA6454555`. The binder rejected
the smaller checkpoint and a changed tokenizer. Chat derived a
correct order from the question, printed an unusable model reply to
the river prompt and cleared its context on `/reset`.

With four vCPUs, SSE2 and Q8 KV, the [7M clock test](evidence/VMware/Workspace/TIME.DD)
measured 4.053 ms to first sample and 1,605 tokens/s at zero prefill.
At 1,920 prompt tokens it measured 1,524.565 ms and 751 tokens/s.
Resident task heap grew by 18,093,184 bytes after setup. The F64
checkpoint occupies 58,763,832 bytes.

The two pretraining updates suggest roughly 5.7 guest hours for a run
of 215 updates at that rate. The trial supports the workspace layout
and standalone load. It gives no evidence of better answers. The 7M
checkpoint ran only in VMware. The shipped 1.5M Elijah pair stays the
default.

The [later SSE2 trial](TrainingSpeed.md) timed the gradient work and
cut the two 7M pretraining updates to 35.2 guest seconds through the
save. Its table includes a fresh scalar control, whose checkpoint
matched this run byte for byte.

## Repeat

Make separate copies of the sources. Leave one with the original
optimizer for the 1.5M control. From the root of the test copy apply
the workspace patch. Apply the shape patch only for the 7M run.

```sh
patch -p1 < learn/experiments/terry-workspace.patch
patch -p1 < learn/experiments/shape-7m.patch
```

Use [the fresh training disk](Recipe.md#run-the-stages) with the
original BPE and the `WIDE.TSV` used in the [chat-start run](ChatStart.md).
Copy `learn/LONG.HC`, `learn/FRAMES.HC`, `learn/RESUME.HC` and the
[standalone sources](../APOSTATE.md#prepare-a-standalone-copy) into the
same directory. Add `tests/WSCHECK.HC` for the compact layouts. From
that directory, with 15 CPUs available, load the trainer.

```c
ExeFile("LONG.HC");
```

Run `ExeFile("WSCHECK.HC");` and `ApScratchTest;` in the patched
build to check the wide matrices. For either 1.5M control, copy the
reproduced `elijah.bin` as `INIT.BIN`.
For 7M, initialize a fresh file instead.

```c
ElijahTrainModel initial;
ElijahAllocTrainModel(&initial,128);
ElijahInitTrainWeights(&initial,7777777);
ElijahSaveTrainModel(&initial,"INIT.BIN");
ElijahFreeTrainModel(&initial);
```

Run the first two commands with 15 CPUs and unused output paths.

```c
ElijahTrain(2,60,15,0.015,128,"INIT.BIN","BIBLE.TXT","PRE.BIN");
ElijahSft(2,30,15,0.003,"PRE.BIN","elijah_bpe.bin","QNA.TXT","SFT.BIN");
```

Run conversation training from the verified `SFT.BIN`. The 1.5M trials
used 15 workers and a batch of 15. For the 7M trial, move `SFT.BIN` to
a fresh 4 GiB guest, copy the same trainer and start with eight CPUs.

```c
ApSegment("LONGFIT",2,2,8,8,0.003,NULL,"WIDE.TSV","SFT.BIN");
```

Use `15,15` in place of `8,8` for the two 1.5M trials.

Use the verifier with `--pair` for the 1.5M F64 files or
`--pair-7m` for the 7M files. Build the verifier with a C++20 compiler
as in [the recipe](Recipe.md#check-a-checkpoint-and-its-log). Compare
the two 1.5M outputs with `cmp`. For a native 7M standalone check,
use the matching shape sources in a fresh folder. Put `LONGFIT.BIN`
and the original tokenizer there, then bind and open them.

```c
ExeFile("BIND.HC");
BindModel("LONGFIT.BIN","elijah_bpe.bin",TRUE);
ExeFile("OPEN.HC");
```
