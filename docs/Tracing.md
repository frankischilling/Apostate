# Try an array by hand

Ask `Count positive entries in an I32 array.` Then type `{8,-1,0,7}`.
The answer should be two. Apostate shows `values[0]` and `values[3]`.
Try `Count zeros instead.` Send the same numbers again to see which
index passes the new test.

You can ask for a sum, a product or a count of positive, negative,
zero, nonzero, odd or even elements. Parity needs an integer type.
The loop takes an element count. Do not pass a byte size by mistake.
An empty input gives zero for sum and count, one for product.

Chat works through the numbers without executing the code. Give it
up to 16 whole numbers in braces, separated by commas. Use values
between -9999 and 9999 that fit the chosen type. A running product
outside ±9,999,999,999 stops the calculation. The printed function
does not have this protection. Check the range before using it.

If you paste two adjacent declarations such as `I32 top=-14 U8 step=6;`,
Apostate shows where the semicolon belongs. It recognizes simple
decimal initializers. It cannot diagnose arbitrary expressions or
check whether a name is already in use.

## VMware results

On 21 December 2026 UnholyOS ran `7a4d17ec27057225d0d9c7fd10d9a394b87078a9`
in the [four-vCPU guest](Baseline.md) with 4 GiB, SSE2 and Q8 KV.
It used the [shipped Elijah 1.5M weights and BPE](Replay.md#inputs).
The two question sets used temperature zero and a limit of 80 tokens.
Both sets guided earlier changes. The scores help us catch regressions.
The [later W541 run](Device2.md#physical-thinkpad-w541) printed the same
listings. Only the disposable guest ran them.

| Set | Model alone | [Earlier reader](Passages.md) | With exercises | OS | HolyC | KJV | General |
| --- | --- | --- | --- | ---: | ---: | ---: | ---: |
| [First](../tests/heldout.tsv) | [0/25](evidence/VMware/Trace/ALONE.DD) | 12/25 | [15/25](evidence/VMware/Trace/LOCAL.DD) | 6/6 | 3/6 | 6/7 | 0/6 |
| [Second](../tests/transfer.tsv) | [0/25](evidence/VMware/Trace/RAW.DD) | 5/25 | [5/25](evidence/VMware/Trace/HELP.DD) | 0/6 | 0/6 | 5/7 | 0/6 |

On the first set the app printed a working function, counted both
negative values in the follow-up and repaired two declarations.
It still missed allocation, ownership and the literal dollar sign.
The second set had the same answers as before. Questions about loops,
a two-number average, `Sleep` and `extern` still failed.

A second disposable boot ran the code from the [exercise chat](evidence/VMware/Trace/TRACE.DD),
the first scored set and the [original exercise chat](evidence/VMware/Trace/CODE.DD).
All [19 checks](evidence/VMware/Trace/CHECKS.DD) passed. Every array test
also tried a null pointer with a zero and a negative count. The negative
counter returned zero for an all-positive array.

| Tests | Inputs | Expected and observed |
| --- | --- | --- |
| 1–2, positive and zero counts | 8, -1, 0, 7 | 2 and 1 |
| 3–4, odd and even counts | 3, -5, 2, 0 | 2 each |
| 5–6, negative counts | -7, 2, -6, 4, 0 and then 3, 0, 2 | 2 and 0 |
| 7–8, U8 sum and product | 250, 8 and then 3, 4, 5 | 258 and 60 |
| 9, scored negative count | -4, 0, -1, 3 | 2 |
| 10–12, declaration repairs | Three pairs of scalar initializers | All six variables kept their values |
| Original seven | [Inputs from the first run](Exercises.md) | All unchanged |

The first implementation failed to compile around `continue`. A local
jump fixed it. The compiler warned `Using 64-bit reg var.` for `step`
in test 10. The value check passed. Reversing the sign comparison
in a copy of the transcript caused the host checker to reject the code.

## Repeat the checks

Use the [passage test layout](Passages.md#repeat-the-test). Add
`tests/CODE.HC` and `tests/TRACEQ.HC`. In a fresh directory run

```c
ExeFile("TRACEQ.HC");
ExeFile("CODE.HC");
ExeFile("SCORE.HC");
ExeFile("TRANSFER.HC");
```

Save the six reports. For the paired checks follow the [passage
instructions](Passages.md#repeat-the-test) with the same verified
KJV and verse export. To repeat the code checks, point `d` below at
your reports or use the archived transcripts.

```sh
d=docs/evidence/VMware/Trace
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/trace.cpp -o /tmp/trace
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/listings.cpp -o /tmp/listings
/tmp/trace "$d/TRACE.DD" "$d/LOCAL.DD" Traces
/tmp/listings "$d/CODE.DD" Cases
```

Review the generated files. Copy `T1.HC` through `T12.HC` and `CASE1.HC`
through `CASE7.HC` into an empty folder in a separate disposable guest.
Change to that folder and run the files in numeric order. Start with
`ExeFile("T1.HC");` and finish with `ExeFile("CASE7.HC");`. Compare each
result with the transcript. Never run an unchecked chat response.
