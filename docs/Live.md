# Live help in UnholyOS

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

## Two installed launchers

On 21 December 2026 we tested `240c189b568b2c480d8807040cb02a3a9877e945`
in three disposable copies of the four-CPU VMware guest. The hardware
run had exposed a difference in `::/Home/WebCam.HC`. The W541 uses
LF line endings. The original VMware copy uses CRLF. The reader now
checks the size and fingerprint before offering either the viewer
command or the editor link. If it cannot verify the launcher, it
keeps the subject and points to the guide when available.

| Guest file | SHA-256 | Misspelling and follow-up | Music question |
| --- | --- | --- | --- |
| 68 bytes, LF | `85cb788d818e8bcf9571cc0770c51b38f5df7e4a4d7e92c69b5aac1264badd67` | [Two editor commands](evidence/VMware/Launcher/LF/LIVE.DD) | [Viewer command](evidence/VMware/Launcher/LF/SOURCES.DD) |
| 70 bytes, CRLF | `46da6cdc1ca69a774f6c189ef7538a24062cd3ba1e8b0a0320f0fdc25a1371aa` | [Two editor commands](evidence/VMware/Launcher/CR/LIVE.DD) | [Viewer command](evidence/VMware/Launcher/CR/SOURCES.DD) |
| 68 bytes, changed last letter of `WebCamWindow` to `X` | `bb15f399743c6c1f5c4c761abed19743cb3d2c602885d6ed4b5ee316171b137f` | [Two warnings](evidence/VMware/Launcher/Edit/LIVE.DD) | [No viewer command](evidence/VMware/Launcher/Edit/SOURCES.DD) |

To repeat the test, use a fresh disposable guest for each file.
Start with the verified CRLF copy. For the second copy remove the
two carriage returns. For the third change one letter in the LF
copy as shown above. Check each hash. Leave the launcher closed.
Run `ExeFile("LIVEHELP.HC");` and `ExeFile("SOURCES.HC");` with
the original pair. Only the first two copies should pass the
[source check](Help.md#repeat-the-check). The altered file should
produce two warnings, two guide links and no instruction to run it.

With both known files we also repeated the [three sets](Recall.md)
with Twice `922EDDFF0B520255` and BPE `438C6D9DA6454555`. All 75
answers in each mode matched [the VMware comparison](Device2.md#vmware)
apart from live readings and load times. The scores stayed at 0/75
alone and 24/75 with local help. The [LF transcript](evidence/VMware/Launcher/LF/LOCAL.DD)
includes both correct editor commands. The [next W541 test](Breadth.md#physical-thinkpad-w541)
recognized the installed LF launcher on both turns. It printed
`Ed("::/Home/WebCam.HC");` and linked the installed guide. The
test left the camera off.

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
