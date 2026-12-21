# Fine-tuning on longer conversations

Elijah drops an entire sample if it exceeds 128 tokens. A short HolyC
function with its tests took [399 tokens](TokenCost.md) in Elijah's text
format. The [new trainer](../learn/LONG.HC) kept the complete listing
and trained on it in UnholyOS. The original [training recipe](Recipe.md)
still uses veriepicc's unchanged trainer.

## Write a conversation

Save plain ASCII text with a tab after each letter or plus sign. Start
a question with `U` and an answer with `A`. A plus sign adds a newline
and the rest of that line to the previous message. A plus and a tab
alone add a newline. An empty line closes a conversation.

```text
U	What does this function return?
+	I64 Twice(I64 x) { return x+x; }
A	It returns twice the number you pass in.
U	And if I pass 4?
A	You get 8.
```

Each conversation must start with a question and end with an answer.
Use printable ASCII, tabs and line breaks. Keep messages under the
8,192-byte cap and conversations at 512 tokens or fewer, including
the role IDs. The file can hold 4,096 conversations and at most 8 MiB.
An invalid turn, duplicate conversation or overlong sample stops the
whole import. Correct the file and try again. No partial batch runs.

The [encoder](../standalone/TURN.HC) inserts IDs 1, 2 and 3 before a
question, before the answer and after the answer. It applies the
original Elijah BPE to each message separately. Printable input cannot
supply those IDs. Chat stops at a role ID. The next prompt includes
the previous end marker once. Literal `System:`, `User:` and `<|end|>`
remain ordinary text in this format.

## Train inside UnholyOS

Start with a fresh [standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
and add `learn/FRAMES.HC`, `learn/RESUME.HC` and `learn/LONG.HC`
beside the other files.
Keep the original BPE. Copy a verified F64 save from the YaRN stage
and your own `TRAIN.TSV` into the folder. In a fresh terminal, change
to the folder and enter one line at a time. This example runs one
update with four draws and four workers.

```c
#include "LONG.HC";
ApFineTune("TRAIN.TSV","elijah_yarn.bin","NEW.BIN",1,4,4,0.003);
BindModel("NEW.BIN","elijah_bpe.bin",TRUE);
```

Check the number of conversations, longest sample and target count.
Wait for `Verified MODEL.AP v2.` before running `ExeFile("OPEN.HC");`.
Use [the pair check](Models.md) for a new run. Version 1 uses the
original Elijah prompt. A raw F64 save has no field for this distinction.
Record the format with the checkpoint and keep the matching tokenizer.

`ApFineTune` starts a new schedule, momentum and random streams.
Use [`ApSegment`](Restart.md) to save and restore them. The trainer
draws with replacement and weights samples equally. As in Elijah, the
loss covers the question as well as the answer. The longest conversation
sets the activation allocation for every worker. Save the log, original
input hashes, settings and final weights. Use new paths for another run.

## VMware checks

On 21 December 2026 the four-vCPU [VMware guest](Baseline.md) ran
`8702b3f6c320604892fdae419dac6356500c2271` with the original BPE and
the short trial's `LONG.BIN`. The following examples are fixtures.
Keep them out of the instruction dataset. The [first instruction
run](Seed.md) uses different examples and the full YaRN weights.

* [Two conversations](evidence/VMware/FRAMES.DD) produced 450 targets.
  Both initial and follow-up prompts matched the training IDs. The
  377-token conversation decoded to the exact 479-byte listing. We
  compared the file to `tests/MULTI.HC` before compiling it in a
  disposable VM. It printed `Reverse passed.` Eight bad inputs failed.
* [One step on the original Q&A](evidence/VMware/LONG.DD) drew two
  examples on two CPUs. It processed 152 targets in 1.01 guest seconds.
  The loss was 7.0068. `MATCH.BIN` matched the original trial's
  `TUNED.BIN` byte for byte.
* Four draws from the two fixtures on four CPUs processed 1,202 targets
  in 3.75 guest seconds. Loss was 6.9640. The largest trainer task heap
  sample after an update was 584,068,576 bytes. That excludes temporary
  peaks within an update. Repeating the run gave identical weights.
  The two losses come from different inputs and say nothing about
  answer quality.
* The writer refused to overwrite its output. The reader rejected a
  changed checksum, a truncated manifest and the wrong weights. The
  paired chat completed all 25 turns in each setting and the checkpoint
  reopened in two child tasks. An earlier chat build failed to compile
  at `continue;`. The working version uses a separate branch for text.
  The version 1 replay still matched all original answers.

| File | SHA-256 |
| --- | --- |
| `LONG.BIN` | `f2c83b5130eba34b66818efc322fabd8e59768a76057eff3d6df1976e80d77ab` |
| `MATCH.BIN` | `7deff1044d307ac5bb74b027e106136f6a7041d18dfa87e5bb609c83ad5aa9ff` |
| `FRAME.BIN` | `ab4db9dbfcd7760c6739d5e6aaa87f75a349789a8e0c8d1f8cbbe55f9d1a65e2` |
| `elijah_bpe.bin` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |

## Repeat the tests

Use the same folder layout with the [short trial](Baseline.md) save
`LONG.BIN`, the original Q&A and four CPUs. Add `tests/DIALOG.TSV`,
`tests/MULTI.HC`, `tests/FRAMETST.HC` and `tests/LONGTEST.HC`.
Run `ExeFile("FRAMETST.HC");`. In a fresh terminal in the same
folder run `ExeFile("LONGTEST.HC");`. Preserve both reports. From
the checkout, set `d` to the copied output folder and use

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --frames "$d/FRAMES.BIN"
cmp tests/MULTI.HC "$d/DECODE.HC"
/tmp/audit --framed "$d/FRAME.BIN" weights/elijah_bpe.bin "$d/HOST.AP"
cmp "$d/HOST.AP" "$d/MODEL.AP"
```

The host reconstructed both conversations and matched every token.
It rejected a truncated token stream. The [W541 instruction test](Seed.md#physical-w541) later ran this
trainer on the new dataset. The one-step weights matched VMware.
