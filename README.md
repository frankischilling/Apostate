# Apostate for UnholyOS

Apostate is an offline HolyC chat application for UnholyOS. It runs in
its own task on the CPU. The current build uses veriepicc's Elijah 1.5M
and adds a reader for the installed KJV and manuals, HolyC runtime
examples and array exercises, calculators for time budgets and counted
items, short notes and comparisons from facts you give it.

[Prepare a standalone folder](APOSTATE.md#prepare-a-standalone-copy).
If you put it in `C:/Apostate`, start it from the Home prompt with

```c
ExeFile("C:/Apostate/RUN.HC");
```

Try `How do I open booth.bmp?` or `Show John 11:35`. Type `/help` for
controls and `/quit` to leave chat. Hold Esc while chat reads your
question or writes a reply. Read [the user guide](APOSTATE.md)
for follow-ups, editing and tests.

## What works so far

On VMware the [current chat](docs/Conversation.md#count-items-across-follow-ups) passed **37/75**
mixed questions with local features. It passed **25/25** each on
[HolyC runtime calls](docs/RuntimeLessons.md), [comparisons](docs/Ordering.md)
and [KJV phrase searches and ranges](docs/ScriptureSearch.md).
Elijah alone scored **0/75** on the mixed questions and **0/25** on
each focused set. The mixed questions guided development.
The [ThinkPad replay](docs/Escape.md#thinkpad-one-command-results)
matched the focused replies, including the declarations and passages
from its own installation.
The [4 GiB and 8 GiB VMware runs](docs/MemoryProfiles.md) matched the
focused replies and inference traces on the same stock UnholyOS build.

[Wide](docs/Breadth.md) passed **24/75 on both VMware and the ThinkPad
W541** with local help. This run predates conversation notes. It
confirmed the [camera fix](docs/Live.md#two-installed-launchers) on
the laptop. The app now recognizes both shipped copies of the launcher.

Both machines completed a [short native training run](docs/Baseline.md)
and produced identical files. To try the result inside UnholyOS, load
`BIND.HC` and run `BindModel("TUNED.BIN","TRY.BPE");` in the trial
folder. Then run `ExeFile("OPEN.HC");` to start a new chat.

[Full training on VMware](docs/Recipe.md) reproduced Elijah's weights
and tokenizer byte for byte. [Both copies](docs/Replay.md) gave the same
answers on both machines. With four CPUs and a short prompt, the
reproduced model generated 5,687 tokens/s on VMware and 6,662 on the
W541 without printing.

The [first Apostate fine-tune](docs/Seed.md) used 96 new conversations.
In Q8 it scored 0/25 alone and 4/25 with lookup on both machines.
VMware also scored 0/25 in full precision. The short training update
produced identical weights on both systems. We kept Elijah as the default.
[Doubling the training schedule](docs/Recall.md) improved recall of
the examples but gave no gain on the test questions.
[Doubling the conversations](docs/Breadth.md) to 192 also left the
VMware scores unchanged. Wide missed every question on its own,
even on a separate set about the new lessons.
Training on [reply tokens alone](docs/ReplyTraining.md) helped the model
repeat its lessons. [Starting from Elijah's chat weights](docs/ChatStart.md)
improved recall again, but neither checkpoint handled fresh reasoning
questions. [Another 192 lessons](docs/MixedLessons.md) made the model
recall fewer original replies and gave no gain on new questions.
The [balanced sampling trial](docs/BalancedLessons.md) uses the same
384 lessons and gives each of the four skills equal exposure.
The default remains Elijah.
A [short 7M rehearsal](docs/Workspace.md) fit in the 4 GiB guest after
the Terry workspace was reduced. Its model replies still failed the
smoke test. The [SSE2 trainer trial](docs/TrainingSpeed.md) cut two 7M
updates from 117.1 to 35.2 guest seconds through the save. The [15M layout](docs/Sizes.md)
remains an estimate.
The [larger-model memory checks](docs/MemoryProfiles.md#train-the-7m-shape-for-one-long-context-update)
saved 7M checkpoints at 2,048 tokens in both RAM profiles and opened
the same 7M pair in both guests. The [75-turn replay](docs/MemoryProfiles.md#score-the-one-update-checkpoint)
of that one-update checkpoint scored 0/75 model-only and 37/75 with
local features. A [second test](docs/ChoiceProbe.md) checks both answer
orders in full precision and Q8.

* [Roadmap](docs/Roadmap.md) and [current progress](docs/Progress.md)
* [VMware and ThinkPad measurements](docs/Workers.md) and the
  [three-model test](docs/Device2.md)
* [Installed help](docs/Help.md), [HolyC exercises](docs/Exercises.md), [array examples](docs/Tracing.md)
  and [Bible study](docs/Scripture.md)
* [Pause and resume pretraining](docs/PretrainRestart.md),
  [the original fine-tune](docs/SftRestart.md), or
  [conversation training](docs/Restart.md)
* [Instruction data](docs/Instructions.md), [longer conversations](docs/LongSamples.md),
  [token costs](docs/TokenCost.md)
  and [checkpoint tests](docs/Models.md)

## Elijah

This fork builds on [veriepicc/Elijah](https://github.com/veriepicc/Elijah/tree/8fdcf9be524ff8a5139bae72c1f1161e79f909fc).
We kept the [original README](ELIJAH.md), [Chinese README](README.zh-CN.md),
[training commands](TRAINING.md), [TempleOS benchmarks](NATIVE.md),
[source](src/), [weights](weights/), [training data](data/) and
[license](LICENSE). The TempleOS results belong to Elijah. The reports
above cover Apostate on UnholyOS.
