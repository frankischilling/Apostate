# Fine-tune on the replies

The Wide trainer asks the model to predict every token in a conversation.
This experiment scores the answer text and its end marker. The model still
reads each question in full. The same 192 conversations give each example
the same weight as before. The loss averages only the answer positions
within that example.

## Training in UnholyOS

On 21 December 2026 VMware Workstation 17.6.4 ran the [experiment
patch](../learn/experiments/reply-only.patch) on source revision
`e98cc5a965601d08c682bb98eabf494b0b6e3f39`. The guest had 15 virtual CPUs
and 4 GiB. It used the original BPE, full YaRN weights, 1,509,696 F64
parameters, Terry optimizer, batch size 15 and the same schedule and 15
random streams as [Wide](Breadth.md#training-on-vmware). The training
disk held the 192 lessons and original inputs. We added the evaluation
questions to a different disk after training.

| Checkpoint | Updates | Scored targets | Guest training seconds | Sampled trainer heap |
| --- | ---: | ---: | ---: | ---: |
| Wide | 192 | 222,285 | 469.13 | 877,697,752 bytes |
| [Reply-only](evidence/VMware/Reply/TRAIN.LOG) | 192 | 137,015 | 473.64 | 877,706,800 bytes |

Both runs drew the same samples. The reply-only run still processed all
222,285 positions through the model. It saved after 96 updates with 67,901
scored targets and resumed from the saved weights, momentum and random
streams. Its first batch loss was 6.0351, and its last was 0.0754. Wide
scored the question tokens too, so the two values describe different
objectives. The checkpoint sizes were 12,077,624 bytes for the weights
and the same for momentum. The heap reading excludes other tasks and
can miss brief peaks.

The first compile failed because the patch used `continue`, which the
guest compiler rejected. The corrected patch uses `if` and `else` to zero
the derivatives at unscored positions. The host replayed all the sample
draws and checked both checkpoints. It rejected an original Wide state
record when asked to verify a reply-only run.

| File | SHA-256 |
| --- | --- |
| `AMID.BIN` | `f5ec2413a316044a487bd4ea0dfbee57b9e7aa60fbc02a550cdbd75ea4b486a2` |
| `ANSWER.BIN` or `MODEL.BIN` | `10740de58035f4b03e55ecf4e30c492176d1b1fb4a157d4ab3c30870b62a0b6e` |
| `MODEL.BPE` | `04aca4b4e50b54df0482d11ad26e4ed6ba13b386f88b8bd731cf228167741498` |
| `MODEL.AP` | `5b9efa37dee8d5d87cd9849eafed06474627467d8f071f239e363e1663820fa1` |

## What the models answered

The evaluation used the same standalone source revision, four VMware
CPUs, 4 GiB, SSE2 and Q8 KV. The kernel ID was `5E4F2A7A1BD5976A`.
All three pairs used `438C6D9DA6454555` for the BPE and answered at
temperature zero with an 80-token limit.

| Full-precision weight ID | Model alone | Local help | Related questions alone / local | Fresh reasoning alone |
| --- | ---: | ---: | ---: | ---: |
| [Elijah `9BA5E0CB0028ADC6`](evidence/VMware/Reply/Elijah/) | 0/75 | 28/75 | 0/25 / 4/25 | [0/25](evidence/VMware/Reply/Elijah/REASON.DD) |
| [Wide `CC683F940849ABD1`](evidence/VMware/Reply/Wide/) | 0/75 | 28/75 | 0/25 / 4/25 | [0/25](evidence/VMware/Reply/Wide/REASON.DD) |
| [Reply-only `C982B0B1B1836108`](evidence/VMware/Reply/Answer/) | 0/75 | 28/75 | 0/25 / 4/25 | [0/25](evidence/VMware/Reply/Answer/REASON.DD) |

With local help, all three scored 6/18 on UnholyOS, 3/18 on HolyC,
15/21 on KJV and 4/18 on general questions. All four passes on the
related set came from the KJV reader. The host checked the quoted verses
and missing references. The reply-only model confused the letter
schedule with an invented HolyC command and did not carry a change of
location from one turn to the next.

We froze [the reasoning file](../tests/reason.tsv) before obtaining any
replies. Its 25 turns cover deduction, explanations, writing a note
and applying a correction. The questions and rubrics are original
contributions to Apostate under the [Unlicense](../LICENSE). None of the
prompts exactly match the lessons or the earlier sets after normalization.
The reasoning test ran with local features off.

Given the right preceding tokens, the [reply-only checkpoint](evidence/VMware/Reply/Answer/RECALL.DD)
repeated 170 of 259 training replies in Q8 with penalty 1.12. [Wide](evidence/VMware/Reply/Wide/RECALL.DD)
repeated 97. The better recall did not carry over to new questions, so
Elijah remains the default. We ran this candidate only in VMware.
The [next run](ChatStart.md) kept the recipe and changed the starting
weights to Elijah's chat checkpoint.

| Model | Short first sample | Short tokens/s | Long first sample | Long tokens/s |
| --- | ---: | ---: | ---: | ---: |
| [Elijah](evidence/VMware/Reply/Elijah/TIME.DD) | 0.764 ms | 9,664 | 302.168 ms | 4,356 |
| [Wide](evidence/VMware/Reply/Wide/TIME.DD) | 0.633 ms | 6,876 | 293.289 ms | 4,995 |
| [Reply-only](evidence/VMware/Reply/Answer/TIME.DD) | 0.615 ms | 7,705 | 295.846 ms | 4,015 |

The long test starts with 1,920 prefill tokens. The rates cover 50 tokens
without printing. All three grew the task heap by 5,651,664 bytes at
setup. In fixed test order with different token traces, these times do
not establish a speed gain or measure desktop responsiveness.

## Repeat the experiment

Make a disposable source copy. From its root apply the experiment patch
before you flatten the HolyC files for the guest. Keep the original
checkout for the control.

```sh
patch -p1 < learn/experiments/reply-only.patch
```

Follow [the Wide disk setup](Wide.md#prepare-the-training-disk) for the
dataset, YaRN checkpoint and BPE. Copy the patched `TRAINMOD.HC`, `LONG.HC`
and `RESUME.HC` to that disk with the other trainer files. At the HolyC
prompt enter

```c
ExeFile("LONG.HC");
ApSegment("AMID",96,192,15,15,0.003,NULL,"WIDE.TSV");
ApSegment("ANSWER",192,192,15,15,0.003,"AMID","WIDE.TSV");
```

The restart record uses a different version from Wide. Keep both sets
of `.BIN`, `.MOM` and `.RST` files with `WIDE.TSV`. Copy them out to
`run` and verify them from the regular checkout.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/audit.cpp -o /tmp/audit
/tmp/audit --reply run/WIDE.TSV run
```

Bind `ANSWER.BIN` with `BindModel("ANSWER.BIN","elijah_bpe.bin",TRUE);`
in a fresh standalone folder. Follow [the paired tests](Recall.md#how-to-check-the-answers)
and [the related test](Wide.md#repeat-the-comparisons). Add `tests/REASON.HC`
and `tests/reason.tsv` as `REASON.TSV`. Run `ExeFile("REASON.HC");` and
read `REASON.DD` against the rubric. Add `tests/CLOCK.HC` and `tests/SPEED.HC`
and run `ExeFile("SPEED.HC");` for `TIME.DD`. Run `tests/MORECALL.HC`
with the combined training file for recall. Keep the evaluation files
on the test disk.
