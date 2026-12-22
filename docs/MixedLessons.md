# Train on more varied examples

The [chat-start run](ChatStart.md) improved recall of the lessons.
This run tests whether more variety helps with new questions. It keeps
the shipped Elijah start, tokenizer, reply mask, optimizer and 192
updates. The training set rises from 192 to 384 conversations.

## What goes into the training set

`MIXDATA.HC` preserves `WIDE.TSV` as the first 192 conversations. It
adds 32 cases each about weights on a scale, elapsed times, inventory,
sealed reports, revised delivery notes and constant intervals. The
[family map](../learn/MIXMAP.TSV) records which rows come from each
family. The new prompts and replies were written for Apostate and use
the [Unlicense](../LICENSE). The native loader checks the combined
file and rejects duplicate token sequences.

The existing reasoning tests stay on the evaluation disk. The [new
transfer questions](../tests/reason3.tsv) combine quantities and
premises in different settings. They include ties, limits, incomplete
evidence and corrected information. Some use skills from the training
families. The audit checks for repeated or copied wording. The
[comparison suite](Ordering.md) separately measures the local HolyC
feature and includes a model-only control.

## Native training

On 21 December 2026 the [training guest](evidence/VMware/Mix/TRAIN.LOG)
ran UnholyOS on VMware Workstation 17.6.4 build 24832109 with 15 vCPUs
and 4 GiB. The first staging attempt omitted the inference includes
needed by the trainer and stopped before any update. With those files
present, the first 96 updates ran in 233.91 guest seconds. The resumed
96 took 230.49 seconds. The sampled trainer task heap reached
877,834,472 bytes.

The host audit replayed all 15 worker streams in both restart records.
It counted 242,864 sampled positions and 116,660 reply targets. The
192-conversation chat-start run scored 137,015 reply targets in the
same number of updates. The larger set changed how often the original
lessons were sampled and how many answer tokens each batch contained.

| File | SHA-256 |
| --- | --- |
| `MIX.TSV` | `e9ffa820e84596158fb6b744cb6010bb513826ccbf6fb313e4d513c2069e3cc9` |
| `MIXMID.BIN` | `48dd7c27fdedeaeccff87f53f421433e478d66ca2c9f153afe1a8868105952dd` |
| `MIX.BIN` | `4307b382aff95b8da41b087d29497d9ea4ece5bb1dd5dba09f53dcc98835ab05` |

## Answers and cost

The evaluation guest used four vCPUs, 4 GiB, kernel FNV64
`5E4F2A7A1BD5976A`, SSE2 and Q8 KV. All three models took the new
transfer and comparison tests at temperature zero with an 80-token
limit in the same guest. The mixed questions for Elijah are from
[the comparison run](Ordering.md). Chat-start's earlier mixed score
was 0/75 on its own and 30/75 with the earlier local features.

| Model | New transfer, alone | Comparisons, alone / local | Mixed, alone / local |
| --- | ---: | ---: | ---: |
| Shipped Elijah `9BA5E0CB0028ADC6` | [0/25](evidence/VMware/Mix/Elijah/XFER3.DD) | 0/25 / 25/25 | 0/75 / 31/75 |
| Chat-start `453E3422F254A04A` | [0/25](evidence/VMware/Mix/Warm/XFER3.DD) | 0/25 / 25/25 | [Earlier run](ChatStart.md#answers-and-cost) |
| Mixed lessons `E2D99A75870FA677` | [0/25](evidence/VMware/Mix/Candidate/XFER3.DD) | [0/25 / 25/25](evidence/VMware/Mix/Candidate/) | [0/75 / 31/75](evidence/VMware/Mix/Candidate/) |

The mixed lesson pair also scored 0/25 alone and 4/25 with local
features on the related questions. It produced no fully correct
reply on [either earlier reasoning set](evidence/VMware/Mix/Candidate/).
On the unplugged lamp question it started with the right “No” and then
talked about a report and a lock. On the new transfer test it answered
the cart weight question with an anvil. The [comparison answers](evidence/VMware/Mix/Candidate/ORDCHAT.DD)
matched the shipped pair's answers because chat derived them from the
premises.

With the correct preceding tokens, the candidate repeated [85 of the
259 Wide replies](evidence/VMware/Mix/Candidate/RECALL.DD) in Q8 with
penalty 1.12. Chat-start repeated 217. The test covers the original
Wide lessons and gives no estimate of recall on the 192 added cases.
The [balanced sampling trial](BalancedLessons.md) checks how much of
that loss comes from drawing fewer examples in three of the four skills.

The [clock check](evidence/VMware/Mix/Candidate/TIME.DD) measured
1.052 ms to first sample and 6,160 tokens/s without prefill. With
1,920 prompt tokens it measured 444.376 ms and 3,114 tokens/s. The
task heap grew by 5,651,664 bytes after setup. The weights file is
12,077,624 bytes. Different token traces and guest runs limit comparison
with the [earlier timings](ChatStart.md#answers-and-cost).

The shipped Elijah pair stays the default. The mixed checkpoint ran
only in VMware. The [ThinkPad result](Escape.md#typing-music-and-video)
covers the earlier guide build and the user's observation of smooth
music and video during Apostate use.

## Repeat the run

Prepare the files from the [reply-only experiment](ReplyTraining.md#repeat-the-experiment)
in a fresh UnholyOS folder. Use the original `elijah_sft_2048.bin` and
`elijah_bpe.bin`, the verified `WIDE.TSV`, and `learn/MIXDATA.HC`.
`MIXDATA.HC` also loads the trainer. Run these commands on 15 CPUs
with 4 GiB.

```c
ExeFile("MIXDATA.HC");
ApSegment("MIXMID",96,192,15,15,0.003,NULL,"MIX.TSV","elijah_sft_2048.bin");
ApSegment("MIX",192,192,15,15,0.003,"MIXMID","MIX.TSV","elijah_sft_2048.bin");
```

Keep `MIX.TSV` and both sets of `.BIN`, `.MOM` and `.RST` files.
Copy them out to `run` and verify the draws and restart records.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --mix run/MIX.TSV run
```

Bind `MIX.BIN` with `BindModel("MIX.BIN","elijah_bpe.bin",TRUE);`
in a fresh standalone folder. Follow the [mixed and related checks](Wide.md#repeat-the-comparisons)
and the [comparison check](Ordering.md#repeat-the-check). Place
`tests/REASON3.HC` and `tests/COMPARE.HC` in the test folder and copy
`tests/reason3.tsv` there as `REASON3.TSV`. Run `ExeFile("REASON3.HC");`
to save `XFER3.DD`. Use the [same timing and recall checks](ChatStart.md#answers-and-cost)
with `WIDE.TSV` so that recall is measured on the same 259 replies.
