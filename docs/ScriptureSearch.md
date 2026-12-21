# Find KJV wording across verse breaks

Try `Find KJV "Jesus wept then said the Jews behold how he loved him"`.
Apostate finds John 11:35–36 and prints both verses with their references.
The search ignores punctuation and letter case. The quotation keeps
the spelling, punctuation and line breaks from the installed KJV.

A phrase can span up to eight verses in one book. Try
`Show John 3:36-4:2` to read an explicit range across two chapters.
Longer ranges open eight verses at a time. Say `next` to continue
reading a range. Reversed ranges and ranges across different books
get an error.

When more than one passage matches, Apostate shows the first two in
Bible order. Say `first` or `second` to read one, or `more matches` to
see the next choices. After you change topics or use `/reset`, give
the phrase again. Apostate still labels interpretations drawn from
`STUDY.TSV` as “My reading.”

## VMware results

On 21 December 2026 the standalone build at
`09c568b18c25f6a5e43b11965787846a3d06a7b1` ran in UnholyOS on VMware
Workstation 17.6.4 build 24832109. The offline guest used four vCPUs,
4 GiB, kernel FNV64 `5E4F2A7A1BD5976A`, SSE2 and Q8 KV. Both chats
used the shipped Elijah weights `9BA5E0CB0028ADC6` and BPE
`438C6D9DA6454555`, with temperature zero and an 80-token limit.

| Set | Elijah alone | Local features |
| --- | ---: | ---: |
| [New search and range turns](../tests/scripture-search.tsv) | [0/25](evidence/VMware/ScriptureSearch/SPANRAW.DD) | [25/25](evidence/VMware/ScriptureSearch/SPAN.DD) |
| Earlier mixed questions | 0/75 | 35/75 |
| Earlier related questions | 0/25 | 5/25 |

The new questions were committed before the search changes. They
include a quoted phrase across a chapter break, an en-dash range,
ambiguous hits and an attempted join across two books. The
[context check](evidence/VMware/ScriptureSearch/SPANCTX.DD) reached
the last group of matches, declined a missing second choice,
cleared the search on reset or a new topic, and continued a
cross-chapter range onto its second page.

The host verified the entire 31,102-verse index against the expanded
text. All 23 verses in the new scored transcript and 10 in the
context check matched the installed text byte for byte. Changing
one word in Genesis 1:1 failed verification. The earlier [reading
script](evidence/VMware/ScriptureSearch/READ.DD) and [follow-up
script](evidence/VMware/ScriptureSearch/CONTEXT.DD) matched all 50
quotations. Mixed and related replies matched the previous build
apart from the live CPU estimate. The guide, comparison and HolyC
runtime controls passed again.

## Physical ThinkPad W541

The [one-command check](Escape.md#thinkpad-one-command-results) replayed
the same 25 turns. The [model-only](evidence/W541/ScriptureSearch/SPANRAW.DD)
and [assisted](evidence/W541/ScriptureSearch/SPAN.DD) replies matched
VMware byte for byte, scoring 0/25 and 25/25. The installed Bible
archive matched the reference archive by SHA-256. Using the expanded
text and its verified verse index, the host checked 23 printed verses
from the scored transcript and 10 from the
[context transcript](evidence/W541/ScriptureSearch/SPANCTX.DD).

## Repeat the check

Use a fresh [standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
with the bound original pair. Add `tests/SPANCHK.HC`,
`tests/COMPARE.HC` and `tests/VERSES.HC`. Copy
`tests/scripture-search.tsv` as `SEARCH.TSV`. Start UnholyOS with at
least four logical CPUs and run these commands from the test folder.

```c
ExeFile("SPANCHK.HC");
ExeFile("VERSES.HC");
```

Score `SPANRAW.DD` and `SPAN.DD` against the last column of the
fixture. Save `SPANCTX.DD` and `VERSES.BIN`. For the host check, use
the [expanded installed KJV](Scripture.md#run-the-checks) and the same
guest's `VERSES.BIN`.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/verses.cpp -o /tmp/verses
/tmp/verses --quotes KJV VERSES.BIN SPAN.DD SPANCTX.DD
```
