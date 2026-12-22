# Apostate on 4 GiB and 8 GiB

The shipped 1.5M Elijah pair ran as a standalone app in both guest
sizes. Both guests produced the same 25 replies in each of the
comparison, HolyC runtime and KJV range suites, with and without
local features. The short and long inference tests also produced
identical token traces.

## Standalone chat

On 21 December 2026 we ran VMware Workstation 17.6.4 build 24832109
on Windows with an i7-13700H. Each guest used four vCPUs, BIOS boot,
two IDE disks and no network. The app used the shipped F64 weights
`9BA5E0CB0028ADC6`, the original BPE `438C6D9DA6454555`, SSE2
and Q8 KV. The model file occupies 12,077,624 bytes. The benchmark
reported a 5,651,680-byte increase in the resident task heap after
setup in both guests.

| Guest RAM | Short first sample | Short tokens/s | 1,920-token first sample | Long tokens/s |
| --- | ---: | ---: | ---: | ---: |
| [4 GiB](evidence/VMware/MemoryProfiles/4GiB/BENCH.DD) | 0.500 ms | 10,265 | 301.397 ms | 4,245 |
| [8 GiB](evidence/VMware/MemoryProfiles/8GiB/BENCH.DD) | 0.680 ms | 5,940 | 324.385 ms | 4,589 |

These are medians of the three warm samples, without printing the
generated tokens. The runs used the guest's reported TSC rates.
Those reported rates differed, so the table establishes that both
setups run the model and gives a timing observation for each.

The desktop probe feeds up to eight numbered prompts at a time while
it waits for Enter. It runs at least 48 prompts and can queue up to
128. It records the last confirmed number as the terminal drops older
replies, then checks the final number and worker shutdown.

| Guest RAM | Scripted Enter | Reply in progress | Story prompts | Generated tokens |
| --- | ---: | --- | ---: | ---: |
| [4 GiB](evidence/VMware/MemoryProfiles/4GiB/PC.DD) | 15.892 s | Yes | 128/128 | 61,285 |
| [8 GiB](evidence/VMware/MemoryProfiles/8GiB/PC.DD) | 23.930 s | Chat had closed | 128/128 | 59,839 |

The 4 GiB run accepted the scripted keypress during a reply. In the
8 GiB run all 128 prompts had finished before Enter. Both guests
saved the reports and stopped the workers. The [4 GiB transcript](evidence/VMware/MemoryProfiles/4GiB/DESKTOP.DD)
kept prompts 53 to 128 and the [8 GiB transcript](evidence/VMware/MemoryProfiles/8GiB/DESKTOP.DD)
kept 56 to 128. An earlier
probe counted only visible prompts and therefore undercounted long
runs. The new probe checks the sequence as it runs. These VMware
guests had no audio or camera devices attached.

## Repeat in Windows VMware

