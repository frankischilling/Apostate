# Looking up the installed system

At the chat prompt, type `/sources`. The first search builds a list of
manuals, examples and HolyC declarations in memory. Reopen chat after
changing the installation. The index belongs to that session.

Try `Find DocPhto` or `Where is WebCamWindow?`. Select the link to open
the declaration. Try `Show file WebCam.DD` for a guide or
`Where can I see the Carry.HC example?` for source code. The chat prints
commands as text. Type one yourself at the Home prompt when you want to
use it.

[Live help](Live.md) also reads the current processor load and checks
the [camera launcher](Live.md#two-installed-launchers) before giving the
viewer command or telling you how to open its source.

## What the reader uses

* The kernel fingerprint identifies the installed `::/Kernel.BIN.C`.
  The index reads the numbered lines in `::/Compiler/RuntimeHeaders.UCPP`
  and `::/Compiler/Runtime*.inc`. It checks the names against the live
  function table. A matching symbol does not prove an API works.
* The reader searches words in the installed `::/Doc` manuals and
  `::/Demo` HolyC examples. It skips account examples and `Doc/Source`.
  It never indexes Home, personal notes or chat history. It checks for
  the two named camera launchers before suggesting them.
* A filename or exported symbol usually beats a text match. The reader
  also checks the centered titles at the top of installed manuals.
  can suggest a symbol with one missing, extra, exchanged or mistyped
  letter when you ask to find a command, symbol or declaration. A weak or tied search may ask for a command or filename.
  Ordinary model replies can still be wrong.
* The reader checks the camera guide's bytes before giving its commands.
  Those instructions describe UnholyOS. The source for the viewer is
  `::/Doc/WebCam.DD`, lines 5 and 6. Lines 64 to 67 cover PhotoBooth and
  saved photos. The reader accepts a plain BMP filename in Home and
  rejects directory traversal. It never starts a camera or opens a photo
  on the user's behalf.

The current limits are 480 files, 2,048 symbol records, 256 KiB per
expanded source and about 4 MiB of searchable text. The count of skipped
files includes the excluded directories. This index covers a subset of
the installed sources. A generic match gives the file or declaration.
The camera guide has a dedicated command explanation.

## Manual titles and follow-ups

Ask `Where can I read about the file managr?` Apostate can find the
File Manager guide by its title and show the link again when asked.
After getting the link, ask `What does the guide say about edit plain
text file?` to see the matching line from the manual. Select the line
link to read the surrounding instructions.

An excerpt matches consecutive words in one line, including the labels
of any links on that line. Chat displays the words and leaves out link
targets, macros and other unsupported markup. If more than one line
matches, give a longer phrase. If chat leaves the topic or you type
`/reset`, give the source name again. Chat checks the file's bytes against
the index before displaying it. Reopen chat after replacing a source file.

On 21 December 2026 Apostate at `42bcab4f07c1635e160ae888f8494b399aeed6da`
ran in UnholyOS on VMware Workstation 17.6.4 with four virtual CPUs,
4 GiB and kernel FNV64 `5E4F2A7A1BD5976A`. It used the original Elijah
weights `9BA5E0CB0028ADC6` and BPE `438C6D9DA6454555` with SSE2 and Q8 KV.
The [guide test](evidence/VMware/Guide/GUIDES.DD) checked 15 replies,
12 links and three exact lines. The [original lookup test](evidence/VMware/Guide/SOURCES.DD)
still passed all 14 replies. The [editor check](evidence/VMware/Guide/EDITOR.LOG)
ran the printed `Ed` command and found the source text in the editor.
The example's `BigCnt` function was absent from that task's function
table. A host check rejected a deliberately misnumbered link.
The first guest compile treated a raw dollar as DolDoc markup. The
tested source uses HolyC's `\d` escape for literal dollars.

All 100 answers without local help matched the [earlier control](ReplyTraining.md#what-the-models-answered).
With local help, the first three sets scored 17/25, 9/25 and 4/25.
The [second set](evidence/VMware/Guide/HELP.DD) gained two turns for
finding the File Manager guide and giving its link again. The
[calculator question](evidence/VMware/Guide/EXTRA.DD) still landed on
the general demo index. The [related set](evidence/VMware/Guide/GUIDED.DD)
stayed at 4/25. The wheel question linked to the correct guide but
needed a follow-up to give the field `ms.pos.z`.

To repeat the new check, add `tests/GUIDETEST.HC` to a fresh standalone
folder and run `ExeFile("GUIDETEST.HC");`. Keep `GUIDES.DD`. For the host
checker, copy `FileMgr.DD`, `Carry.HC` and `RuntimeHeaders.UCPP` from the
test installation. Read `::/Doc/Mouse.DD.Z` with the guest's `FileRead`
and write the expanded bytes to a plain file. Copy it into `Install`
on the host as `Mouse.DD.Z` beside the other three files.

```sh
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/sources.cpp -o /tmp/sources
/tmp/sources --guides GUIDES.DD Install
```

## VMware check on 21 December 2026

Apostate at `610736f6586eff9b159a69a94c02a2aa04ed4a8a` ran with the
[original checkpoint and tokenizer](Workers.md) on the same four-vCPU,
4 GiB IDE guest as [the baseline](Baseline.md). The YaRN job was active
in another VM. The guest reported kernel FNV64 `5E4F2A7A1BD5976A`,
308 indexed files, 1,361 declarations and 23 skipped files. The
[transcript](evidence/VMware/SOURCES.DD) includes 14 replies. The
independent check verified eight file links and three line links.
Changing one line target from 17 to 18 failed the check.

The first run mistook the capitalized word “Find” for a command and
suggested an unrelated manual for a made-up name. The next run still
answered `Find Glormulate` with `the swords of the go`. The current run
asks for a command or filename. The model-only answer to “What is love?”
is still wrong.

We checked both printed photo commands separately in the disposable
guest. These commands write two files. Use them only on an empty test
Home where neither file exists.

```c
CDC *dc=DCNew(16,16);
BMPWrite("~/Booth.BMP",dc,24);
BMPWrite("~/Sight.BMP",dc,24);
DCDel(dc);
DocPhoto;
DocPhoto(,"~/Sight.BMP");
```

Both files occupied 1,078 bytes. `BMPRead` returned a 16 by 16 image for
the first. Both viewer calls returned. This checks execution. We did
not inspect the rendered pixels, follow the links with a mouse or run
music and a camera together.

## Physical W541

The [guide replies](evidence/W541/Guide/GUIDES.DD) at
`42bcab4f07c1635e160ae888f8494b399aeed6da` passed on the W541 with eight
CPUs available, SSE2, Q8 KV and kernel FNV64 `C90195EE2EEC2DB5`. The
model and BPE matched VMware. All 64 test inputs matched before boot and
after the return to Linux. The host checked all 15 replies, 12 links and
three excerpts against the installed files. The compressed mouse guide
matched the VMware copy byte for byte, so its verified text could be
reused for the physical link check.

The [hardware replay](Replay.md#physical-thinkpad-w541) found 309 files
and 1,355 declarations. It skipped 23 files. We checked all 14 replies
and 11 links against the laptop's own files. The drive and line numbers
can differ from VMware. We did not run the camera or music during chat.

## Repeat the check

Copy `tests/SOURCES.HC` alongside the [standalone files](../APOSTATE.md).
In a fresh terminal in that directory run `ExeFile("SOURCES.HC");`.
Save `SOURCES.DD`. Copy the four target files from the same guest disk
into a folder named `Install` on the host. With the VM off, the following
example uses the test disk's 1 MiB partition offset.

```sh
mkdir Install
mcopy -i OS-flat.vmdk@@1M ::/Doc/WebCam.DD ::/Compiler/RuntimeHeaders.UCPP \
  ::/Compiler/RuntimeBMP.inc ::/Demo/Carry.HC Install/
g++ -std=c++20 -O2 -Wall -Wextra -Werror -pedantic tests/sources.cpp -o /tmp/sources
/tmp/sources SOURCES.DD Install
```

The checker expects the installed version of the guide and an English
transcript. It checks the command text and resolves the declaration
line numbers against the copied source. It does not run any command
from the transcript.
