# Following a passage in conversation

[The next run](Tracing.md) repeats the comparison with more HolyC exercises.
The [current search](ScriptureSearch.md) also reads across chapter
boundaries and lets you choose between matching passages.

On 21 December 2026 we tested `c06c41a956e3ca7e0da493e2049a58fb10a32b39`
in UnholyOS on VMware with four vCPUs and 4 GiB. We used the shipped
[Elijah 1.5M weights and tokenizer](Replay.md#inputs), SSE2 and Q8 KV.
Each scored answer had a limit of 80 tokens at temperature zero.

Both sets had already exposed problems in the [previous reader](Live.md).
Use them to check regressions. We need new questions to measure how well
the changes carry over. Neither set supplies examples or answers to chat.

| Set | Model alone | Previous reader | Current reader | OS | HolyC | KJV | General |
| --- | --- | --- | --- | ---: | ---: | ---: | ---: |
| [First](../tests/heldout.tsv) | [0/25](evidence/VMware/Passage/ALONE.DD) | 10/25 | [12/25](evidence/VMware/Passage/LOCAL.DD) | 6/6 | 0/6 | 6/7 | 0/6 |
| [Second](../tests/transfer.tsv) | [0/25](evidence/VMware/Passage/RAW.DD) | 2/25 | [5/25](evidence/VMware/Passage/HELP.DD) | 0/6 | 0/6 | 5/7 | 0/6 |

The four skill columns score the current reader. All five new passes
came from the installed Bible. On the first set the reader found
2 Kings 2:9 by looking for several words together in a single verse.
We counted the first answer because the quotation names Elisha as
the speaker. The follow-up gave the same reference and text. The
reader still has no study note to explain the contrast in Proverbs 15:1.

On the second set it read Nehemiah 2:3–4 after 2:2. It also warned
that only part of the requested wording matched Amos 5:24 and gave
the exact verse again on request. It missed both questions about Esther.
A word match alone cannot identify a person. For example, Genesis 25:33
mentions the buyer by name but refers to the seller as “he”.

The [later W541 run](Device2.md#physical-thinkpad-w541) matched the
full verse index and all 50 quotations across both reading scripts.

## Repeat the test

Use [a fresh standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
and copy these files from `tests/` into it. Keep the two TSV names
uppercase on the guest disk.

```text
READ.HC CONTEXT.HC VERSES.HC COMPARE.HC SCORE.HC TRANSFER.HC
heldout.tsv as HELDOUT.TSV
transfer.tsv as TRANSFER.TSV
```

Run the following at the HolyC prompt in that folder.

```c
ExeFile("READ.HC");
ExeFile("CONTEXT.HC");
ExeFile("SCORE.HC");
ExeFile("TRANSFER.HC");
ExeFile("VERSES.HC");
```

Copy the six DD logs and `VERSES.BIN` to a new directory on the host.
Set `d` to that directory to check your own logs. For the archived logs,
use the commands below with the [expanded KJV](Scripture.md) and the
matching `VERSES.BIN` in the checkout root.

```sh
d=docs/evidence/VMware/Passage
g++ -std=c++20 -Wall -Wextra -Werror -pedantic -O2 tests/verses.cpp -o /tmp/verses
g++ -std=c++20 -Wall -Wextra -Werror -pedantic -O2 tests/paired.cpp -o /tmp/paired
/tmp/verses KJV VERSES.BIN "$d/READ.DD" "$d/CONTEXT.DD"
/tmp/paired --context tests/heldout.tsv "$d/ALONE.DD" "$d/LOCAL.DD" KJV VERSES.BIN docs/evidence/VMware/ELVAL.DD
/tmp/paired --context tests/transfer.tsv "$d/RAW.DD" "$d/HELP.DD" KJV VERSES.BIN
```

The index agreed on 31,102 verses. All 41 quotations in the
[original 24 replies](evidence/VMware/Passage/READ.DD) and all nine
in the [14 new replies](evidence/VMware/Passage/CONTEXT.DD) matched.
Each scored set had five verified quotations and one rejected reference.
Replacing “judgment” with “justice” in a copy of the second log failed
the check on row 12, turn 1. A person still has to judge whether the
reply answers the question.
