# Remembering a correction

Give Apostate a short fact in your own words. Ask about it later in
the same chat. Try these lines one at a time.

```text
My kite is blue. My scarf is green.
What is my kite?
I meant pale blue.
What was it?
What is my scarf?
```

The first question selects the kite. The correction changes its
colour to pale blue. The scarf stays green. The words “You said”
tell you where the answer came from. No file or manual supplied it.

You can also say `I waited by the pier. Sorry, I meant the ferry.`
Ask `Where did I wait?` The correction keeps the word “by” unless
you supply a new preposition. A new question can change the subject.
Restate the label if the conversation has moved on.

## Limits

* [The chat task](../standalone/FACTS.HC) keeps eight entries in memory.
  A new entry replaces the least recently used one when the list is
  full. The app clears the list on `/reset` and `/quit`. Earlier words
  may still be visible in the terminal.
* Use `My … is …` or a regular past-tense verb with a place. The place
  question has to use the same verb. The reader checks simple endings
  such as “waited” and “moved”. It cannot infer irregular verbs.
* Each entry takes up to 47 characters for the label and 79 for the
  value. Use letters, digits, spaces, hyphens or apostrophes. The
  reader handles at most two sentences in one input. It can decline
  a compound or uncertain statement. The language model still sees
  questions that no local feature handles and can answer incorrectly.

## VMware check

On 21 December 2026 UnholyOS ran
`86e2cef8e5d2e94375805000a4c10db3ac88a516` with four virtual CPUs,
4 GiB and kernel FNV64 `5E4F2A7A1BD5976A`. The [original model and
tokenizer](Replay.md#inputs) had FNV64 IDs `9BA5E0CB0028ADC6` and
`438C6D9DA6454555`. The paired tests used SSE2, Q8 KV, temperature
zero and an 80-token limit.

| Questions | Model alone | Earlier app | With conversation notes | General turns with notes |
| --- | ---: | ---: | ---: | ---: |
| First | [0/25](evidence/VMware/Facts/ALONE.DD) | 15/25 | [17/25](evidence/VMware/Facts/LOCAL.DD) | 2/6 |
| Second | [0/25](evidence/VMware/Facts/RAW.DD) | 5/25 | [7/25](evidence/VMware/Facts/HELP.DD) | 2/6 |
| Third | [0/25](evidence/VMware/Facts/PLAIN.DD) | 4/25 | [4/25](evidence/VMware/Facts/EXTRA.DD) | 0/6 |
| Related topics | [0/25](evidence/VMware/Facts/NEAR.DD) | 4/25 | [4/25](evidence/VMware/Facts/GUIDED.DD) | 0/6 |

We used the failures on the [first three sets](Duration.md) to design
this feature. The app now accepts a corrected location on the first
set and distinguishes two labels on the second. It passed 28/75,
including 6/18 UnholyOS, 3/18 HolyC, 15/21 KJV and 4/18 general
turns. These four new passes measure a local rule on known examples.
The [related topics](Wide.md#check-the-new-wording-separately) still
scored 4/25, all KJV. All 100 model-only replies matched the controls.
The app still struggles with nested objects and arithmetic in prose.

The [first working script](../tests/REMEMBER.HC) exposed a missed
preposition in “I moved to the hill.” The [rerun](evidence/VMware/Facts/FACTS.DD)
handled the statement and its follow-up. The script checked eviction
after 25 insertions, a markup string, an ambiguous value and a failed
two-sentence update. It also confirmed that a reset erased the facts.
The [time calculator](evidence/VMware/Facts/PLAN.DD) passed 500 three-turn
schedules and five boundary checks. These results apply to VMware.

## Repeat the test

Use the [standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
with `tests/REMEMBER.HC` and `tests/PLAN.HC`. At the HolyC prompt run

```c
ExeFile("REMEMBER.HC");
ExeFile("PLAN.HC");
```

Keep `FACTS.DD` and `PLAN.DD`. Check each correction, the second
label and the two questions after reset. For scored runs, bind
the [Elijah pair](Models.md) with the original format. Use
[the three sets](Recall.md#how-to-check-the-answers) and [the related
questions](Wide.md#repeat-the-comparisons) with this revision of the
standalone files. Run `QUEST.HC` and `RELATED.HC`. Keep the four
model-only logs separate from the four local logs.

## Count items across follow-ups

State the number of groups and how many items are in each one. Then
tell Apostate what was added or removed. It shows the arithmetic and
keeps the running total in the current chat.

```text
Four bags hold six marbles each. I give away five. How many remain?
One of those comes back. Now how many?
```

The first answer gives 19. The second uses that total and gives 20.
You can say `I use 2 marbles` or `We add 3 marbles` and ask again.
If you try to remove more than you have, it asks for the amount and
keeps the previous total. A new topic or `/reset` clears the count.
Use one item type, whole numbers up to 9,999 per quantity and explicit
wording such as “of” or “each” for equal groups. Digits or the words
zero through twelve work. The language model receives questions
outside the calculator's grammar.

### VMware check

On 21 December 2026 we used the same UnholyOS image and shipped Elijah
pair as the [earlier chat runs](ScriptureSearch.md#vmware-results).
Both chats used four vCPUs, 4 GiB of RAM, SSE2, Q8 KV, temperature zero
and an 80-token limit. The control was Apostate
`13fbcac4e8807339b00da60962bfc86ae043bd8c`. The [native boundary check](evidence/VMware/Count/COUNT.DD)
passed 144 three-turn counts and ten additional cases. It checked a
zero count, an overdraft, an unrelated topic and reset. An early guest
run faulted on a short clause. The parser now checks the word count
before reading optional words.

Across the three earlier mixed sets and the related set, all 100
model-only replies matched the control. The two assisted arithmetic
replies changed to 37 and 39. After allowing for live CPU load
percentages, the other 98 assisted replies matched. This brings the
mixed score to 37/75, up from 35/75. The related score stayed 5/25.
These are two gains on questions we already knew. The calculator
supplies the answers while the model weights stay the same.

Put `tests/COUNTCHK.HC` in a fresh
[standalone folder](../APOSTATE.md#prepare-a-standalone-copy). Run
`ExeFile("COUNTCHK.HC");` and save `COUNT.DD`. The
[comparison instructions](#repeat-the-test) replay the frozen sets.
The [first set](evidence/VMware/Count/LOCAL.DD) records the two changed
turns. These results are from VMware.
