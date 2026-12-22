# Apostate for UnholyOS

This standalone build runs veriepicc's original Elijah 1.5M locally. It
streams answers and keeps the current conversation in memory. For Bible
references it reads the installed KJV. The model still gives unreliable
answers on its own. Check technical advice against the installed manuals.

## Start chat

At the Home prompt, enter

```c
ExeFile("C:/Apostate/RUN.HC");
```

Use the drive and folder where you put the files. A second task opens.
Type your question at `You>`. Hold Esc in the chat window to stop Apostate.
If you stop it while it reads the prompt, the model clears its context.
If you stop it during a reply, you can ask about the part it printed.
Use `/reset` to forget the conversation, `/help` for controls and `/quit` to
return to HolyC. The app prints answers as text. It never runs the code it
generates.

To use weights from a new training run, prepare the pair with
[`BindModel` in HolyC](docs/Models.md#prepare-a-pair-inside-unholyos).
Keep the candidate files in their own standalone folder. Start that copy
with `OPEN.HC` and check the checkpoint ID in the banner. A candidate
starts with up to four CPUs. To try training on 192 conversations,
follow the [extended lesson guide](docs/Wide.md). It includes the
commands to save and resume halfway through.

## Correct something you told chat

Try `My kite is blue. My scarf is green.` Ask `What is my kite?` and
then say `I meant pale blue.` The scarf stays green. Apostate keeps
up to eight [short facts](docs/Conversation.md) in this task. It
forgets them when you use `/reset` or `/quit`. The terminal may still
show the earlier text.

## Compare things you name

Try `A train is faster than a bicycle. A bicycle is faster than walking.`
Follow up with `Which is slowest?` Say `Actually, walking is faster than
the bicycle. Which is slowest?` to revise a comparison. The same
feature handles weight, height, arrival, finishing and compass
directions. Include the comparisons Apostate needs to answer. Use
`/reset` to clear them. See [examples and limits](docs/Ordering.md).

## Leave CPUs free

Type `/cpus` to check the current limit and how many CPUs the last model
reply used. A zero means the model has yet to answer. Try `/cpus 4` on
the W541. It gave the fastest first sample in [the worker tests](docs/Workers.md).
The count includes chat itself. Use `/cpus all` to use all available CPUs
up to 16. This is the default for the shipped model. The workers stop between model replies.

A different CPU count can change the words you get. Changing the limit
clears the model's memory but keeps your current passage, code exercise
and other local context. Use `/reset` to clear those too.

## Find a command or example

Try `/sources` to see which kernel and files the reader found. Ask
`Where is WebCamWindow?` or `How do I open Booth.BMP?`. Select a link
to inspect the installed source. [The source guide](docs/Help.md)
covers spelling suggestions and limits. If the viewer file differs from
both [known launchers](docs/Live.md#two-installed-launchers), chat warns
you and links to the installed guide when available.

Ask `Where can I read about the file manager?` and then `Show the guide
again.` Try `What does it say about edit plain text file?` to read a line
from that guide. The link opens the matching line. If you change topics
or use `/reset`, give the guide name again.

Try `CPU usage now` and then `Refresh it` for per-processor readings.
`How many cores are online?` gives the logical processor count. Read
[the live help guide](docs/Live.md) for the difference between a recent
load estimate and a two-second CPU test.

## Try a HolyC exercise

Ask “How do I read the first byte of a file in HolyC?” or “Which
allocator clears the bytes?” You can follow up about ownership,
binary data or what an example does. Apostate checks that the calls
are available in your session and links to the installed declarations
when it finds them. See [the runtime examples](docs/RuntimeLessons.md).

Ask for a function that sums an I64 array. Ask how to handle an empty
array, then change the element type or ask who should free the memory.
Try `Count odd values instead.` Follow up with `{3,-5,2,0}`. The
[worked example](docs/Tracing.md) shows how to check the result.
[The exercise guide](docs/Exercises.md) explains the limits and shows
how to check the printed code in a disposable guest.

## Check a time budget

Give the available time, the number of equal tasks and the length of
each task in whole minutes. Include the break in your question. For
example, try “I have 45 minutes, three 12-minute jobs and a 5-minute
break. Do they fit?” Then ask “What if one job takes twice as long?”

A small HolyC calculator shows the arithmetic. Read back the numbers
it used. It assumes the jobs run one after another. Use `/reset` before
starting an unrelated schedule. Fractional minutes, overlapping work
and jobs of different lengths need more detail.

## Count items

Say “I have three trays of eight screws. I use five. How many are left?”
Follow with “Two of those come back. Now how many?” The calculator
shows both totals and clears its count on a new topic or a reset.
See [more quantity examples](docs/Conversation.md#count-items-across-follow-ups).

## Read the KJV

Try `Jn. 11:35`, `Show Psalm 23`, or `Find KJV "Jesus wept"`. Quote
a phrase that spans verses, or read a range such as `John 3:36-4:2`.
If more than one passage matches, say `first`, `second` or `more matches`.
Ask for the previous verse or the next two verses. Long passages
come eight verses at a time. Type `next` to continue a range. See
[the search examples](docs/ScriptureSearch.md).
Use `Read it again` to repeat the selection. If you remember only
part of a verse, try `Find the words iron sharpeneth iron`. Apostate
warns you when it finds only the end of your phrase. For an exact
sequence of words, use `Find KJV "iron sharpeneth iron"`.
See the [follow-up tests](docs/Passages.md) for examples.

For a topic, try `What does the Bible say about mercy?` and then
`Show the related passage`. The words under a KJV reference come from
the numbered text. The separate **My reading** paragraph comes from
[the study notes](standalone/STUDY.TSV). Only eleven passages have notes.
Use `/reset` to clear both the reading position and the chat history.

See [the KJV test report](docs/Scripture.md) for how to edit the notes,
verify the installed edition and run the same checks on another machine.

## Compare the three models

[The combined test](docs/Device2.md) runs in a separate writable
folder with all three checkpoints. It saves 25 outputs, including
timings, the answers from Twice and two short training saves. In
the test folder enter `ExeFile("DEVICE2.HC");`. Keep the folder
until you have checked the results. The [W541 report](docs/Device2.md#physical-thinkpad-w541)
explains why the app missed the camera launcher on that installation.

[The four-model test](docs/Breadth.md#repeat-the-run) adds the wider
instruction set and 25 questions on its topics. Use a fresh folder
for this test. It creates the model pair before starting the chats.
The [later W541 run](docs/Breadth.md#physical-thinkpad-w541) found
the installed camera launcher on both turns.

## Prepare a standalone copy

The shipped 1.5M model works in [4 GiB and 8 GiB VMware guests](docs/MemoryProfiles.md).
Use the original Elijah pair for these standalone instructions.

Use a fresh folder on a writable FAT32 volume. Put these files side by side.
The relative includes depend on that layout.

```text
src/holyllama.HC
src/core/*
src/inference/*
src/x86/*
src/ui/*
standalone/*.HC
standalone/STUDY.TSV
train/*.HC
weights/*
data/*
LICENSE
```

For VMware, attach a separate data disk. The following commands run from
the checkout in Linux or WSL with mtools and util-linux installed. Pick a
new filename. Keep the VM off while writing the image.

```sh
test ! -e App-flat.vmdk &&
truncate -s 384M App-flat.vmdk &&
echo '2048,,0c,*' | sfdisk -q App-flat.vmdk &&
mformat -i App-flat.vmdk@@1M -F -c 8 -v APOSTATE :: &&
mmd -i App-flat.vmdk@@1M ::/Apostate &&
mcopy -i App-flat.vmdk@@1M src/holyllama.HC src/core/* src/inference/* \
  src/x86/* src/ui/* standalone/*.HC standalone/STUDY.TSV train/*.HC \
  weights/* data/* LICENSE ::/Apostate/
```

Save the following descriptor as `App.vmdk` next to that flat image. Attach
the descriptor as IDE 1:0 on a disposable, hard-drive booted guest. That
slot must be free.

```text
# Disk DescriptorFile
version=1
CID=fffffffe
parentCID=ffffffff
createType="monolithicFlat"
RW 786432 FLAT "App-flat.vmdk" 0
ddb.adapterType = "ide"
ddb.geometry.cylinders = "780"
ddb.geometry.heads = "16"
ddb.geometry.sectors = "63"
```

On the tested D: boot guest, E: was free. Mount the second controller's
master once in that setup. Skip this step on the ThinkPad.

```c
ATAMount('E',BDT_ATA,0x170,0x374,0);
Cd("E:/Apostate");
ExeFile("RUN.HC");
```

To edit the application, work on a separate copy. From its directory
enter `Ed("AP.HC");`. Save your changes and start `RUN.HC` again so a fresh
task compiles them. Leave the originals in `src/`, `train/`, `data/` and
`weights/` intact for comparisons.

## Run the same tests on both machines

Use a fresh terminal. On the W541, enter each line after the previous
command finishes. Substitute `E:/Apostate` for the VMware setup above.

```c
Cd("C:/Apostate");
ExeFile("TEST.HC");
ExeFile("TRIAL.HC");
ExeFile("RUN.HC");
```

1. `TEST.HC` maximizes and clears the test terminal, disables autocomplete
   there and saves the scripted chat and benchmark to `RESULT.DD`. It runs
   the shipped model. Check that context rises on the second prompt and
   returns to zero after reset.
2. `TRIAL.HC` trains the tokenizer, compares it to the shipped one, trains
   one step at 128 tokens, reloads for a step at 2,048 and reloads again
   for one SFT step. It opens the resulting checkpoint, asks a question
   and saves `TRIAL.DD`. Allow at least 40 MiB of free disk space for
   `TRY.BPE`, `BASE.BIN`, `LONG.BIN` and `TUNED.BIN`. Use a fresh copy to
   repeat the trial. Preserve all four outputs and both reports.
3. `RUN.HC` opens ordinary chat with the original weights. The
   [Escape test](docs/Escape.md) checks stopping a prompt or reply,
   asking another question, reset, quit and relaunch. Record what
   happens to typing, music and the webcam during generation. The
   [one-command check](docs/Escape.md#run-the-checks-with-one-command)
   also runs the guide, comparison, runtime and Scripture tests,
   then asks for one Enter.

For the upstream chat control, use `ExeFile("ELTEST.HC");` in a separate
fresh terminal in the same directory. It checks the SIMD ceiling and runs
the original benchmarks. See [the test report](docs/Baseline.md) for the
difference between those timings and the tick counter in `TEST.HC`.

## Compare worker counts and check answers

Use a fresh copy of the standalone folder. Add `DEVICE.HC`, `EVAL.HC`,
`VERSES.HC` and `READ.HC` from `tests/`. Copy `tests/heldout.tsv` into
the folder as `HELDOUT.TSV`. Keep this evaluation file out of the training
folder. At the prompt inside the test folder, run

```c
ExeFile("DEVICE.HC");
```

Wait for the prompt to return. Save `WORKERS.DD`, `READ.DD`, `VERSES.BIN`
and `ELVAL.DD`. The final reminder lists the filenames even if a step
failed. Check that all four exist. [The worker report](docs/Workers.md)
explains how to verify them. The driver uses the shipped checkpoint and
the original model-only evaluation. It does not retrain the model.

## Retrain and resume

To repeat the first Apostate fine-tune, see [the instruction run](docs/Seed.md).
It includes the exact checkpoint, [training text](docs/Instructions.md),
settings and a separate test on four CPUs. Its answers still fail the
model-only test. Keep the original files. The [longer run](docs/Duration.md)
also failed to answer new questions on its own. See [how to repeat
the comparison](docs/Recall.md) with three sets and a clock check.
The [reply-only experiment](docs/ReplyTraining.md) uses the same
192 conversations and starting checkpoint as Wide. Keep its weights
and resume records together in a separate folder.
The [chat-start run](docs/ChatStart.md) uses the shipped Elijah weights
as its starting point and keeps its checkpoints in a separate folder.
The [mixed lesson run](docs/MixedLessons.md) shows how to generate the
384-conversation set, train it and verify both restart records.
The [workspace trial](docs/Workspace.md) reproduces the compact Terry
run and the 7M smoke test in a separate source copy.
The [SSE2 training experiment](docs/TrainingSpeed.md) shows how to
test faster matrix loops in a separate copy of the native trainer.
For an initialized model, the [pretraining restart patch](docs/PretrainRestart.md)
can save consecutive blocks of a pretraining or context-extension schedule.
The [original fine-tuning patch](docs/SftRestart.md) does the same for
Elijah's Q&A stage.

For your own conversations with multiline code, follow the [longer
training guide](docs/LongSamples.md). It uses a separate trainer and
version 2 of the checkpoint manifest. To break a run into shorter
sessions, use [the restart instructions](docs/Restart.md). They explain
which three files to keep and how to check your next update.

The commands below reproduce the original Elijah model.

Use another empty working folder with the same sources, license and
training data. Omit the two shipped files in `weights/`. The full recipe
writes to those names. Follow [Elijah's training instructions](TRAINING.md)
for the exact three commands. See [the full recipe log](docs/Recipe.md)
for all three stages, file checks and the comparison with the shipped files.
In UnholyOS, change to the working folder
and load the trainer with `#include "SFT.HC";`. Use 15 CPUs for stages 1
and 3. Stage 2 requests six. Check the reported worker count. The trainer
silently caps it to the available CPUs and batch size.

After each stage, save its log and archive the output with the matching
`elijah_bpe.bin` before starting the next command. For the third stage,
open a fresh task and load `SFT.HC` again. Each new call resets optimizer
state, random streams and schedule. If a run stops midway, a periodic save
can initialize a new run. Exact continuation requires more state than
Elijah writes. Keep the original run and any restart separate.

For chat with a completed training run, open a fresh terminal in its folder.
Use the measured FNV64 of your saved file as the third argument to
`ApChat`. The default ID matches only the shipped model. Check the SHA-256
and the pairing first. The trial below uses the independently verified
VMware output.

```c
#include "AP.HC";
ApChat("TUNED.BIN","TRY.BPE",0x500B64375E7B15F0);
```

[Roadmap](docs/Roadmap.md) · [Progress](docs/Progress.md) · [Original Elijah README](ELIJAH.md) · [Unlicense](LICENSE)

## Compare a full training run with the shipped model

Use a fresh [candidate folder](docs/Models.md) with both models and
at least four CPUs. Add these files from `tests/` beside the app.

```text
REPLAY.HC PAIRTEST.HC COMPARE.HC WINDOW.HC BYTES.HC
SOURCES.HC CODE.HC PLAN.HC POOL.HC VERSES.HC
heldout.tsv (rename to HELDOUT.TSV)
```

In a new terminal, change to the folder. For example, on the ThinkPad
use

```c
Cd("C:/APFULL");
ExeFile("REPLAY.HC");
```

Let the script finish. It opens two more windows near the end. The
original terminal should say `Found 14 of 14 reports.` Keep that folder
for verification. The script checks for existing outputs before it starts.
The [first comparison](docs/Replay.md) used `C:/APFULL` on the W541.
Use a different folder for a second run.

| Files | What they contain |
| --- | --- |
| `CAND.DD` and `CONTROL.DD` | Candidate and shipped benchmarks with four CPUs |
| `ALONE.DD` and `LOCAL.DD` | Candidate chats without and with local features |
| `ELMODEL.DD` and `ELLOCAL.DD` | Same two chats with the shipped weights |
| `SOURCES.DD`, `CODE.DD`, `PLAN.DD`, `POOL.DD` | Installed help, displayed code, schedules and CPU controls with the shipped weights |
| `VERSES.BIN` and `BYTES.DD` | Installed verse index and terminal byte sweep |
| `WINDOW.DD` and `REOPEN.DD` | Candidate replies in two separate tasks |

The candidate runs first. The count tells you which files were written.
Use the [answer rubric](docs/Paired.md), [timing checks](docs/Workers.md)
and [terminal checks](docs/Models.md) to judge the results. Keep generated
code as text on the ThinkPad. Compile the reviewed exercises only in a
disposable guest.
