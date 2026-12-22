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