Use a standard UnholyOS IDE image. We built the stock
`hard-drive` target from UnholyOS
`648d7e8d39aa30324bb4c77251a7db9c706d19af` with
`make -j8 hard-drive`. The resulting `unholyos-hd.img` had SHA-256
`0ecfb672e7c739754be3f37faf980d71c12582e7751497c5ca715d086e445c4c`.
Keep a copy of that boot disk for each guest. Use the separate
[FAT32 app disk](../APOSTATE.md#prepare-a-standalone-copy) and
[one-command test files](Escape.md#run-the-checks-with-one-command).
For a fresh disk, bind the shipped pair with
`BindModel("elijah_sft_2048.bin","elijah_bpe.bin");` before the
desktop test.

Set the VM to 4,096 MiB or 8,192 MiB and four vCPUs. Start it with
`vmrun -T ws start Check.vmx nogui`. Select drive D at the boot
menu. Mount the app disk at E: from Home and start the test.

```c
ATAMount('E',BDT_ATA,0x170,0x374,0);
ExeFile("E:/APCHECK/CHECKPC.HC");
```

Press Enter when the prompt appears. Leave room for the test reports
on the app disk. To reproduce the inference samples, use a fresh
HolyC task in the same folder and run the benchmark separately.

```c
#include "AP.HC";
#include "BENCH.HC";
ApBench(4,TRUE);
ApSave("BENCH.DD");
```

Read both reports from the powered-down app disks. Build the host
reader with a C++20 compiler and pass the two `BENCH.DD` files
as arguments. It skips the first sample of each prompt length.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/report.cpp -o /tmp/report
/tmp/report 4GiB/BENCH.DD 8GiB/BENCH.DD
```

## Train the 7M shape for one long-context update

The 7,345,472-parameter trainer ran a 2,048-token update in each
guest size. Both used the original BPE, the same initialized
`INIT.BIN`, the compact Terry workspace and optional SSE2 math.
The [workspace trial](Workspace.md#repeat) gives the seed and the
[SSE2 instructions](TrainingSpeed.md#repeat-the-comparisons) give the
patch order. Use an empty app disk in each trial.

| Guest RAM and vCPUs | Workers and batch | Targets | Time through save | Sampled trainer task heap |
| --- | ---: | ---: | ---: | ---: |
| [4 GiB, four vCPUs](evidence/VMware/MemoryProfiles/Training/Context4.LOG) | 2 / 2 | 4,096 | 125.4 s | 2,377,806,688 bytes |
| [8 GiB, eight vCPUs](evidence/VMware/MemoryProfiles/Training/Context8.LOG) | 4 / 4 | 8,192 | 152.3 s | 4,442,027,472 bytes |
| [8 GiB, eight vCPUs](evidence/VMware/MemoryProfiles/Training/SixWorkers.LOG) | 6 / 6 | 0 | Out of memory before the first update | — |

The original training banner still says 1.5M. The host verified all
7,345,472 F64 weights in the successful checkpoints. The two trials
sampled different training batches. The 4 GiB trial shared the
host with two short verification runs. The heap figures track the
trainer task once a second and exclude the rest of the guest.

| Checkpoint | SHA-256 |
| --- | --- |
| Shared `INIT.BIN` | `e43faa4442287e86e566048010057e6fa4c1a217bdb861a350170eba9063ea82` |
| 4 GiB `OUT.BIN` | `5ea1f07d2343046845509601bc834fd512f731100e0ca17d389fb92774ccee64` |
| 8 GiB `OUT.BIN` | `3f70c24d4193038f92afc1a02e6ddcccc37f59b5664f93925ca3134a71f51296` |

From the folder with the patched trainer, original BPE, Bible and
`INIT.BIN`, load `TRAIN.HC` in a fresh task. Enable SSE2 with
`ap_train64=TRUE;` after checking it as described in the training
instructions. Run the command for the matching guest size.

```c
ElijahTrain(1,2,2,0.002,2048,"INIT.BIN","BIBLE.TXT","OUT.BIN","elijah_bpe.bin");
ElijahTrain(1,4,4,0.002,2048,"INIT.BIN","BIBLE.TXT","OUT.BIN","elijah_bpe.bin");
```

### Reuse the SwiGLU buffer

The [optional patch](../learn/experiments/swiglu-workspace.patch)
reuses one buffer per worker for the SwiGLU output. The gate and up
values already saved for each layer let the backward pass rebuild
its input. At 7M and 2,048 tokens this removes 108 MiB of requested
storage per worker before allocator rounding.

With a 4 GiB guest, four workers, four sequences of 128 tokens and
the same SSE2 path, the [control](evidence/VMware/MemoryProfiles/Training/SwiCtrl.LOG)
sampled 844,397,328 bytes of trainer heap. The
[shared buffer run](evidence/VMware/MemoryProfiles/Training/SwiShared.LOG)
sampled 806,614,736 bytes. Both saves were byte-for-byte identical
with SHA-256
`4026d853e528ebd11456da85fe0d89c1e5598a13575244d5e311f8dae86247db`.
Both verification VMs shared the host with the long-context 4 GiB
run. This comparison checks the saved weights and heap.

Apply the workspace patch after the other experiment patches.
Repeat `ElijahTrain(1,4,4,0.015,128,"INIT.BIN","BIBLE.TXT","OUT.BIN","elijah_bpe.bin");`
in a fresh task and compare the saved files on the host.

We also tried rebuilding layer normalization inputs from their saved
residuals and dropping unused buffers. The short 7M save matched
the shared-SwiGLU weights byte for byte. Its sampled task heap was
844,246,064 bytes, up from 806,614,736 bytes in the earlier
shared-SwiGLU run.

At 2,048 positions the 8 GiB guest set up six workers and then
stalled before reporting an update. The 4 GiB guest ran out of
memory while setting up its fourth worker. It reached gradient
calculation with three workers. We stopped those trials without
a checkpoint and left the normalization changes in the local lab.
The verified settings for this context remain two workers in 4 GiB
and four workers in 8 GiB.

## Open the same 7M checkpoint on both guests

Both four-vCPU guests opened the saved 8 GiB checkpoint with the
original BPE and the matching [7M shape](Workspace.md#run-the-7m-shape).
It has FNV64 `D90B2B5616C8C7B5` and occupies 58,763,832 bytes.
The binder read the pair back before opening chat. Use a fresh task
after binding so the app reads the finished manifest.

With SSE2 and Q8 KV, each guest reported 18,093,184 bytes of
additional resident task heap after setup. Both inference tests
produced the same four short and long token traces. The guest
reported implausible TSC rates in these two runs. Keep the raw
counters for a repeat with [clock calibration](Workers.md).

Both chat runs printed the same KJV passage, the same garbled
reply about a river, and the same responses to reset and quit.
This was the result of one update from the initial weights. The
1.5M pair remains the default while the longer run trains.

| Guest RAM | Standalone transcript | Inference samples |
| --- | --- | --- |
| 4 GiB | [CHAT7M.DD](evidence/VMware/MemoryProfiles/7M-4GiB/CHAT7M.DD) | [BENCH.DD](evidence/VMware/MemoryProfiles/7M-4GiB/BENCH.DD) |
| 8 GiB | [CHAT7M.DD](evidence/VMware/MemoryProfiles/7M-8GiB/CHAT7M.DD) | [BENCH.DD](evidence/VMware/MemoryProfiles/7M-8GiB/BENCH.DD) |

### Score the one-update checkpoint

The same 7M weights ran through all 75 frozen turns in a fresh 4 GiB
guest with four vCPUs at Apostate `3e9c93d1115d7c0e157ff5c320036bfcd982b5b5`
and the 7M shape patch. The test used temperature zero, an 80-token
reply limit and a fresh conversation per row. All reports identified
the checkpoint as `D90B2B5616C8C7B5`.

| Set | Model alone | With local features |
| --- | ---: | ---: |
| [First](../tests/heldout.tsv) | [0/25](evidence/VMware/Model7MTrial/ALONE.DD) | [23/25](evidence/VMware/Model7MTrial/LOCAL.DD) |
| [Second](../tests/transfer.tsv) | [0/25](evidence/VMware/Model7MTrial/RAW.DD) | [10/25](evidence/VMware/Model7MTrial/HELP.DD) |
| [Third](../tests/novel.tsv) | [0/25](evidence/VMware/Model7MTrial/PLAIN.DD) | [4/25](evidence/VMware/Model7MTrial/EXTRA.DD) |
| Total | 0/75 | 37/75 |

The assisted score ties the [shipped model with the same features](Conversation.md#count-items-across-follow-ups).
The local reader printed the requested KJV passages and the local
calculator answered 37 and 39 on the box-count follow-up. On an
unhandled travel question the checkpoint returned fragments of
Bible words. This was one training update from the seed. Keep the
shipped 1.5M model as the default.

To repeat, add `tests/QUEST.HC`, `tests/PAIRTEST.HC`,
`tests/COMPARE.HC` and the three question files to the 7M standalone
folder. Bind the verified checkpoint with the original BPE in
version 1 mode, then run `ExeFile("QUEST.HC");` in a fresh task.
Expect six transcripts and [CAND.DD](evidence/VMware/Model7MTrial/CAND.DD).
The four raw benchmark traces matched those from the earlier 4 GiB
and 8 GiB checks. The host also ran pretraining, so use these
reports for answer and trace checks.
