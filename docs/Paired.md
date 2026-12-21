# What local lookup changed

On 21 December 2026 the standalone app answered four of 25 turns correctly
with local features enabled. With those features off, every answer matched
the original Elijah control byte for byte. The weights stayed the same.

| Skill | Turns | Elijah | Apostate model only | Apostate with local features |
| --- | ---: | ---: | ---: | ---: |
| UnholyOS | 6 | 0 | 0 | 0 |
| HolyC | 6 | 0 | 0 | 0 |
| KJV | 7 | 0 | 0 | 4 |
| General | 6 | 0 | 0 | 0 |
| Total | 25 | 0 | 0 | 4 |

[The later lookup test](Live.md) reports both this set and a second
set after changes to processor and launcher help.

## VMware

The [four-vCPU guest](Baseline.md) ran
`86c5522b1a7922e33423279ee6de4244a49b5026` during the separate YaRN job.
The original [checkpoint and BPE](Workers.md) came from veriepicc/Elijah
at `8fdcf9be524ff8a5139bae72c1f1161e79f909fc`. The app used SSE2, Q8
dense matrices, HolyQuant Q8 KV, temperature zero and an 80-token limit.
Each row started a fresh session. Follow-ups stayed in the same session.
Both runs used the same prompt format. Only the local feature switch
changed. The driver sent the questions to chat and left the rubric out.

Read the [original](evidence/VMware/ELVAL.DD),
[model-only](evidence/VMware/ALONE.DD) and [local](evidence/VMware/LOCAL.DD)
replies alongside the [questions and criteria](../tests/heldout.tsv).
Of 12 changed replies, eight still failed. These are the manual scores
with local features on. A dash means the row had no follow-up.

| Row | First | Follow-up | What happened |
| ---: | ---: | ---: | --- |
| 1 | 0 | 0 | Matched the word `Busy` and never gave a CPU command or prompt. |
| 2 | 0 | 0 | Asked for the name and then linked to the glossary. |
| 3 | 0 | – | Failed to ask what would not open. |
| 4 | 0 | – | Failed to acknowledge missing playback history. |
| 5 | 0 | 0 | Suggested `Mount` for an array problem. There was no code to run. |
| 6 | 0 | – | Missed the syntax error. |
| 7 | 0 | 0 | Explained neither allocation nor ownership. |
| 8 | 0 | – | Asked for a command or filename instead of giving a print example. |
| 9 | 1 | 1 | Quoted Psalms 23:4 and 23:5 exactly. |
| 10 | 0 | 0 | Missed the speaker and the passage. |
| 11 | 1 | – | Rejected the nonexistent chapter of Jude without quoting it. |
| 12 | 1 | 0 | Found Proverbs 15:1. Lost the reference when asked to explain it. |
| 13 | 0 | 0 | Returned no usable arithmetic. |
| 14 | 0 | – | Returned an empty answer. |
| 15 | 0 | 0 | Lost the correction. |
| 16 | 0 | – | Failed to ask for travel details. |

The reader had already printed all of Psalm 23 in a separate regression
test. The score measures the frozen questions, including the next-verse
request. It gives limited evidence about unseen passages. Keep these
questions and replies out of training. Use fresh problem families for
a blind test after working on these failures. The public examples do
not count toward this score.

## Physical W541

The [full recipe comparison](Replay.md#physical-thinkpad-w541) used
the same 25 turns on the W541. Both copies scored 0/25 alone and
4/25 with local features. The same four Bible turns passed on both
machines.

## Repeat the comparison

Copy the [standalone files](../APOSTATE.md) and `tests/COMPARE.HC`,
`tests/SCORE.HC`, `tests/VERSES.HC` into a fresh test folder. Copy
`tests/heldout.tsv` as `HELDOUT.TSV` without converting line endings.
At the UnholyOS prompt in that directory, run

```c
ExeFile("SCORE.HC");
ExeFile("VERSES.HC");
```

Keep both chat reports and the verse export. Follow [the reader
instructions](Scripture.md) to expand the installed Bible as `KJV`.
Run the checks from the repository root with the outputs there.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror tests/verses.cpp -o /tmp/verses
g++ -std=c++20 -O2 -Wall -Wextra -Werror tests/paired.cpp -o /tmp/paired
/tmp/verses KJV VERSES.BIN
/tmp/paired tests/heldout.tsv ALONE.DD LOCAL.DD KJV VERSES.BIN docs/evidence/VMware/ELVAL.DD
```

The first check verifies all 31,102 verse offsets and texts. The second
checks prompts, turn order, mode, settings, the three quotations, the
missing chapter response and the control replies. Changing one word
in the first quotation failed at row 9. Substituting the model-only
report for the local one failed at row 1.

For another checkpoint with the original BPE and dimensions, use a new
folder and [the four-CPU driver](Models.md). Omit the last
argument to the host checker when you expect the model answers to change.
Score the text against the rubric even if the file checks pass.
