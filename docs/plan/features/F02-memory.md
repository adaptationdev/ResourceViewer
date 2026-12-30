# F02 Memory collector

**Goal:** total, available, cached and swap bytes on three OSes.

**Owns:** `packages/memory/**`

## Steps

1. Linux: `/proc/meminfo` (`MemTotal`, `MemAvailable`, `Cached`, `SwapTotal`, `SwapFree`). Values are KiB.
2. Windows: `GlobalMemoryStatusEx`; set the length field to 64 first. Its page-file fields describe the commit limit, not swap usage. Use `NtQuerySystemInformation` with `SystemPagefileInformation` (no elevation needed); if that fails, report swap as `None` (`swap_total`/`swap_used` are `Option`), never as zero.
3. macOS: `hw.memsize`, `host_statistics64`, `vm.swapusage`. Use the page size reported by the kernel. Write down the formula for "available" and why.
4. Check that no reading has `available > total`; fail `.Malformed` instead.

## Acceptance

- [ ] Windows total and available are within 2% of Task Manager.
- [ ] Linux matches `free -b` in CI within 5%.
- [ ] macOS total equals `sysctl -n hw.memsize` in CI.
- [ ] Decoder tests cover missing keys and overflow.
