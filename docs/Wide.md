# Train on 192 conversations

See the [training results and four-model test](Breadth.md) for the
checkpoint hashes, measured costs and answers.

The [previous run](Duration.md) could repeat 126 of 128 training
replies under the usual Q8 settings. It missed all 75 evaluation
turns on its own. This experiment doubles the number of conversations
and keeps the same model, BPE, YaRN starting weights, optimizer,
worker seeds and 192-update schedule. Longer examples change the
number of tokens processed in each batch.

## What goes into the file

Use `8bb0c466907f62b762a2dadadc372c54556e2163` for the training
files. [MORE.TSV](../learn/MORE.TSV) adds 24 conversations per skill to
[the first 96](Instructions.md). The combined set has 259 replies in
192 conversations. Of these, 66 have follow-ups. Five conversations
exceed 128 tokens. The longest uses 166. A pass through the text has
14,949 prediction targets, up from 6,989.

[The map](../learn/MOREMAP.TSV) numbers the new conversations from
97 through 192, following [the first map](../learn/FAMILIES.TSV).
We assigned these topics before writing the new examples. The
questions, code, paraphrases and explanations are original work for
Apostate under the [Unlicense](../LICENSE). We used no personal files
or chat transcripts.

| Conversations | Subject | What we checked |
| --- | --- | --- |
| 97–120 | Editor actions, keyboard shortcuts and mouse coordinates | Installed manuals by Terry A. Davis and the UnholyOS contributors |
| 121–144 | Strings and pixel coordinates | [Eight functions](../learn/MORE.HC) and boundary cases in a disposable guest |
| 145–168 | Joseph, food in the wilderness, the sower and the storm | Genesis 37 and 40–41, Exodus 16 and Mark 4 in [the installed KJV](Scripture.md) |
| 169–192 | Missing evidence, packs and leftovers, testing an explanation | Original problems with invented quantities and situations |

The Scripture replies give references and paraphrases. The reader
checks the numbered text before printing a quotation. The original
Elijah pretraining covered the Bible. The reader already had a note
on Mark 4:14–20. Neither source makes those verses new to the app.

