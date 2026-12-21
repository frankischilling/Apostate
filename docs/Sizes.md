# Before training a larger model

The first estimate found that two larger designs exceed the original
optimizer buffer. The [compact Terry workspace](Workspace.md) later ran
a short 7M trial in 4 GiB. The 15M design and both long-context training
estimates below still need measurements.

## What the VMware guest measured

On 21 December 2026 the [four-vCPU guest](Baseline.md) ran
`9da8ea29df3fa6736135b36c22b5d63855d2a781` with no weights loaded.
[The test](../tests/SIZES.HC) counted the bytes requested by the
original Elijah trainer through `AllocF64`. It measured the task heap
before and after allocating one model and one worker's activations.
It freed both before trying the other context length.

| Context | Model arrays, bytes | Model heap increase | Worker arrays, bytes | Worker heap increase |
| ---: | ---: | ---: | ---: | ---: |
| 128 | 12,110,336 | 14,914,200 | 22,087,680 | 25,728,744 |
| 2,048 | 12,601,856 | 15,406,744 | 353,402,880 | 410,140,904 |

The first check assumed heap usage would stay within 64 KiB of the
requested sizes. It failed at 128 tokens. The [rerun](evidence/VMware/SIZES.DD)
compared the formula against the actual allocation requests. They agreed
at both lengths. The heap readings include costs outside those requests.
A complete training run needs its own peak measurement.

To repeat the check, add `tests/SIZES.HC` to the standalone folder with
the original trainer. In a fresh terminal there, run `ExeFile("SIZES.HC");`.
Keep `SIZES.DD`. Close that terminal afterward. The test defines a
counting wrapper for the allocator in that task.

## Two possible sizes

These are estimates. All three shapes use a 1,024-token vocabulary,
32-wide heads, two query heads per KV head and a feed-forward width
three times the model width. The last two columns estimate the main
training arrays with the original batch and worker settings.

| Parameters | Layers × width | Q / KV heads | F64 file, bytes | Q8 KV at 2,048 | 128 tokens, 15 workers | 2,048 tokens, 6 workers |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1,509,696 | 7 × 128 | 4 / 2 | 12,077,624 | 2.19 MiB | 0.57 GiB | 2.14 GiB |
| 7,345,472 | 9 × 256 | 8 / 4 | 58,763,832 | 5.63 MiB | 1.79 GiB | 5.17 GiB |
| 15,082,048 | 12 × 320 | 10 / 5 | 120,656,440 | 9.38 MiB | 3.31 GiB | 8.40 GiB |

The file includes seven header words and the tied embedding table
once. The Q8 KV column counts keys, values and scales alone. The
training estimate counts model, momentum, aggregate gradients, each
worker's gradients and activations, RoPE tables and optimizer buffers.
It assumes enough space for the current optimizer offsets. It excludes
the OS, allocator overhead, input files, samples, stacks and temporary
save buffers. Leave room for those or reduce the worker count and
measure again.

## Why the original buffers need attention

In [TerryUpdateMatrixScr](../train/TERRY.HC), the direction starts at
offset `2*n + 3*384*384` in the scratch array. The update follows it.
Both occupy `n` F64 entries. For the widest feed-forward matrix
`n = 3*width*width`. The current trainer and SFT each allocate
1,048,576 F64 entries per layer. The three shapes need 638,976,
1,228,800 and 1,671,168 entries respectively with the existing offsets.
Do not run the larger shapes by editing the width constants alone.

The [workspace test](Workspace.md) derived the allocation from the
matrix sizes and matched the checkpoints after two updates in each
of three 1.51M trainer entry points. Both larger shapes skip the [fused feed-forward path](../src/inference/MODEL.HC)
because twice the hidden width exceeds the vocabulary. The 7M trial
timed this path at zero and 1,920 prefill tokens. Its quality needs
a longer run with separate evaluation.

## ThinkPad W541

No larger checkpoint has run on the W541. These estimates cannot tell
us how quickly it will answer or how well typing, sound and video will
work together. Compare data and lookup at the original size first.
If the results warrant scaling, start with the smaller of the two new
designs and use the same questions and hardware tests before trying
the next one.
