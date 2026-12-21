# Compare things you name in chat

Say `A train is faster than a bicycle. A bicycle is faster than walking.
Which is slowest?` Follow up with `Which is fastest?` Apostate uses the
comparisons you gave it. If a premise changes, say `Actually, the bicycle
is faster than the train. Which is fastest?`

The same feature handles weight, height, arrival order, finishing order
and north, south, east and west. Say who or what you are comparing in
each statement. Apostate can keep up to eight names and sixteen direct
comparisons at a time. It asks for help if the claims conflict or leave
their order unknown. Compass comparisons give direction only. A change of subject or `/reset`
clears the comparisons.

## VMware results

Source commit `8fa344174cd31cf10a63b8b211a42f5db8259335` ran on 21
December 2026 in VMware Workstation 17.6.4 build 24832109. The offline
guest used four vCPUs, 4 GiB, kernel FNV64 `5E4F2A7A1BD5976A`, SSE2
and Q8 KV. Both runs used the shipped Elijah weights
`9BA5E0CB0028ADC6`, BPE `438C6D9DA6454555`, temperature zero and an
80-token limit. The [questions and rubrics](../tests/ordering.tsv) were
committed before the implementation. They target the comparison
feature and cover 25 turns in 16 conversations.

| VMware test | Model alone | Local features |
| --- | ---: | ---: |
| Comparison turns | [0/25](evidence/VMware/Order/ORDRAW.DD) | [25/25](evidence/VMware/Order/ORDCHAT.DD) |
| Earlier mixed questions | 0/75 | 31/75 |
| Questions about the Wide lessons | 0/25 | 4/25 |

On the mixed sets, the first set rose from 17/25 to 18/25. Apostate now
identifies walking as the slowest. The [new transcript](evidence/VMware/Order/LOCAL.DD)
also shows the expected variation in live CPU load. The other two sets
held at 9/25 and 4/25 with identical reply text. The model-only replies
matched the previous run across all four sets. The guide check passed
15 replies, 12 links and three excerpts.

The [context check](evidence/VMware/Order/ORDCTX.DD) kept a corrected
finish order, asked for a premise after `/reset` and discarded a speed
comparison when the subject changed to a lanyard. The earlier
[W541 guide and media checks](Escape.md#typing-music-and-video) used
the same model weights. The [one-command desktop check](Escape.md#run-the-checks-with-one-command)
includes the comparison test. It still needs a W541 run.

## Repeat the check

Use a fresh [standalone test folder](../APOSTATE.md#prepare-a-standalone-copy)
with the original Elijah pair. Add `tests/ORDERCHK.HC` and
`tests/COMPARE.HC`. Copy `tests/ordering.tsv` as `ORDERING.TSV`.
Start UnholyOS with at least four logical CPUs and run the test from
the folder.

```c
ExeFile("ORDERCHK.HC");
```

Score `ORDRAW.DD` and `ORDCHAT.DD` against the last column of the
fixture. `ORDCTX.DD` shows what happened after correcting a claim, using
`/reset` and changing subjects.