The manuals came from the four-CPU guest with kernel FNV64
`5E4F2A7A1BD5976A`. Each expanded file matched the corresponding
[UnholyOS source](https://github.com/frankischilling/unholyos/tree/453dcafc63dc52bfda847fb5a52345f4bd78c0c4/Doc).
The menu lists the shortcuts. We did not press every key.

| Installed file | SHA-256 after expansion |
| --- | --- |
| `Doc/EdPullDown.DD` | `e1555873298d749e90e8342bb9f4d0141c75d106b8bdc8d9f9953ac0d7fca94f` |
| `Doc/KeyAlloc.DD.Z` | `41da08c1ca2599cb5032bfc5155e60ad63fa4c117d864021e1e4d44e95f1afe9` |
| `Doc/Mouse.DD.Z` | `c8d506e5e845c6ce2df6bc68eb23ab813da053cfe7fbef7eba54c12496cb1685` |

Run `ExeFile("MORE.HC");` in a fresh disposable UnholyOS task.
The [guest log](evidence/VMware/Wide/Learn02.LOG) reports
`Passed eight text and coordinate functions.` The string
examples need readable, zero-terminated buffers. The coordinate
examples assume valid dimensions and arithmetic that fits in I64.
The code for a string length stops at the first zero. It cannot
protect a caller who omits the terminator.

## Prepare the training disk

Use [the earlier setup](Recall.md#training-inside-unholyos) in a new
directory with 15 processors and 4 GiB of guest memory. Include
`learn/WIDE.HC`, `learn/MORE.TSV` and the original `learn/TRAIN.TSV`.
Keep the evaluation files off this disk. At the HolyC prompt run

```c
ExeFile("WIDE.HC");
```

Expect `Saved and verified WIDE.TSV.` The script inserts one blank
line and refuses to overwrite the output. The guest produced 28,800
bytes with SHA-256 `b313a3b3f8b7cd1907e155e75e4a540dc1f36a857dc11cf1df5bf8097ed0567b`.
The [guest](evidence/VMware/Wide/WideSet.LOG) warned about a register
in `ApRunNames`. A repeat call left the
file intact. Check the file on the host from the checkout root.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --wide WIDE.TSV
```

The checker reads both maps and all 20 code listings, rejects repeated
opening prompts and compares normalized questions against the tests.
In separate copies it caught a question from the second set and a
one-character error in the mirror function. The checks cannot rule
out a paraphrase.

## Run and resume

If you reopened the terminal, load `ExeFile("LONG.HC");` first.
Run each segment at the HolyC prompt and check its save before
continuing.

```c
ApSegment("MID",96,192,15,15,0.003,NULL,"WIDE.TSV");
ApSegment("WIDE",192,192,15,15,0.003,"MID","WIDE.TSV");
```

The expected cumulative target counts are 110,132 and 222,285. Keep
the `.BIN`, `.MOM` and `.RST` files for both saves. Put them and
`WIDE.TSV` in a new host directory called `run`. Then use

```sh
/tmp/audit --wide run/WIDE.TSV run
```

This checks both sets of weights, both momentum files, the schedule
and all 15 random streams. Use [the restart guide](Restart.md) to
recover from an interrupted segment.

## Check the new wording separately

We froze [25 questions](../tests/related.tsv) at
`cee96a8a3d9bb4ad2ed7a9ff6cfe2011558d4174` after training began and
before reading answers. They reuse the new lesson topics with other
wording or quantities. Keep them separate from [the earlier 75](Duration.md).
They measure how well a model can apply a familiar rule. They say
little about its ability to learn an unfamiliar subject.

We used `a936f1f7b2bd3cd0cc6129c63c8a916662434f83` on four VMware CPUs
with 4 GiB, SSE2, Q8 KV and BPE `438C6D9DA6454555`. As before, each
row starts fresh. We scored the two turns separately against the last
column, with temperature zero and a limit of 80 tokens.

| Model and FNV64 | Alone | With local features | OS | HolyC | KJV | General |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Elijah `9BA5E0CB0028ADC6` | [0/25](evidence/VMware/Wide/Rel01/NEAR.DD) | [4/25](evidence/VMware/Wide/Rel01/GUIDED.DD) | 0/6 | 0/6 | 4/7 | 0/6 |
| Twice `922EDDFF0B520255` | [0/25](evidence/VMware/Wide/Rel02/NEAR.DD) | [4/25](evidence/VMware/Wide/Rel02/GUIDED.DD) | 0/6 | 0/6 | 4/7 | 0/6 |

The skill columns score the complete app. Both read Mark 4:14 and
4:15, rejected Genesis 41:99 and quoted Exodus 16:36. Neither
explained the measure. The manual search found `Mouse.DD.Z` once
but gave neither requested field. That answer earned zero.

With correct prefixes, [Twice](evidence/VMware/Wide/Rel02/RECALL.DD)
predicted 126/259 complete replies in Q8 with penalty 1.12. The first
6,989 target records matched the original run byte for byte. All 126
successes came from the first 96 conversations. It predicted **0/131**
new replies exactly. The [timing check](evidence/VMware/Wide/Rel02/TIME.DD)
ran while the training guest was active. Use a separate idle run
to compare speeds.

## Repeat the comparisons

Follow [the earlier instructions](Recall.md#how-to-check-the-answers)
in a fresh folder per pair. Include `tests/RELATED.HC`, `tests/ONECLOCK.HC`,
`tests/CLOCK.HC` and `tests/related.tsv` as `RELATED.TSV`. For a
version 2 pair add `tests/MORECALL.HC` and the verified `WIDE.TSV`.
For the new weights use `BindModel("WIDE.BIN","elijah_bpe.bin",TRUE);`.
Then run these tests from the chat folder.

```c
ExeFile("ONECLOCK.HC");
ExeFile("QUEST.HC");
ExeFile("MORECALL.HC");
ExeFile("RELATED.HC");
```

Skip `MORECALL.HC` for the original Elijah pair. It uses different
role markers. Reserve `RECALL.HC` on its own for the first 96
lessons. The two recall tests share filenames, so give them separate
output folders. Check the first three sets as in [the host checks](Recall.md#host-checks).
Use the same variables and tools for the additional files.

```sh
/tmp/report --clock "$d/TIME.DD"
/tmp/audit --recall-wide "$d"
/tmp/paired --context --pair-id "$id" tests/related.tsv "$d/NEAR.DD" "$d/GUIDED.DD" KJV VERSES.BIN
```

Include `WIDE.TSV` with the exported recall files. The last command
checks the prompt order, model settings, three quotations and one
missing verse. Read all the replies to score them.
