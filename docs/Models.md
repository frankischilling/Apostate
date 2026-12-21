# Test a trained checkpoint

Keep the original model in `weights/`. Give each training run its own
[standalone folder](../APOSTATE.md#prepare-a-standalone-copy). These
instructions cover the original 1,509,696-parameter F64 file and the
9,232-byte Elijah BPE. Other formats need a new version.

## Identify the files

After training, copy the weights and their tokenizer off the powered-down
test disk. For the short trial, use `TUNED.BIN` and `TRY.BPE`. From the
repository root, with those files in the current directory, run

```sh
g++ -std=c++20 -O3 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
mkdir candidate &&
cp TUNED.BIN candidate/MODEL.BIN &&
cp TRY.BPE candidate/MODEL.BPE &&
/tmp/audit --manifest candidate/MODEL.BIN candidate/MODEL.BPE candidate/MODEL.AP &&
sha256sum candidate/MODEL.*
```

For a full run use its own `elijah_sft_2048.bin` and `elijah_bpe.bin`
in place of the two trial files. Record the source commit, training log
and SHA-256 values. Keep the three output files together. The checker
requires the original BPE bytes, validates the seven model header fields
and rejects non-finite weights. It refuses to overwrite a manifest.

`MODEL.AP` consists of 32 bytes. The first seven bytes spell `AP15F64`
and byte eight is version 1. Three little-endian U64 fields follow, in
order. They hold the FNV64 of the entire checkpoint, the FNV64 of the
BPE and the context length 2,048. FNV64 catches accidental mix-ups. Use
files from a trusted training run. The manifest cannot establish their
origin or recover missing optimizer state.

## Open and benchmark the candidate

Copy the three files into the standalone folder. At the UnholyOS prompt
in that directory, use

```c
ExeFile("OPEN.HC");
```

Chat opens in another task with up to four CPUs. `/cpus` reports the
limit. `RUN.HC` still opens the shipped checkpoint with its usual defaults.
A missing or mismatched candidate stops the loader. It never silently
opens the original instead.

To compare on both systems, add `tests/PAIRTEST.HC`, `tests/COMPARE.HC`
and `tests/heldout.tsv` as `HELDOUT.TSV`. In a fresh terminal, change
to that folder and run `ExeFile("PAIRTEST.HC");`. Use four or more CPUs.
Keep `CAND.DD`, `ALONE.DD` and `LOCAL.DD`. Run the [worker report](Workers.md)
on `CAND.DD` and follow [the paired test](Paired.md) for the two chat
reports. The benchmark includes a read of the model and BPE after the
manifest check. The files may already be cached.

## VMware trial on 21 December 2026

The [four-vCPU guest](Baseline.md) ran
`873736863e5f3c0d5e2755fc3704e7ea8fed4863` while another guest trained.
We used the earlier three-update trial, with checkpoint SHA-256
`7deff1044d307ac5bb74b027e106136f6a7041d18dfa87e5bb609c83ad5aa9ff`,
tokenizer `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498`
and manifest `d5b343dd701a00f88ca57f7da75a7935c7462fc1edef48161aa826d6ef4c33b4`.
The guest used SSE2 and Q8 projections and KV. The [benchmark](evidence/VMware/Pair/CAND.DD)
gave 0.804 ms to the first sample and 7,942 tokens/s for the short prompt.
With 1,920 prefill tokens it took 436.685 ms and generated 3,108 tokens/s.
Printing was off. The task heap grew by 5,651,664 bytes at setup. We did
not measure peak memory here.

The [loader test](evidence/VMware/Pair/SELECT.DD) rejected a different
version, a 31-byte manifest, a changed merge byte and the shipped model
in place of the trial weights. Two earlier attempts to play the frozen
questions stalled during chat. A terminal trace stopped partway into the
first reply. After escaping control and high bytes, both sets of 25 turns
finished. The trial still produced nonsense. All 25 answers from the
shipped weights matched the earlier control with local features off.

A sweep of all byte values originally stopped printing at the dollar
sign. Chat now doubles that byte for DolDoc, preserves tabs and newlines
and displays other nonprinting or high bytes as `\xHH`. The [byte
sweep](evidence/VMware/Pair/BYTES.DD), [first window](evidence/VMware/Pair/WINDOW.DD)
and [second window](evidence/VMware/Pair/REOPEN.DD) passed after the fix.
Each task answered, stopped the workers, reset and quit. We launched
chat twice. Both terminal tasks remained open at the HolyC prompt.

To repeat the terminal checks, add `tests/BYTES.HC` and `tests/WINDOW.HC`
to the candidate folder. Use a disposable guest. Run
`ExeFile("WINDOW.HC");` and `ExeFile("BYTES.HC");` there. Check the
saved output on the host with

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/terminal.cpp -o /tmp/terminal
d=docs/evidence/VMware/Pair
/tmp/terminal "$d/BYTES.DD" "$d/WINDOW.DD" "$d/REOPEN.DD"
```

## Physical W541

The W541 produced the same trial checkpoint and BPE in the
[original run](Baseline.md). The new launcher, pairing checks and replay
still need a hardware run. This trial does not qualify a model for use.
