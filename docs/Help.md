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
Only the camera guide has a dedicated command explanation so far.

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
