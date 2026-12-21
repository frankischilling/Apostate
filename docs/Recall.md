# Checking a longer fine-tune

## Training inside UnholyOS

Use `7ea889590f59aacc7d3c27c8bf17a69dadbf2567` and the [Seed
training folder](Seed.md#run-it-in-unholyos), including `learn/RESUME.HC`.
We ran the same YaRN weights, Elijah BPE, 96 conversations, Terry
optimizer, 15 draws and 15 workers in the 4 GiB VMware guest. We
changed the schedule length from 96 updates to 192. That also changes
warmup from 10 to 19 updates and stretches cosine decay. The first
96 updates therefore do not reproduce Seed.

At the HolyC prompt in a fresh training directory enter

```c
ExeFile("LONG.HC");
ApSegment("MID",96,192,15,15,0.003);
ApSegment("TWICE",192,192,15,15,0.003,"MID");
```

Check the first result before starting the second call. The
[restart guide](Restart.md) explains the three files in each save.
The second call should restore 96 updates and 103,079 targets. Copy
the two complete saves to the host in a directory called `run`.
Keep the original BPE, `TRAIN.TSV` and the YaRN input with them.

## How to check the answers

Use `64abc1c219ecc786131f874eb4921965265a3775` for the guest tests.
Start with a [fresh standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
for each pair. Include `tests/COMPARE.HC`, `tests/PAIRTEST.HC`,
`tests/QUEST.HC`, `tests/RECALL.HC`, `learn/FRAMES.HC` and
`learn/TRAIN.TSV`. Copy `tests/heldout.tsv`, `tests/transfer.tsv` and
`tests/novel.tsv` as `HELDOUT.TSV`, `TRANSFER.TSV` and `NOVEL.TSV`.
Keep all question files off the training disk. The scoring driver
reads the question and follow-up fields, leaving the rubric out of chat.

Use the [model pairing instructions](Models.md). Select the original
prompt format for Elijah. For Seed or Twice, use the second format.
For instance, in a fresh terminal with `TWICE.BIN` in that directory,
enter

```c
#include "BIND.HC";
BindModel("TWICE.BIN","elijah_bpe.bin",TRUE);
ExeFile("QUEST.HC");
```

Keep `CAND.DD` and all six transcripts. For each version 2 model
open a new terminal in that same directory and run
`ExeFile("RECALL.HC");`. Save `RECALL.BIN` and `RECALL.DD`.

### What recall measures

For every conversation the guest supplies the correct text up to each
prediction. It compares the next ID with the recorded target before
moving on. A wrong prediction never becomes part of the next input.
The F64 model runs one forward pass per conversation. The Q8 model
feeds the same IDs through the chat cache. Both use greedy selection
with a repetition penalty of 1.00 or the usual 1.12.

The reply count includes the end marker. A complete match needs every
ID, including that marker. A follow-up starts with the recorded first
answer. Chat ordinarily sees its own first answer. These figures
measure recall of the training data. They cannot tell us whether a
model will answer a new question or accept another correct wording.

Each row of `RECALL.BIN` contains eight little-endian I32 fields. The
first four are the conversation number, prefix position, role and target.
The other four are predictions for F64, F64 with penalty, Q8 and Q8
with penalty. The host rebuilds the 6,989 targets from the training
text, checks row order, then recounts all four paths.

### Host checks

Use the current checking tools from the checkout root. Follow the
[verse test](Scripture.md) to obtain `KJV` and `VERSES.BIN` from
the same guest build. Set `d` to the folder containing one model's
outputs and `id` to its uppercase FNV64 identifier.

```sh
for tool in audit paired report; do
  g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic "tests/$tool.cpp" -o "/tmp/$tool"
done
/tmp/audit --extended run
/tmp/audit --recall "$d"
/tmp/paired --context --pair-id "$id" tests/heldout.tsv "$d/ALONE.DD" "$d/LOCAL.DD" KJV VERSES.BIN
/tmp/paired --context --pair-id "$id" tests/transfer.tsv "$d/RAW.DD" "$d/HELP.DD" KJV VERSES.BIN
/tmp/paired --context --pair-id "$id" tests/novel.tsv "$d/PLAIN.DD" "$d/EXTRA.DD" KJV VERSES.BIN
```

Skip `--recall` for Elijah. Its text delimiters differ. Append
`docs/evidence/VMware/ELVAL.DD` to the first paired command for
Elijah to verify the original answers. Check each response against
the rubric. An exact quotation can still miss the question.

## Repeat the timing check

[The combined driver](Device2.md) runs this check alongside the questions
and two short training segments in a single boot.

The earlier [CPU help run](Live.md#checks-and-limits) reported two
very different tick rates in the same session. The kernel's
`Kernel/KMisc.UCPP` updates `cnts.time_stamp_freq` in `TimeCal`.
`Adam/WinMgr.UCPP` calls it during desktop activity. The separate
`tS` clock uses the high precision event timer when available and
the system timer otherwise. We checked these paths at
`453dcafc63dc52bfda847fb5a52345f4bd78c0c4` and Terry A. Davis's
`Kernel/KMisc.HC` at `c26482bb6ad3f80106d28504ec5db3c6a360732c`.

Add `tests/CLOCK.HC` to another fresh standalone folder. Keep the
original checkpoint and tokenizer under their shipped names. Copy
the model and manifest from each version 2 pair as `SEED.BIN`,
`SEED.AP`, `TWICE.BIN` and `TWICE.AP`. The guest verifies both
against `elijah_bpe.bin`. Run `ExeFile("CLOCK.HC");` and collect
the three DD files. On the host run

```sh
/tmp/report --clock ORIGINAL.DD FIRST.DD SECOND.DD
```

For each model the driver measures ticks per second over two
750 ms sleeps and across the entire benchmark. If the highest
rate exceeds the lowest by more than 2%, the checker rejects
the run. We chose this tolerance for this experiment. The checker
uses the rate measured during the benchmark to convert raw ticks.
Agreement measures consistency between guest timers. It does not
measure how closely guest time follows an external clock.

Each prompt length has four passes. Drop the first and take the
median of the other three. Time to first sample includes prefill.
The rate covers 50 generated tokens without terminal output.
The two inputs use the [same settings as the control](Workers.md).
A heap reading after setup excludes temporary allocations and
other tasks. Measure peak RAM and interactive use separately.
