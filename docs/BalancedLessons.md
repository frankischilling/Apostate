# Balance instruction sampling

The [mixed lesson run](MixedLessons.md) added 192 general conversations.
Its checkpoint recalled 85 of the original 259 replies with Q8 and
penalty 1.12, down from 217 in the earlier chat-start run. The mixture
has 48 conversations each for UnholyOS, HolyC and KJV, and 240 for
general conversation. This comparison asks whether equal exposure to
the four skills improves recall or answers on held-out questions.

Both 1.5M runs start from the shipped Elijah chat weights. They use the
same 384 conversations, BPE, reply-token mask, optimizer and per-worker
random streams. Each runs 192 updates with 15 samples and eight
workers in a 4 GiB VMware guest. The control draws uniformly from all
384 conversations. The balanced run rotates skill by batch slot and
update, then draws within that skill. The rotation assigns each skill
720 of the 2,880 sample slots. Varying which conversations appear also
varies the number of reply tokens in an update.

## First native check

On 22 December 2026 the [stock UnholyOS image](MemoryProfiles.md#repeat-in-windows-vmware)
ran in VMware Workstation 17.6.4 build 24832109 with 4 GiB and eight
vCPUs. The balanced trainer rejected `WIDE.TSV` and rejected a
balanced restart when uniform sampling was selected. With balanced
sampling enabled, update 1 saved 727 reply targets. Resuming through
update 4 saved 2,650 targets and matched the uninterrupted four-update
run byte for byte in the weights, momentum and restart record. Both
runs drew 15 examples per skill across the 60 sample slots. The host
also checked the finite weights and original BPE.

| Matching file | SHA-256 |
| --- | --- |
| Weights | `31d397b8361f85ff15ce593bd33188923fc41d1f0f770433b12e5836aab0eae8` |
| Momentum | `cb30ea8755047d89c1d446e48b28224b2b0106e59e3795d6a79013865685b659` |
| Restart record | `d2a059188e39c2faa0be10f7bd77fba048215018e279d6105030e90037fcaa6f` |

The four-vCPU, 4 GiB evaluation rehearsal used those four-update
weights. It saved all reports. The host verified 225 chat turns and
the checkpoint ID in all 144 conversations, and replayed the recall
records for all 259 replies. The rehearsal checkpoint recalled 0/259
complete replies and scored 0/12 questions in both answer orders on
each inference path.

The full uniform run saved 58,081 reply targets at update 96 and
115,768 at update 192. It drew 343 UnholyOS, 374 HolyC, 355 KJV and
1,808 general conversations across the two segments. The paired
recall and held-out results are pending.

## Train both checkpoints

Make a disposable source copy and apply the patches in this order.

```sh
patch -p1 < learn/experiments/terry-workspace.patch
patch -p1 < learn/experiments/reply-only.patch
patch -p1 < learn/experiments/skill-balance.patch
```

Use the [mixed lesson setup](MixedLessons.md#repeat-the-run) with the
patched 1.5M trainer. Copy `tests/BALFIT.HC`, `learn/WIDE.HC`,
`learn/TRAIN.TSV` and `learn/MORE.TSV` into each fresh training folder.
The driver builds and verifies `WIDE.TSV` and `MIX.TSV` before training.
Run the control in one folder.

```c
ExeFile("BALFIT.HC");
ApMixTrial(FALSE);
```

Run the balanced trial in a second folder.

```c
ExeFile("BALFIT.HC");
ApMixTrial(TRUE);
```

Both save `MID` at update 96 and `FIN` at update 192. Capture the
console as `TRAIN.LOG` with both `Segment draws` lines. Copy it out
with `MIX.TSV`, `WIDE.TSV` and the `.BIN`, `.MOM` and `.RST` files for
both checkpoints. Verify that the two `MIX.TSV` copies match and then
replay the draws and check the restart records from the checkout.

```sh
cmp uniform/MIX.TSV balanced/MIX.TSV
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --mix-compare uniform/MIX.TSV uniform balanced
```

## Compare the answers

Use two fresh [standalone folders](../APOSTATE.md#prepare-a-standalone-copy)
for the 1.5M shape. Place each `FIN.BIN` in its folder as `CAND.BIN`
with the original `elijah_bpe.bin` and the matching `TRAINMOD.HC`.
Use the [mixed and related checks](Wide.md#repeat-the-comparisons),
the three reasoning sets and the [answer-order files](ChoiceProbe.md#repeat-the-check).
Add `tests/BALEVAL.HC`, `learn/FRAMES.HC`, `tests/RECALL.HC`,
`tests/MORECALL.HC` and the verified `WIDE.TSV`. Keep the held-out sets
on the evaluation disk. Run each folder in a fresh task on the same
four-vCPU guest.

```c
ExeFile("BALEVAL.HC");
```

Score the generated answers against the frozen rubrics. Check both
answer orders and audit the recall records with `--recall-wide`. Recall
uses the correct preceding tokens from the original 192 conversations.
The reasoning tests measure answers to new prompts.
