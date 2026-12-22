# Pause and resume the original Q&A fine-tune

`ApSftSegment` saves the native Elijah fine-tune between updates.
It uses the original Q&A parser, target selection and Terry
optimizer. Use the [conversation trainer](Restart.md) for Apostate
lessons and longer replies.

## Set up the trainer

In a writable copy of the native source, apply the compact Terry
patch before adding restart support.

```sh
patch -p1 < learn/experiments/terry-workspace.patch
patch -p1 < learn/experiments/sft-resume.patch
```

For 7M, follow the [pretraining setup](PretrainRestart.md#prepare-the-guest-folder)
and apply `sft-resume.patch` after those patches. Copy
`learn/RESUME.HC`, `standalone/BIND.HC` and `standalone/PAIR.HC` beside
the native trainer files. Use the original BPE and `data/QNA.TXT`.
Start a fresh fine-tune from the saved context-extension weights.

## Save and continue

For example, start a three-update run and save after one update.
Use a fresh name of one to eight letters or digits.

```c
#include "SFT.HC";
ApSftSegment("PART",1,3,3,2,0.003,"YARN.BIN");
```

The arguments give the save name, the update to stop after, the
total schedule length, the batch size, the number of workers, the
peak learning rate and the initial weights path. Wait for
`Saved PART.BIN` and keep `PART.BIN`, `PART.MOM` and `PART.RST`
together. Budget 117,527,944 bytes plus filesystem overhead per
7M save.

Load `SFT.HC` in a fresh task after booting. To resume, pass the
original weights path and the previous save name.

```c
ApSftSegment("NEXT",3,3,3,2,0.003,"YARN.BIN","PART");
```

Use the same Q&A file, BPE, initial weights, trainer revision, math
backend and schedule. Append the Q&A and BPE paths after the
previous save name if using different filenames. Pass `NULL` as
the previous name for a new run. SSE2 is optional. Run the
[kernel check](TrainingSpeed.md#repeat-the-comparisons) first and
set `ap_train64=TRUE;` on each boot to use it. A change in the
backend invalidates the resume.

The original [recipe](Recipe.md) scores every next token in samples
that fit within 128 tokens. The restart record binds that limit and
the sampler state. Pretraining and conversation training use their
own restart records. For chat, bind the `.BIN` and the original
BPE using the [standalone model guide](Models.md).

## Repeat the VMware comparison

The test uses the [7M seed](Workspace.md#repeat) as `INIT.BIN`, the
original Q&A and BPE, and the 7M setup described above. Keep two
copies of the inputs on separate app disks.
Both guests use the [same stock UnholyOS IDE image](MemoryProfiles.md#repeat-in-windows-vmware),
4 GiB and four vCPUs.

1. Add `tests/SFTPAUSE.HC` to the first working folder. Run
   `ExeFile("SFTPAUSE.HC");`. It uses two SSE2 workers and three
   draws per batch, then saves `REF.BIN` with the usual entry point,
   `PART` at update one and `WHOLE` after three uninterrupted updates.
2. Copy all three `PART` files to the second folder. Add
   `tests/SFTREAD.HC` and boot the second guest. Run
   `ExeFile("SFTREAD.HC");`. It checks invalid requests, resumes
   through update three and saves the result as `NEXT`.
3. Copy both result folders to the host. Include `INIT.BIN` and
   `CHECK.DD` in both folders. From the checkout root run

```sh
g++ -std=c++20 -O3 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --sft-resume first second
```

The host reads the 337 Q&A samples and replays the two worker
streams. It verifies the model, momentum and record files and
compares the standard trainer weights with the uninterrupted and
resumed saves.

## What ran on VMware

The tests ran on 21–22 December 2026 in VMware Workstation 17.6.4
on Windows, using the stock UnholyOS image at
`648d7e8d39aa30324bb4c77251a7db9c706d19af`. The
[first guest](evidence/VMware/SftRestart/CONTROL.DD) saved at
238 targets after update one. The [fresh boot](evidence/VMware/SftRestart/RESUME.LOG)
rejected nine invalid requests, restored the 238 targets and
reached 702. Its final batch loss was 6.7826, matching the
uninterrupted run. The ordinary `ElijahSft` call also saved the
same final weights.

| Matching files | SHA-256 |
| --- | --- |
| `REF.BIN`, `WHOLE.BIN` and `NEXT.BIN` | `86c9f1444a9c7415ee56e06bc1f1b8c0890089459f71aa1f982beb92705cecca` |
| `WHOLE.MOM` and `NEXT.MOM` | `766eefb54bac71d62c5abeeba9938ba01d1c9e35cefb6650932b735d212f689f` |
| `WHOLE.RST` and `NEXT.RST` | `345be7145b8313bc4a9f34da839c296c492509ac4759561153e449ad40ff30b1` |

The [full-batch check](evidence/VMware/SftRestart/FULLBATCH.LOG) used
4 GiB and eight vCPUs with the same seed, BPE and Q&A. It saved
2,349 targets and sampled 1,285,442,584 bytes of trainer task heap.
Both 7M F64 arrays were finite and the record held the expected
worker count, batch size and target count. The check used

```c
ApSftSegment("SFT1",1,150,30,8,0.003,"INIT.BIN");
```

This tests one update at the full recipe's batch size. The 150-update
run still needs the finished context-extension weights. The host was
also pretraining the 7M base during these checks.

The staged eight-worker schedule makes 4,500 draws. Replaying those
streams gives 345,618 targets. The original 15-worker schedule draws
345,532. Those counts give the expected totals for each schedule.
