# Pause and resume a fine-tune

Apostate can save a training run between updates. On VMware the first
update after a fresh boot produced the same weights, momentum, target
count and worker states as the uninterrupted run. This works for the
[conversation trainer](LongSamples.md). Use the separate
[pretraining patch](PretrainRestart.md) for pretraining or context
extension. Elijah's original commands still save weights only.

## At the HolyC prompt

Use a writable [standalone folder](../APOSTATE.md#prepare-a-standalone-copy).
Copy `learn/FRAMES.HC`, `learn/LONG.HC`, `learn/RESUME.HC` and
`learn/TRAIN.TSV` there. Add the full `elijah_yarn.bin` from the
[original recipe](Recipe.md). Keep the original `elijah_bpe.bin`.

For a twelve-update run with a break after eleven, enter

```c
#include "LONG.HC";
ApSegment("PART",11,12,5,4,0.003);
```

The arguments give a fresh name, the number of updates to finish by
this save, the total schedule length, draws per batch, workers and
peak learning rate. Use one to eight letters or digits for each new
name. Wait for `Saved PART.BIN` and check that the call returned a
positive target count. Keep these three files together.

| File | Contents | Bytes |
| --- | --- | ---: |
| `PART.BIN` | Model parameters in Elijah's F64 format | 12,077,624 |
| `PART.MOM` | Terry momentum in the same layout | 12,077,624 |
| `PART.RST` | Version, input and output fingerprints, schedule, optimizer settings, completed updates, target count, worker random states and checksum | 280 |

Reserve at least 24,155,528 bytes per save plus filesystem overhead.
The trainer writes the record last. A failed write can leave files
behind. Keep the previous complete set and choose another name for
the retry. There is no automatic save during an update.

To continue in a fresh terminal or after booting again, change to
the same directory and enter

```c
#include "LONG.HC";
ApSegment("NEXT",12,12,5,4,0.003,"PART");
```

This runs one update. For more breaks in a longer schedule, increase
the second argument each time and give the previous name as the last
argument. Keep the third argument fixed from the start. A completed
schedule cannot be extended this way. Use the same trainer revision,
dataset bytes, starting checkpoint, tokenizer, batch and CPU count.
If you change the filenames, pass the dataset, starting checkpoint
and tokenizer paths after the previous name. Pass `NULL` in place of
the previous name for the first call.

Only the `.BIN` file belongs in an [inference pair](Models.md). Use
`BindModel("NEXT.BIN","elijah_bpe.bin",TRUE);` in a fresh folder.
The `.MOM` file has the same shape. Never select it as a chat model.

## What ran on VMware

On 21 December 2026 we used commit `820fb22484da4fa662b702a7f316f9cceae4891a`
in UnholyOS with four vCPUs and 4 GiB. The [initial YaRN weights and
BPE](Seed.md#run-it-in-unholyos) and [96 conversations](Instructions.md)
match the first instruction run. With five draws on four workers, the
first worker takes two draws per update. The restart crosses into the
last step of cosine decay after ten warmup steps.

| Run | Updates in this call | Cumulative targets | Final batch loss | Guest seconds | Highest sampled task heap, bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Uninterrupted](evidence/VMware/Restart/PAUSE.DD) | 12 | 4,298 | 4.3780 | 32.50 | 317,563,520 |
| [First segment](evidence/VMware/Restart/PAUSE.DD) | 11 | 3,966 | 4.3691 | 45.22 | 317,564,976 |
| [New boot](evidence/VMware/Restart/RESUME.DD) | 1 | 4,298 | 4.3780 | 2.62 | 317,491,424 |

The guest counts steps from zero. Timings exclude setup and final saves.
Other VMs were active during part of the test. The shorter first segment
took longer than the entire control run. Use the comparison for correctness
only. The heap samples omit other tasks and do not establish peak RAM.
We stopped an earlier attempt before the second run finished and repeated
both. The [original one-step and long-sample checks](evidence/VMware/Restart/LONG.DD)
also produced their previous weights. The [W541](Device2.md#physical-thinkpad-w541)
later restored a one-step save within a single boot. Both steps matched
VMware. The cross-boot result above applies to VMware alone.

| Matching files | SHA-256 |
| --- | --- |
| `WHOLE.BIN` and `NEXT.BIN` | `c4ea8f399ce7fee772fa7012e18ddbf6a1a9aa70ff4449dc9ef8cb66e4e3a0af` |
| `WHOLE.MOM` and `NEXT.MOM` | `8c460555fa99e49f9664528fa9d03242c6b2c322003f9cd1cb1ef427daad0811` |
| `WHOLE.RST` and `NEXT.RST` | `5740eb856627de0914af1f243a4f07376f7fe1ab2d9b2f5189f4ee0c95733267` |

## Repeat the comparison

1. Add `tests/PAUSE.HC` to the training folder. Run `ExeFile("PAUSE.HC");`.
   Wait for `Saved PAUSE.DD` and preserve this directory as `first`.
2. Make a fresh copy of the training inputs in `second`. Add `tests/CONTINUE.HC`,
   `tests/DIALOG.TSV` and the three `PART` files. Leave `WHOLE` out.
   For the rejection tests, make copies in `second` as follows.

```sh
cd second
for name in FLIP SHORT SWAP; do cp -n PART.BIN "$name.BIN"; done
for name in FLIP SHORT; do cp -n PART.MOM "$name.MOM"; done
cp -n PART.BIN SWAP.MOM
cp -n PART.RST SWAP.RST
```

3. On a fresh boot, run `ExeFile("CONTINUE.HC");` from the second
   guest folder. Wait for `Saved RESUME.DD`. The script tries to reuse
   an output, repeat a completed step, change the schedule, batch,
   workers, rate, text or initial weights, and load a damaged record,
   a short record or the wrong momentum. All eleven attempts must fail.
4. Copy both directories to the host. From the checkout root run

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --resume first second
```

The host reconstructs the draws and token counts, checks every saved
random stream, reads the F64 arrays and compares all three final files
byte for byte. The checker uses the exact HolyC bits for the optimizer
constants. Some decimal literals round differently in the host compiler.
