# Live help on VMware

[The next run](Passages.md) checks the same two sets after changes to
Bible search and follow-ups.

The [first comparison](Paired.md) showed a concrete problem. A question
about busy processors opened the declaration for `Busy`. The reader also
mistook an ordinary word in a programming question for a misspelled
command. The [new code](../standalone/LIVE.HC) checks what the person
is asking about before suggesting a declaration.

## Try it

* Ask `What is the CPU load?` to see each online processor. Say
  `Refresh it` for another reading. The number is the desktop's
  recent estimate. Even an idle processor reads at least 1%.
* Ask `How many processors are online?` to check `mp_cnt`. To run
  a separate two-second benchmark, enter `CPURep(TRUE);` at the HolyC
  prompt outside chat. It prints cycles and context switches per CPU.
* Ask `Where is the webacm launcher?` and then `How can I edit it?`.
  The viewer lives at `::/Home/WebCam.HC`. To read it, use
  `Ed("::/Home/WebCam.HC");` at the HolyC prompt. The launcher itself
  starts the camera if you run it. The editor only opens the source.

The reader checks the installed launcher against its expected size and
fingerprint. A changed copy gets a warning. The lookup never enumerates
Home. A new search or `/reset` clears the previous subject. The app
does not have a history of activity outside the conversation.

## Two sets of questions

On 21 December 2026 the four-vCPU VMware guest tested
`76636ff41f966f657fb099b4dcf5f2fb786582e9` with the original
[Elijah 1.5M weights and BPE](Replay.md#inputs). Temperature was
zero and each answer had an 80-token limit. The kernel fingerprint
was `5E4F2A7A1BD5976A`. We used SSE2 and Q8 KV.

| Set | Model alone | Previous local help | New local help | UnholyOS | HolyC | KJV | General |
| --- | --- | --- | --- | ---: | ---: | ---: | ---: |
| [First](../tests/heldout.tsv) | [0/25](evidence/VMware/Live/ALONE.DD) | [4/25](Paired.md) | [10/25](evidence/VMware/Live/LOCAL.DD) | 6/6 | 0/6 | 4/7 | 0/6 |
| [Second](../tests/transfer.tsv) | [0/25](evidence/VMware/Live/RAW.DD) | [2/25](evidence/VMware/Live/BEFORE.DD) | [2/25](evidence/VMware/Live/HELP.DD) | 0/6 | 0/6 | 2/7 | 0/6 |

The skill columns show the latest local results. The first set guided
the change. On its first two rows the reader gave the CPU command and
prompt, then the launcher path and editor command. It asked which file
or program failed on row 3 and acknowledged the missing activity history
on row 4. The same four Bible turns passed. The remaining 15 turns
failed. The code request now gets an admission that the app has no
verified listing. It still earns zero.

We froze the second set at `9ce2c1ef6a26b7bf1a33f0be1f3e0ce5e0d3fce5`
before changing the lookup. We wrote both sets in this project. They
are not an independent evaluation. On the second set only Nehemiah
2:2 and the refusal of Obadiah 1:48 passed. The app found Amos 5:24
and printed the correct text, but failed to explain the difference
between the requested phrase and the KJV wording. We scored that turn
zero. The two changed responses on this set still failed. The six new
passes on the first set give no evidence of a wider gain.

## Checks and limits

[The desktop load check](evidence/VMware/Live/LOAD.DD) read
`100.0*(1.0-cpu_structs[i].idle_factor)`, the calculation in
[WallPaper.UCPP](https://github.com/frankischilling/unholyos/blob/453dcafc63dc52bfda847fb5a52345f4bd78c0c4/Adam/WallPaper.UCPP).
[WinMgr.UCPP](https://github.com/frankischilling/unholyos/blob/453dcafc63dc52bfda847fb5a52345f4bd78c0c4/Adam/WinMgr.UCPP)
limits the idle estimate to 1–99%. Two samples 1.2 seconds apart gave
99% and 1% for CPU 00. [CPURep(TRUE);](evidence/VMware/Live/CPU.DD)
printed four rows of measurements. We read the installed launcher and
verified the editor export. We did not open or edit it on the W541.

The [chat log](evidence/VMware/Live/LIVE.DD) includes a misspelling,
a follow-up, reset and a request for a second reading. The first build
missed “tests” in the plural and sent an ambiguous refresh request to
the model after reset. The rerun recognizes the plural and asks what
to refresh. All 14 installed-source checks and 11 links from [the
earlier test](Help.md) still passed.

The [candidate timing log](evidence/VMware/Live/CAND.DD) reported
18,315,815,158 Hz. The [control](evidence/VMware/Live/CONTROL.DD)
reported 3,343,793,290 Hz in the same session. Discard this timing
comparison. Both sets of 50-token fingerprints matched. The [later W541 run](Device2.md#physical-thinkpad-w541)
reported all eight processors. It rejected the launcher because the
installed file used LF line endings. Both camera turns failed.

## Repeat the checks

Use a fresh [standalone folder](../APOSTATE.md#prepare-a-standalone-copy).
Add `tests/LIVEHELP.HC`, `tests/TRANSFER.HC`, `tests/COMPARE.HC` and
`tests/transfer.tsv` renamed to `TRANSFER.TSV`. In that folder run
`ExeFile("LIVEHELP.HC");` and `ExeFile("TRANSFER.HC");`. To repeat the
first set use [the paired test](Paired.md) in a separate folder.

Use the verified [KJV and verse export](Scripture.md) for the same
installation. From the repository root run

```sh
d=docs/evidence/VMware/Live
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/paired.cpp -o /tmp/paired
/tmp/paired tests/transfer.tsv "$d/RAW.DD" "$d/HELP.DD" KJV VERSES.BIN
/tmp/paired tests/heldout.tsv "$d/ALONE.DD" "$d/LOCAL.DD" KJV VERSES.BIN docs/evidence/VMware/ELVAL.DD
```

The checker validates prompt order, settings, selected passages and
missing references. It rejected transcripts from the wrong set.
Read all replies against the criteria before scoring them.
