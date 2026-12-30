# rv.memory

Total, available, cached and swap bytes.

Total and available are required: if either cannot be read, or available is larger than total, `Live.read` fails. Cached and swap are optional: a failed or contradictory source gives `None`, never zero. `swap_total` and `swap_used` are always both present or both `None`. No swap at all is a real zero.

## Sources

| OS | Total | Available | Cached | Swap |
|---|---|---|---|---|
| Linux | `MemTotal` | `MemAvailable` | `Cached` | `SwapTotal`, `SwapTotal - SwapFree` |
| Windows | `GlobalMemoryStatusEx` `ullTotalPhys` | `ullAvailPhys` | `K32GetPerformanceInfo` `SystemCache` | every record of `NtQuerySystemInformation(SystemPageFileInformation)` |
| macOS | `hw.memsize` | formula below | external + purgeable pages | `vm.swapusage` |

"Cached" is what each OS calls its cache, so do not compare it across systems. Part of it also counts as available on all three, so `available + cached` can exceed `total`.

**Linux.** All values come from `/proc/meminfo` in KiB. `Cached` leaves out buffers and slab, so it is smaller than the `buff/cache` column of `free`. A line without its ` kB` unit is a cut line, and the reading is `Malformed`.

**Windows.** The page-file fields of `GlobalMemoryStatusEx` are the commit limit, not swap, and are ignored. The page-file list is counted in pages; the page size comes from `K32GetPerformanceInfo`. If that call fails, both cached and swap are `None`. The list needs no elevation and is not declared in the Windows SDK; its layout comes from the `phnt` headers.

**macOS.** `available = (free - speculative + external + purgeable) * kernel page size`.

- The kernel already adds speculative pages to `free_count`, and it counts them again in `external_page_count`, so they are subtracted once.
- External pages are file-backed and can be dropped or written back. Purgeable pages are marked disposable by their owner.
- Inactive pages are not used. They mix file pages, already counted, with program memory that must be compressed or swapped first.

The page size is the kernel's (`host_page_size`), which can differ from the process page size under Rosetta. The kernel may answer a program that asks too often with a slightly older copy of the counts.

## Tested

The decoders are tested on fixtures that run on every OS. The live reader has run on Windows 11 only. Linux and macOS code has been type-checked and cross-lowered, never executed.
