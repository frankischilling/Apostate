# The first instruction set

[The expanded set](Wide.md) keeps these 96 conversations intact and adds
96 more. Use the original file alone to reproduce Seed or Twice.

[TRAIN.TSV](../learn/TRAIN.TSV) contains 96 conversations written for
Apostate. Each skill has 24 conversations. Of the 128 question and
answer pairs, 32 are follow-ups across 31 conversations. The
[family list](../learn/FAMILIES.TSV) uses conversation numbers starting
at one within each file. A blank line separates conversations.

## Sources and credit

The new questions, explanations, paraphrases and code in this set are
original contributions to Apostate under the [Unlicense](../LICENSE).
The terms column calls these contributions `Apostate`. The source
column names the reference used to check them. No user chat, personal
file, scraped instruction data or third-party manual is part of the set.

| Conversations | What the examples teach | Basis for the answers |
| --- | --- | --- |
| 1–24 | Paths, directory listings, file masks and help topics | Three installed UnholyOS manuals, listed below |
| 25–48 | Small functions, integers, pointers and control flow | [Twelve functions and their checks](../learn/CHECKS.HC) run inside UnholyOS |
| 49–72 | People, events, motives and context | Ruth, Jonah, Daniel and Acts 16 in the installed King James Bible |
| 73–96 | Asking for specifics, correcting a statement, dividing whole quantities and explaining a distinction | Original examples with invented speakers and situations |

The OS questions draw on the work of Terry A. Davis and the UnholyOS
contributors. We read the manuals from the VMware disk with kernel
FNV64 `5E4F2A7A1BD5976A`. The three files matched the
[UnholyOS source revision](https://github.com/frankischilling/unholyos/tree/453dcafc63dc52bfda847fb5a52345f4bd78c0c4/Doc)
byte for byte. An answer about a mask describes its syntax. It makes
no claim that a particular file exists in your directory.

| Installed file | SHA-256 |
| --- | --- |
| `Doc/CmdLineOverview.DD` | `baf5739e6538a94f05b850855bc57f3c191a242ce0cd27edd07087f20bac67eb` |
| `Doc/FileUtils.DD` | `3bfe5d3abb84f1cb4582f5a2590c98ba8169d1e5eca0ac80217200c2c0432b31` |
| `Doc/HelpSystem.DD` | `afad591d11f5b94eeb792b7f8aef481ab6584d2dca67c915537e6ec711942643` |

The Scripture examples paraphrase the installed KJV and cite the
passage. Interpretations begin with “My reading”. The expanded
`::/Misc/Bible.TXT.Z` from Project Gutenberg's KJV, etext 10, had
SHA-256 `1e26eba1eb07409b64f460406f380de91b94d92cece17e1598312a131c13fedd`.
Use the [numbered text](Scripture.md) to check a quotation. The
instruction file contains no copy of the Bible or its front matter.

The starting checkpoint came from [veriepicc's Elijah recipe](Recipe.md).
Its original Bible pretraining already covers the books in the test
set. The split below applies to these new instructions. It cannot
establish that a pretrained model has never seen a passage.

## Check the split

We assigned source and problem families before writing the examples.
The [evaluation](../tests/heldout.tsv) keeps its own families. For
example, training covers scalar arithmetic and pointers. The programming
test includes array traversal and allocation. Training uses different
Bible books from the test. Neither the [public exercises](Roadmap.md)
nor the long-sample fixtures belong in the instruction file.

From the repository root run

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --lessons learn/TRAIN.TSV
sha256sum learn/TRAIN.TSV
```

The checker verifies family ranges, repeated opening questions, normalized
prompts from [three evaluation sets](Duration.md), the twelve complete functions and the token counts using
the original BPE. It caught an evaluation prompt inserted into a test
copy. It cannot spot every paraphrase. Review related questions together
before adding examples. Keep all variants of a problem in the same split.

The training file has 13,349 bytes and SHA-256
`38826dcf3ef72bc33e8f3fc5a5f910cdf60313ef5316f247518518bddc1cf4df`.
Reading each conversation once would give 6,989 prediction targets.
Three conversations exceed 128 tokens. The longest uses 166. The
[longer trainer](LongSamples.md) accepted all 96.

The first guest script raised a compiler exception before it saved a
report. Running `ExeFile("CHECKS.HC");` alone in a disposable UnholyOS
guest passed with a warning about a U8 register. Using a byte of array
storage for that test removed the warning. The [final run](evidence/VMware/CHECKS.DD)
passed all twelve functions and the value checks. Keep execution in
the disposable guest and review new examples before compiling them.
