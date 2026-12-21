# Training Elijah again and checking both copies

On 21 December 2026 UnholyOS on VMware reproduced veriepicc's Elijah
1.5M checkpoint and BPE byte for byte. [The training report](Recipe.md)
gives the commands, elapsed times, logs and hashes of the earlier saves.
This run establishes the control. We still need a model that can answer
questions outside its training text.

## Inputs

The test used commit `4502ec4e2dfcfeb527613bc565dedbee9172c6b1`.
The [driver](../tests/REPLAY.HC) ran the newly trained pair first, then
loaded the shipped files separately. We checked all 55 inputs on disk.
The model uses 1,509,696 parameters, a 1,024-entry BPE and 2,048 positions.
Both inference runs used four CPUs, SSE2, Q8 dense matrices and Q8 KV.

| File | SHA-256 |
| --- | --- |
| `MODEL.BIN` and `elijah_sft_2048.bin` | `2d344cca12b014dac3fe2e46cf35d69b237e87cb5632ea61c44386ccfec61cda` |
| `MODEL.BPE` and `elijah_bpe.bin` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| `MODEL.AP` | `9b3e76925440d53864636734a7479fec9e79c11a389e43be696be541623270ba` |

## VMware

The [four-vCPU VM](Baseline.md) ran after the training guest shut down.
Its kernel FNV64 was `5E4F2A7A1BD5976A`. The setup measurement includes
checking and reading the pair, starting workers and allocating the model
and cache. Earlier file checks can warm the disk cache. All timings use
the TSC frequency recorded for that group.

| Copy | Setup, ms | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Reproduced](evidence/VMware/Recipe/CAND.DD) | 96.43 | 0.959 | 5,687 | 513.781 | 2,557 |
| [Shipped](evidence/VMware/Recipe/CONTROL.DD) | 68.83 | 0.873 | 6,684 | 429.776 | 2,495 |

The [benchmark](Workers.md) omits printing. Both runs added 5,651,664
bytes to the measured task heap at setup. The 50-token fingerprints
matched on all four repetitions at each length. The timing variation
between identical files shows why a single faster measurement cannot
establish an improvement.

Every model-only reply matched the original control. With local
features enabled, the same four KJV turns passed in both runs. The
[per-turn findings](Paired.md) still apply. Temperature was zero,
the generation limit was 80 and each follow-up shared a conversation
with its first question.

| Copy | Model only | With local features | UnholyOS | HolyC | KJV | General |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Reproduced | [0/25](evidence/VMware/Recipe/ALONE.DD) | [4/25](evidence/VMware/Recipe/LOCAL.DD) | 0/6 | 0/6 | 4/7 | 0/6 |
| Shipped | [0/25](evidence/VMware/Recipe/ELMODEL.DD) | [4/25](evidence/VMware/Recipe/ELLOCAL.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

The four skill columns show the scores with local features on. Each
skill scored zero without them. In two separate tasks the reproduced
model answered “What is love?” with `the word of eth in ti` at the
eight-token limit. [Both](evidence/VMware/Recipe/WINDOW.DD)
[windows](evidence/VMware/Recipe/REOPEN.DD) answered, stopped the workers,
reset and quit. The [terminal sweep](evidence/VMware/Recipe/BYTES.DD)
matched all 256 byte renderings.

The source checker verified [14 replies and 11 links](evidence/VMware/Recipe/SOURCES.DD).
The [seven listings](evidence/VMware/Recipe/CODE.DD) matched the programs
previously [run in a disposable guest](Exercises.md). The [time calculator](evidence/VMware/Recipe/PLAN.DD)
passed 500 three-turn schedules and five boundary checks. The [CPU command](evidence/VMware/Recipe/POOL.DD)
reported idle workers after the last reply and quit. The verse checker
matched all 31,102 records. These checks use the shipped weights and
stay outside the 25-turn score.

## Physical ThinkPad W541

On 21 December 2026 the W541 ran the same commit from `C:/APFULL` in
UnholyOS. We verified all 55 input hashes before and after the run and
read back all 14 reports. Its i7-4710MQ has eight hardware threads. The
benchmark, paired questions and two chat windows used four. Setup added
5,651,664 bytes to the task heap in both runs. This measures resident
allocations at one point. Peak RAM and interrupt latency remain open.

| Copy | Setup, ms | Short first sample, ms | Short tokens/s | Long first sample, ms | Long tokens/s |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Reproduced](evidence/W541/Recipe/CAND.DD) | 66.52 | 0.828 | 6,662 | 391.509 | 3,507 |
| [Shipped](evidence/W541/Recipe/CONTROL.DD) | 74.26 | 0.841 | 6,619 | 392.902 | 3,501 |

The first sample includes processing the prompt. The long test uses
1,920 tokens. At both lengths the 50-token traces matched the VM and
the shipped copy on every repetition. Neither benchmark prints the reply.

| Copy | Model only | With local features | UnholyOS | HolyC | KJV | General |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Reproduced | [0/25](evidence/W541/Recipe/ALONE.DD) | [4/25](evidence/W541/Recipe/LOCAL.DD) | 0/6 | 0/6 | 4/7 | 0/6 |
| Shipped | [0/25](evidence/W541/Recipe/ELMODEL.DD) | [4/25](evidence/W541/Recipe/ELLOCAL.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

The W541 gave the same answers as the VM. Three local links changed to
match the installed drive or declaration line. The [installed help test](evidence/W541/Recipe/SOURCES.DD)
found 309 files and 1,355 declarations under kernel FNV64
`C90195EE2EEC2DB5`. All 14 test replies and 11 links passed against files
from that installation. The verse export matched the VM byte for byte.
The [seven listings](evidence/W541/Recipe/CODE.DD) matched the code tested
inside VMware. The W541 displayed the listings as text. The [calculator](evidence/W541/Recipe/PLAN.DD)
passed the same 505 checks.

The [first window](evidence/W541/Recipe/WINDOW.DD) and [relaunch](evidence/W541/Recipe/REOPEN.DD)
gave the same eight-token reply as VMware. The [byte sweep](evidence/W541/Recipe/BYTES.DD)
matched every byte. [Worker checks](evidence/W541/Recipe/POOL.DD) showed
that the application stopped the workers after answering and on exit.
Typing, music and webcam use during generation still need a hands-on test.

## Repeat the checks

Follow [the standalone guide](../APOSTATE.md#compare-a-full-training-run-with-the-shipped-model).
On a host, point `d` to the output folder. To check the archived VMware
run, use the following commands from the repository root. Set
`d=docs/evidence/W541/Recipe` for the hardware run.

```sh
d=docs/evidence/VMware/Recipe
for f in report paired terminal verses
do
  g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic "tests/$f.cpp" -o "/tmp/$f" || exit 1
done
/tmp/report "$d/CONTROL.DD" "$d/CAND.DD"
/tmp/terminal "$d/BYTES.DD" "$d/WINDOW.DD" "$d/REOPEN.DD"
```

For the verse and answer checks, supply the expanded installed `KJV` and
its [guest verse export](Scripture.md). Both stay outside the repository.

```sh
/tmp/verses KJV VERSES.BIN
/tmp/paired tests/heldout.tsv "$d/ALONE.DD" "$d/LOCAL.DD" KJV VERSES.BIN docs/evidence/VMware/ELVAL.DD
/tmp/paired tests/heldout.tsv "$d/ELMODEL.DD" "$d/ELLOCAL.DD" KJV VERSES.BIN docs/evidence/VMware/ELVAL.DD
```

The last argument requires an exact match to the original model-only
answers. Omit it for an intentionally different checkpoint. Always
read the raw answers against the frozen rubric.
