# Compare reasoning choices in both answer orders

Give the model two options and read its scores for the letters A and
B. Ask the same question with the options reversed. Count how often
the model prefers the correct answer both times. A preference for
one letter can score 12 of 24 choices without answering any question
correctly in both orders.

The [12 questions](../tests/choice.tsv) include arithmetic, order,
corrections and claims about what someone can know. They were
written for this test and use the project's [Unlicense](../LICENSE).
Keep this file off training disks. The test runs without local
lookup and feeds the same prompt tokens to both paths. The F64 path
uses the trainer's forward pass. The Q8 path uses the standalone
inference cache. The [open-ended comparison](Roadmap.md#scoring)
checks whether the model can generate useful answers.

## VMware results

On 22 December 2026, a 4 GiB VMware Workstation 17.6.4 guest used
four vCPUs and the [stock UnholyOS IDE image](MemoryProfiles.md#repeat-in-windows-vmware).
Both checkpoints used the original BPE and the version 1 prompt
format. The provisional 7M had trained for one update.

| Checkpoint | F64 choices | F64 both orders | Q8 choices | Q8 both orders | Changed choices |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Shipped Elijah 1.5M](evidence/VMware/ChoiceProbe/ELIJAH.DD) | 11/24 | 1/12 | 13/24 | 2/12 | 4/24 |
| [Provisional 7M](evidence/VMware/ChoiceProbe/ONE7M.DD) | 12/24 | 0/12 | 13/24 | 1/12 | 1/24 |

Positive scores mean the correct letter had the higher logit. Each
report gives both signed differences for each path. Counting the
signs again on the host reproduced the totals. The provisional
checkpoint picked the same letter after each swap in the F64 run.
Keep the shipped model as the default while the full 7M candidate
trains.

A [1.5M checkpoint from two conversation updates](evidence/VMware/ChoiceProbe/FRAMED.DD)
also ran the test with version 2 role markers. Both paths scored
12/24 choices and 0/12 correct in both orders. A repeat from a clean
app disk reproduced all three reports byte for byte.

## Repeat the check

Use the [standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
for the model shape, with its matching native `TRAINMOD.HC` and
inference files. Bind the checkpoint and original BPE as described
in the [model guide](Models.md). Copy `tests/CHOICE.HC` and copy
`tests/choice.tsv` as `CHOICE.TSV`. Then run

```c
ExeFile("CHOICE.HC");
```

The test saves `CHOICE.DD` after all 12 questions. Use a new folder
for each model so each report stays with its checkpoint and
manifest. Check both orders before using raw choice counts to
interpret a training change.
