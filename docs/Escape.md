# Stop a prompt or reply with Escape

Give the chat window focus and hold Esc. If the model has yet to start
its answer, it clears the model context. Once the answer starts, typing
another question can continue from the words already printed. `/reset`
clears both the model context and the reader's notes about the current chat.

## VMware results

On 21 December 2026 VMware Workstation 17.6.4 ran the standalone app at
`e98cc5a965601d08c682bb98eabf494b0b6e3f39` in UnholyOS with four virtual
CPUs, 4 GiB, and kernel FNV64 `5E4F2A7A1BD5976A`. The guest used SSE2
and HolyQuant Q8 KV with the original F64 weights `9BA5E0CB0028ADC6` and
BPE `438C6D9DA6454555`. The original files' SHA-256 hashes are in the
[replay report](Replay.md#inputs).

The [guest probe](../tests/STOP.HC) held Escape at four positions in the
real reply loop. In the [control build](https://github.com/frankischilling/Apostate/commit/65ec741069abbd47b801ee5302cf987bb47be2ed),
the first stop happened after 13 tokens of the opening prompt. The
[updated build](evidence/VMware/Escape/STOP.DD) stopped at position zero.
It also stopped after two generated tokens at both context lengths and
accepted a follow-up. All four cases left the worker pool idle.

| Escape held during | Prefill | Time from held bit to stop | Through worker shutdown |
| --- | ---: | ---: | ---: |
| Prompt | 0 tokens | 2.90 µs | 12.32 µs |
| Reply | 0 tokens | 5.93 µs | 9.99 µs |
| Prompt | 1,920 tokens | 7.11 µs | 12.65 µs |
| Reply | 1,920 tokens | 5.08 µs | 10.92 µs |

A task on the same CPU set the held bit at the next yield. These
timings cover the reply loop and worker shutdown from that point.
They exclude keyboard delivery, desktop processing and time until
the next poll. The two clock samples both measured 2.936 GHz.

A separate [keyboard run](evidence/VMware/Escape/KEYS.DD) sent Enter
and Escape through the VM's loopback VNC connection. Of seven holds,
two stopped a prompt and four stopped a reply. One arrived after
the reply ended. Chat answered again, reported idle workers and
quit. The startup script supplied the settings. The questions and
Escape events went through the virtual keyboard. The run gives no
keyboard-to-screen timing.

Both child-task launches gave the same greedy answer, then reset and
quit. All 256 terminal bytes still rendered as expected. The four
25-turn sets matched the [earlier chat](Conversation.md#vmware-check)
apart from load times and the live CPU estimates. The host checker
rechecked the Bible quotations and missing references in all four.

## Physical ThinkPad W541

The [W541 probe](evidence/W541/Escape/STOP.DD) ran the same source
revision and model pair from `C:/APESC` on 21 December 2026. It used
four CPUs, SSE2, Q8 KV and kernel FNV64 `C90195EE2EEC2DB5`. The 61
staged inputs matched when read back in Linux. The four stop positions,
token counts and printed follow-up matched VMware.

| Escape held during | Prefill | Time from held bit to stop | Through worker shutdown |
| --- | ---: | ---: | ---: |
| Prompt | 0 tokens | 2.84 µs | 5.75 µs |
| Reply | 0 tokens | 3.56 µs | 6.68 µs |
| Prompt | 1,920 tokens | 4.63 µs | 7.93 µs |
| Reply | 1,920 tokens | 3.54 µs | 7.45 µs |

The two samples both measured 2.494 GHz. Like the VMware probe, this
starts timing when a task sets the held bit. The W541 saved only
`STOP.DD` on this boot. We still need the desktop and conversation tests.

## Repeat on VMware or the W541

Copy `tests/STOP.HC` into a fresh [standalone folder](../APOSTATE.md#prepare-a-standalone-copy)
with the shipped weights and tokenizer. Use a disposable VMware guest
or the W541's dedicated test folder. Use at least four CPUs. From the
HolyC prompt inside the folder run

```c
ExeFile("STOP.HC");
```

Keep `STOP.DD`. Check the model and kernel IDs, both clock samples,
four stop positions and the follow-up. The script temporarily sets
the Escape bit. Leave the test task in focus and keep the keyboard
idle until it finishes. Use a fresh task for chat.

Run `ExeFile("RUN.HC");` and set `/cpus 4` and `/len 512`. Ask a
question, then hold Esc while it answers. Ordinary replies can finish
before you press the key, so repeat with a longer answer if needed.
Ask another question, check `/cpus` for `Workers stopped.`, then use
`/reset`, `/quit` and `RUN.HC` again. On the W541, leave a song playing
and the bordered webcam viewer open during a separate run. Switch to
an editor and type while Apostate answers. Record where input, audio or
video paused and whether it recovered. Keep that observation with the
hardware results.

The VMware guest lacks the W541's camera and audio devices. The live
hardware check below used the laptop's built-in devices.

## Typing, music and video

During the [guide test on the W541](Help.md#physical-w541), the user
opened Apostate, the bordered webcam viewer and a song. They reported
smooth sound and video while Apostate ran. The saved hardware report
covers the guide check. We did not collect a typing measurement or a
chat transcript during the media check.

### Run the checks with one command

Use a fresh standalone folder with the original Elijah files and a
[bound copy of the same pair](Models.md). Add `CHECKPC.HC`, `PCTEST.HC`,
`DESKTOP.HC`, `ORDERCHK.HC`, `COMPARE.HC`, `GUIDETEST.HC`,
`APICHECK.HC` and `SPANCHK.HC` from `tests/`. Copy `tests/ordering.tsv`
as `ORDERING.TSV`, `tests/runtime.tsv` as `RUNTIME.TSV` and
`tests/scripture-search.tsv` as `SEARCH.TSV`. With the files
at `C:/APCHECK`, leave the song and viewer open and enter this at Home.

```c
ExeFile("C:/APCHECK/CHECKPC.HC");
```

The guide, comparison, runtime and Scripture checks run first. Press Enter once when
prompted and watch the picture and listen to the song. The probe
runs 48 story prompts in another chat task. It saves `DESKTOP.DD`
after the workers stop and records your response in `PC.DD`. The
entry interval includes your reaction time.

The [four-vCPU VMware rehearsal](evidence/VMware/ScriptureSearch/PC.LOG)
used the original Elijah pair and a synthetic Enter. The guide test
checked 15 replies, 12 links and three excerpts. The Scripture,
comparison and runtime answers matched their separate runs. The
desktop probe accepted Enter with chat open, completed all 48 prompts,
generated 24,229 tokens and reported that the workers stopped. The W541
results are below.

## ThinkPad one-command results

The W541 ran the kit at `26f582bf9e3bc67702045e10d6f4e24241141345`
from `C:/APSC26F`. Its source tree matches the merged Apostate
revision `470d73ae2e56bfd14dc73199da082f5cffc90f94`. The installed
kernel reported FNV64 `C90195EE2EEC2DB5`. The bound Elijah weights
and BPE reported `9BA5E0CB0028ADC6` and `438C6D9DA6454555`.
Linux read back all 57 input files and collected 13 reports.

The [guide run](evidence/W541/ScriptureSearch/GUIDES.DD) passed 15 replies,
12 links and three excerpts against the installed files. All 25
[comparison replies](evidence/W541/ScriptureSearch/ORDCHAT.DD) matched the
VMware run. The [runtime](RuntimeLessons.md#physical-thinkpad-w541) and
[Scripture](ScriptureSearch.md#physical-thinkpad-w541) reports also passed.

The [desktop report](evidence/W541/ScriptureSearch/DESKTOP.DD) records
48 of 48 story prompts, 22,092 generated tokens on four of the eight
logical CPUs and a stopped worker pool. The [keypress report](evidence/W541/ScriptureSearch/PC.DD)
recorded Enter after 8.360 seconds, by which point chat had closed.
The interval includes the operator's reaction time. Typing under load
remains unverified in this run. The media check depends on what the
operator saw and heard.

The [later VMware probe](MemoryProfiles.md#standalone-chat) kept the
chat busy for a delayed Enter. It tracks numbered prompts even after
older terminal text scrolls out of the saved report.
