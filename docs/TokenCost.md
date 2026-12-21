# What fits in the original tokenizer

On 21 December 2026 the four-vCPU [VMware guest](Baseline.md) ran
`1351f4d5adf343ae42aa2cbff4480a064ba0b2fd`. It used the original
[Elijah BPE](Workers.md) and the installed kernel with FNV64
`5E4F2A7A1BD5976A`. This test needs no checkpoint. Training stayed
unchanged. The physical W541 has yet to run it.

| Isolated string | Distinct inputs | Split across tokens | Mean tokens | Longest |
| --- | ---: | ---: | ---: | ---: |
| Installed function name | 1,359 | 1,352 | 7.55 | 19 |
| Installed path | 308 | 308 | 19.93 | 31 |
| Operator | 34 | 21 | 1.68 | 3 |

The [source reader](Help.md) found 1,361 declarations. We counted each
spelling once. Only six single-letter names and `Adam` fit in one token.
`Print` took four, `MAlloc` five and `DocPhoto` seven. Every multicharacter
operator in the test split into its individual bytes. The paths covered
105 documents, 183 examples and 20 compiler files. Drive letters and
compression extensions count. Surrounding text can change the merges.

## What breaks in a training example

The [multiline exercise](../tests/MULTI.HC) reverses bytes in place.
The original Q&A wrapper brings it to 556 bytes and 399 tokens. The
[guest](evidence/VMware/TOKENS.DD) decoded every byte correctly.
`ElijahSft` accepts at most 128 tokens per example. It would discard
this entire pair before the first update. The longest of the original
337 pairs uses 108 tokens, so none of those pairs hit this limit.

One synthetic answer contained a literal `<|end|>` and lines beginning
with `User:` and `System:`. The original `ParseQA` counted two samples.
`ElijahStopPrefix` recognized all three pieces of text as delimiters.
A longer context alone cannot protect the code in an answer. Test a
format that keeps message boundaries separate from the bytes of the
message before training on longer listings.

The first version of the exercise used a U8 temporary. The guest warned
that it was using a 64-bit register. With an I64 temporary the warning
disappeared and the sample grew from 398 to 399 tokens. The second run
printed `Reverse passed.` after the odd, empty and even length checks.
We ran the fixed source explicitly in the disposable guest. Chat does
not execute a decoded sample.

## Reproduce the measurement

Copy `tests/TOKENS.HC` and `tests/MULTI.HC` into a fresh
[standalone folder](../APOSTATE.md) with the trainer and original BPE.
Run these two commands at the UnholyOS prompt in that folder.

```c
ExeFile("TOKENS.HC");
ExeFile("MULTI.HC");
```

Keep `TOKENS.DD` and `COST.TSV` together. Each [cost row](evidence/VMware/COST.TSV)
records the group, token count, FNV64 of the little-endian I32 token IDs
and input string. From the repository root, check the archived run with

```sh
g++ -std=c++20 -O3 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --tokens docs/evidence/VMware/COST.TSV docs/evidence/VMware/TOKENS.DD
```

The host replays each merge, decodes the IDs and compares each count
and fingerprint. It checks the complete file against the guest log and
rebuilds the multiline sample. Changing `Print` to `print` in a copy
failed the encoding check. These measurements show where the current
vocabulary spends space. A replacement still needs a controlled quality
and speed comparison.
