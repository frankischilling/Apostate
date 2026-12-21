# Scripture in standalone chat

For follow-ups and partial phrase matches, see [the earlier test](Passages.md).
The [current search](ScriptureSearch.md) can follow an exact phrase across
verse breaks and keep a short list of matching passages.

On 21 December 2026, VMware ran Apostate at
`6d77abc3a98d53db78c7bea3b568e7af66c61d3c`. The guest read the installed
KJV and printed 41 verses. All 41 matched the source byte for byte.
The [24 scripted replies](evidence/VMware/READ.DD) include public
examples, errors and a model-only answer. These checks exercise the
reader. They do not measure a gain in the model's held-out score.

| System | What ran | Result |
| --- | --- | --- |
| VMware | Four vCPUs, 4 GiB, SSE2, Q8 KV. Same IDE image and boot method as [the baseline](Baseline.md). The training VM was also running. | The independent reader agreed on all 31,102 verses in 1,189 chapters and 66 books. All 24 replies matched the scripted checks. |
| Physical W541 | The compressed Bible matched by SHA-256. | The [next revision](Workers.md) passed all 24 checks and the full index comparison on the W541. |

The model and tokenizer are unchanged. Their SHA-256 values are

```text
2d344cca12b014dac3fe2e46cf35d69b237e87cb5632ea61c44386ccfec61cda  elijah_sft_2048.bin
04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498  elijah_bpe.bin
2461b1592b20ecc4c53b476aef2ed9dd4f2963575cc180d37d044f61cea1df39  Bible.TXT.Z
1e26eba1eb07409b64f460406f380de91b94d92cece17e1598312a131c13fedd  expanded KJV
7b0f1472dfc83fe8eda409172f3f9326105e3a44232eefba2a049422c1215085  VERSES.BIN
f8051fa668e97cfc080ee738ed1a82a0d971c0d8122d226b8f583306c9ef805a  VMware READ.DD
```

## What the guest checked

The first request opens `::/Misc/Bible.TXT.Z`. Apostate checks the expanded
text and the two tables that Terry A. Davis defined in
`Adam/God/GodBible.HC`. The guest supplies the book names and starting
lines through `DefineSub`. We checked the source at TempleOS revision
`c26482bb6ad3f80106d28504ec5db3c6a360732c` and the UnholyOS port in
`Adam/God/GodBible.UCPP` at `453dcafc63dc52bfda847fb5a52345f4bd78c0c4`.
The running VMware image has no verified source commit.

The guest's `BibleLine2Verse(31735)` returned `1 Kings 19:12`. That verse
starts on the same line as the end of verse 11. Exodus 1:2 and 1:3 also
share a line. The reader checks chapter and verse numbers, keeps the
original spelling, punctuation and line breaks, and cuts each quotation
at the next numbered marker or the end of the book. Search folds case
and punctuation in a separate copy. The training Bible omits the numbers.

The second index build in the same boot took 605,040,694 ticks at a
reported 3,208,699,010 Hz. The task heap grew by 17,828,792 bytes before
the export. This is a warm measurement of the reader alone. It excludes
model loading, the export buffer and other tasks.

The first chat test lost its place on reset as intended, then answered
`next` with `the wife of find king be`. The tested version asks which
passage to continue. It rejected John 3:99, reversed ranges and a range
past the last verse. It asked for clarification on a misspelled book and
a phrase found in several books. The unassisted answer to “What is love?”
remained `the word of eth in ti`.

## Run the checks

Follow [the standalone setup](../APOSTATE.md). Copy `tests/READ.HC` and
`tests/VERSES.HC` into that fresh folder. At its HolyC prompt, run each
line after the previous one finishes.

```c
ExeFile("READ.HC");
ExeFile("VERSES.HC");
```

Preserve both output files. On the host, expand the same installed
`Bible.TXT.Z` with the existing UnholyOS `ExpandArchive` tool. The example
assumes that tool is on your path and the three files are in the current
directory. Keep the guest disk offline while copying files from it.

```sh
ExpandArchive Bible.TXT.Z KJV
g++ -std=c++20 -Wall -Wextra -Werror -pedantic -O2 tests/verses.cpp -o /tmp/verses
/tmp/verses KJV VERSES.BIN READ.DD
```

The host reads the verse markers independently. It checks every book,
chapter, number, source line, byte offset, length and text fingerprint.
It then compares the printed passages directly with the expanded text.
A deliberately shortened export failed at Genesis 1:18. Changing one
word in the first quotation failed on turn 1.

## Edit the notes

Each line in `STUDY.TSV` has four tab-separated fields. Enter a passage,
lowercase search terms separated by `|`, a related passage and your
interpretation. Use one chapter per range and plain text without dollar
signs. The reader accepts up to 32 rows and 32 KiB. Restart chat after
editing. Test a direct reference, a topic and the related passage before
keeping the change. A bad reference disables the notes. The index still
works without them.

The notes are original commentary for this project. No Bible file is
bundled. An unknown edition needs a fresh comparison before its byte
fingerprint can be accepted. The [current search](ScriptureSearch.md)
can span up to eight verses. The reader handles a limited set of
abbreviations and follow-ups. Interpretation comes from the study notes.
