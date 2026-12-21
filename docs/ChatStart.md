# Start fine-tuning from Elijah's chat weights

The [reply-only trainer](ReplyTraining.md) uses the full conversation as
input and scores the answer tokens and end markers. This run changed one
input. It started from the shipped Elijah chat weights `9BA5E0CB0028ADC6`
instead of the YaRN checkpoint `7092892D3FE18BB6`. The 192 conversations,
the 1,024-token BPE, the version 2 role markers, the 192 updates, and the
Terry schedule and random seeds stayed the same.

## Native run

On 21 December 2026 the [training guest](evidence/VMware/ChatStart/TRAIN.LOG)
ran in UnholyOS on VMware Workstation 17.6.4 with 15 virtual CPUs and
4 GiB. Both halves saved successfully. The first took 205.75 guest
seconds and the second took 246.40. The trainer's sampled heap reached
877,706,848 bytes. It processed 222,285 positions and scored 137,015
reply targets, the same counts as the YaRN-start run. The short desktop
rehearsal shared the host with training. These times do not establish a
training speed difference.

The host replayed the random draws and verified both sets of weights,
momentum, restart settings and all 15 worker streams. It rejected the
YaRN-start resume record when asked to check a chat-start run.

| File | SHA-256 |
| --- | --- |
| `WMID.BIN` | `e415b23b0d08d01fff43cfc3cde4f3a2726531e789a3e953bd03b71fbf64ece0` |
| `WARM.BIN` or `MODEL.BIN` | `2d8d22db3cc0f66d628915a1b74b1dc471eaf44d2007a6a7d338fb98237d430f` |
| `MODEL.BPE` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| `MODEL.AP` | `a29d198eeeb2f66246634dd088d32896a0513cb45adc1109091675e27d87a2c2` |

## Answers and cost

The [guide build](Help.md#manual-titles-and-follow-ups) ran both pairs in
the four-vCPU UnholyOS guest with 4 GiB, kernel FNV64 `5E4F2A7A1BD5976A`,
SSE2 and Q8 KV. We used temperature zero and an 80-token limit. The
[new reasoning questions](../tests/reason2.tsv) and their rubrics were
frozen before inference, outside the training disk. Their wording and
examples were written for Apostate and use the [Unlicense](../LICENSE).

| Model | Alone | Local help | Related alone / local | Earlier reasoning alone | New reasoning alone |
| --- | ---: | ---: | ---: | ---: | ---: |
| Elijah `9BA5E0CB0028ADC6` | 0/75 | 30/75 | 0/25 / 4/25 | [0/25](evidence/VMware/ChatStart/Elijah/REASON.DD) | [0/25](evidence/VMware/ChatStart/Elijah/FRESH.DD) |
| [Chat-start `453E3422F254A04A`](evidence/VMware/ChatStart/Warm/) | 0/75 | 30/75 | 0/25 / 4/25 | [0/25](evidence/VMware/ChatStart/Warm/REASON.DD) | [0/25](evidence/VMware/ChatStart/Warm/FRESH.DD) |

Local features accounted for 8/18 UnholyOS, 3/18 HolyC, 15/21 KJV and
4/18 general turns. The first evaluation missed the second model's
earlier reasoning report after a test flag carried over. The shared
runner at `ec8665fe5cdde0c5c9e2982414e34289dd92e9c0` saved both sets for
both models. The new set's answers matched the first attempt.

Given the correct preceding tokens, the chat-start model repeated
[217 of 259 training replies](evidence/VMware/ChatStart/Warm/RECALL.DD) in
Q8 with penalty 1.12. The YaRN-start run repeated 170. On new questions
it offered `Dir;` for a geometry question and failed to give the revised
time on a slow clock. The stronger training recall gave no improvement
on the test questions. We kept Elijah as the default pair and did not
run the experimental checkpoint on the W541. The [next run](MixedLessons.md)
kept the chat start and added 192 lessons. Recall on the original lessons
fell, and the new transfer questions remained unanswered.

| VMware pair | Short first sample | Short tokens/s | Long first sample | Long tokens/s |
| --- | ---: | ---: | ---: | ---: |
| [Elijah](evidence/VMware/ChatStart/Elijah/TIME.DD) | 0.532 ms | 8,160 | 307.322 ms | 4,479 |
| [Chat-start](evidence/VMware/ChatStart/Warm/TIME.DD) | 0.488 ms | 9,074 | 312.295 ms | 5,085 |

These four-CPU runs timed 50 tokens without printing. The long case
starts with 1,920 prefill tokens. Both model files are 12,077,624 bytes
and the task heap grew by 5,651,664 bytes after setup. The token traces
differ, so the rates cannot establish a faster inference implementation.

## Repeat the run

Follow [the reply-only setup](ReplyTraining.md#repeat-the-experiment) in
a fresh folder. Include the shipped `elijah_sft_2048.bin` and the original
BPE. At the HolyC prompt run

```c
ExeFile("LONG.HC");
ApSegment("WMID",96,192,15,15,0.003,NULL,"WIDE.TSV","elijah_sft_2048.bin");
ApSegment("WARM",192,192,15,15,0.003,"WMID","WIDE.TSV","elijah_sft_2048.bin");
```

Copy the two sets of `.BIN`, `.MOM` and `.RST` files and `WIDE.TSV` to
`run`. Use the audit tool from [the earlier setup](ReplyTraining.md#repeat-the-experiment).

```sh
/tmp/audit --chat-start run/WIDE.TSV run
```

Bind `WARM.BIN` with `BindModel("WARM.BIN","elijah_bpe.bin",TRUE);` and
repeat the paired checks. Copy `tests/reason2.tsv` as `REASON2.TSV` and
add `tests/FRESH.HC` and `tests/COMPARE.HC`. Run `ExeFile("FRESH.HC");`
to save `FRESH.DD`. Keep both reasoning sets off the training disk.
