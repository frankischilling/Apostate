# HolyC runtime examples

Ask “How do I read the first byte of a file in HolyC?” Then ask who
releases the buffer. Apostate can also show zeroed allocation, draw
into a private bitmap, pause a task, play a short tone or print a
literal dollar sign. It checks the functions against the exports in
the current HolyC session. When the installed index has a declaration,
the reply links to that line. The chat prints code as text.

Ask about the current example with “Does that paint the desktop?” or
“Which function releases that buffer?” An unrelated question or
`/reset` clears the topic. Apostate asks which drawing context you
mean if you return to the desktop question without an example.

## VMware results

On 21 December 2026 the standalone build at
`0ffae3683f7a4ba7ce3505e279dba6a3507e92dd` ran in UnholyOS on VMware
Workstation 17.6.4 build 24832109. The offline guest used four vCPUs,
4 GiB, kernel FNV64 `5E4F2A7A1BD5976A`, SSE2 and Q8 KV. Both chats
used the shipped Elijah weights `9BA5E0CB0028ADC6`, tokenizer
`438C6D9DA6454555`, temperature zero and an 80-token limit.

| Set | Elijah alone | Apostate with local features |
| --- | ---: | ---: |
| [New runtime turns](../tests/runtime.tsv) | [0/25](evidence/VMware/Runtime/APIRAW.DD) | [25/25](evidence/VMware/Runtime/APICHAT.DD) |
| Earlier mixed questions | 0/75 | 35/75 |
| Earlier related questions | 0/25 | 5/25 |

The new set was committed before implementing the lessons. It covers
the supported calls and follow-ups. Four additional passes on the
mixed sets came from allocation, ownership, one literal dollar and
`Sleep`. The [related run](evidence/VMware/Runtime/GUIDED.DD) gained one
pass for explaining a zero inside a string. The model-only replies
matched the earlier mixed and related runs. The installed manual check
still verified 15 replies, 12 links and three excerpts. The 25 comparison
answers were identical. The [context transcript](evidence/VMware/Runtime/APICTX.DD)
shows a follow-up, a reset and a change of subject.

A verifier checked all 25 declaration links against files copied
from the guest. Moving a FileRead link one line down failed that check.
The listing verifier rejected a transcript with the buffer release
changed. The five unmodified functions then compiled and ran in
a separate disposable boot of the same guest image.

| Listing | Observed result |
| --- | --- |
| `ReadFirst` | Read 255 and 0 as bytes. Returned -1 for empty and missing files. The binary fixture had three bytes. |
| `ZeroedByte` | Read 0 from memory returned by CAlloc. |
| `DrawPixel` | Read color 4 from the pixel it drew into the private bitmap. |
| `PrintDollar` | Saved one literal dollar as the DolDoc escape `$$`. |
| `BriefTone` | Returned after 0.099 seconds. A second task ran during the wait. |

The [execution log](evidence/VMware/Runtime/CODE.LOG) includes the
expected missing-file diagnostic. The tone check covered the calls
and task behavior. The guest had no speaker device.

## Physical ThinkPad W541

The [one-command check](Escape.md#thinkpad-one-command-results) recorded
[0/25 with the model alone](evidence/W541/ScriptureSearch/APIRAW.DD)
and [25/25 with local features](evidence/W541/ScriptureSearch/APICHAT.DD).
The host checked all 25 declaration links against the W541's installed
files. The replies matched the VMware versions after accounting for
drive letters and declaration line numbers. The five extracted functions
were byte-for-byte identical to the listings compiled in VMware.
The hardware run displayed those listings as text.

## Repeat the check

Use a [fresh standalone copy](../APOSTATE.md#prepare-a-standalone-copy)
with the bound original pair. Add `tests/APICHECK.HC` and
`tests/COMPARE.HC` and copy `tests/runtime.tsv` as `RUNTIME.TSV`.
Run `ExeFile("APICHECK.HC");` in the folder. Save `APIRAW.DD`,
`APICHAT.DD` and `APICTX.DD`.

In another fresh folder with the standalone sources, run
`ExeFile("APISRC.HC");` from `tests/` to copy the three installed
declaration files. Copy them to the host as `Installed`.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/sources.cpp -o /tmp/sources
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/listings.cpp -o /tmp/listings
/tmp/sources --runtime APICHAT.DD Installed
/tmp/listings --runtime APICHAT.DD Listings
printf '\377\000\007' > Listings/API255.BIN
printf '\000\044\377' > Listings/API0.BIN
: > Listings/APIEMPTY.BIN
cp tests/APIEXE.HC Listings/
```

Put `Listings` on a disposable guest disk. Run `ExeFile("APIEXE.HC");`
from that folder and save the results. The verifier writes only the
reviewed function bodies from the transcript. Keep `APIMISS.BIN`
absent so the test reaches the failed-read path.
