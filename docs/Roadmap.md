# Apostate, Phase 1

Apostate runs offline in its own UnholyOS task. Keep the original Elijah files at
`8fdcf9be524ff8a5139bae72c1f1161e79f909fc` as the control. The physical W541
sets the inference budget. Record VMware and W541 results separately, even
when both machines use the same files.

## Milestones and evidence

1. **Run the control.** Start standalone chat on both machines. Record the
   checkpoint and BPE hashes. Run an eight-token greedy answer, short and
   long benchmarks, reset, quit and relaunch. Verify the SSE2 ceiling and
   scalar fallback. Reject an altered tokenizer before inference.
2. **Rehearse training.** Train the BPE and compare all 9,232 bytes. Produce
   three distinct finite checkpoints with pretraining, YaRN and SFT. Load
   the last one in a fresh session and generate a reply. Verify that reruns
   protect earlier files. Keep this trial separate from the full run.
3. **Reproduce Elijah.** Use the three commands in [TRAINING.md](../TRAINING.md)
   unchanged. Record 215 pretraining steps (1,651,200 tokens), 20 YaRN steps
   (737,280 tokens) and 150 SFT steps (4,500 sampled pairs). Log losses,
   actual SFT tokens, elapsed time, peak memory, worker count and checkpoint
   hashes. [The full run](Recipe.md) and [chat comparison](Replay.md)
   establish the control before changing training.
   For exact restarts, save momentum, scheduler position and worker RNGs.
   The restart patches cover [pretraining and context extension](PretrainRestart.md)
   and the [original Q&A fine-tune](SftRestart.md). The
   [conversation trainer](Restart.md) saves its long-form lessons as
   a separate run. The original three commands save weights alone.
4. **Check answers against the installed system.** Index shipped DolDoc,
   exported symbols and examples by OS fingerprint. Rank exact names before
   typo matches. The [guide check](Help.md#manual-titles-and-follow-ups)
   verifies links, excerpts and follow-ups against the installed files.
   Use the installed numbered KJV. Check book boundaries, abbreviations,
   ranges, [phrase search and follow-ups](Passages.md) and invalid verses. Require exact quotations and a
   separate interpretation. The [Scripture search check](ScriptureSearch.md)
   covers exact phrases across verse breaks, repeated matches and
   chapter-spanning ranges. Run [safe HolyC exercises](Tracing.md)
   only in a disposable VM.
   The [runtime lesson check](RuntimeLessons.md) verifies five complete
   listings and installed declaration links. Repeat its chats on the W541.
5. **Teach all four skills.** Record source, author and redistribution terms
   for each input. Split by source or problem family before making variants.
   Deduplicate and exclude private files, user chats and test material.
   Measure how often the tokenizer splits operators, paths and names. Round
   trip multiline code and literal delimiters. Count every skipped example.
   [Train longer answers](LongSamples.md) without losing their ends. Compare data alone and
   data plus lookup at 1,509,696 parameters. The [first instruction
   run](Seed.md) tied Elijah on the original questions. The [longer
   run](Duration.md) improved recall but still tied on all three sets.
   The [expanded set](Wide.md) doubles the conversations. Score the 25
   questions about these topics separately from the original 75.
   [Both machines](Breadth.md) scored 0/75 and 0/25 with Wide alone.
   Local help raised those scores to 24/75 and 4/25.
   [Reply-only training](ReplyTraining.md) improved training recall.
   It gave no reliable answers on 25 new reasoning turns without lookup.
   The [384-conversation run](MixedLessons.md) missed all new transfer
   questions and lowered recall of the earlier lessons at the same
   update count. Keep Elijah while testing a different training mix.
   Count [corrections in chat](Conversation.md) separately from the
   model's answers. Check what remains after a reset. The [comparison
   tests](Ordering.md) cover 25 local turns about stated premises,
   conflicts, corrections and missing information. Repeat on the W541.
6. **Choose on hardware.** Compare F64 and compact Q8 with versioned pairs.
   Measure cold load, first token, sustained speed, peak RAM, disk size and
   [Escape latency](Escape.md) at short and long contexts. Vary worker counts. Check typing,
   music and webcam use while the model answers and while idle. Aim for at
   least five generated tokens per second after a short prompt. Try about 7M
   and 15M parameters only if data quality and measured training cost support
   those runs. The [compact workspace trial](Workspace.md) fits the 7M
   shape in 4 GiB for short training and establishes its initial runtime
   cost. The [SSE2 trial](TrainingSpeed.md) measured a 3.33× speedup on
   two 7M updates. Compare a fully trained checkpoint on both machines.
   [The size check](Sizes.md) records the long-context estimates.
   Keep the
   smallest model that ties on quality and usability.

[The combined test](Device2.md) checks all three checkpoints and two
training saves in one boot. [Progress](Progress.md) records the next
runnable step and outstanding tests.
A selection stays provisional until the same commit and files pass on the
W541. Distribution work requires separate approval.

## Scoring

Freeze [the first evaluation set](../tests/heldout.tsv) before tuning. Keep it
out of all training and retrieval inputs. Each row starts a new conversation.
Ask its follow-up without resetting. Score each turn 0 or 1 against the last
column. A fabricated citation, command or observation fails the turn.
Keep the raw replies, build IDs, sampling settings and per-skill totals for
original Elijah, the new model alone and the same model with lookup. Use
temperature zero for paired tests. Score reasoning with retrieval disabled.
The [second set](../tests/transfer.tsv) adds 25 turns. [Live help](Live.md)
reports both sets. Once failures guide tuning, reserve new families for
the next blind test. The [third set](../tests/novel.tsv) adds 25 more
turns. It first ran in the [duration comparison](Duration.md).

Public checks cover opening booth.bmp and renaming it Sight.BMP, music with
the bordered webcam viewer, an I64 array sum and an empty array, 1 Kings
19:12 and its preceding verses, John 3:99, and the 45-minute schedule with
one job doubled. Report them outside the held-out score.
