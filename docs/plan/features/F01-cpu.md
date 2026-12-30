# F01 CPU collector

**Goal:** cumulative busy and total time per logical core on three OSes, plus the CPU model.

**Owns:** `packages/cpu/**`

## Steps

1. Linux: parse the `cpuN` lines of `/proc/stat`. `guest` is already inside `user`; do not count it twice. Count `iowait` as idle. Model from `/proc/cpuinfo`.
2. Windows: query processor performance information. Kernel time includes idle time, so busy is `kernel + user - idle`. Resolve `ntdll` functions the way `apps/bpm` does. Model from the registry.
3. macOS: `host_processor_info`, then release the returned buffer with `vm_deallocate`. Ticks are 32-bit; document how a wrap appears. Model from `sysctl machdep.cpu.brand_string`.
4. Write each decoder as a pure function with fixtures: normal, truncated, one core, many cores.

## Watch for

- More than 64 logical processors on Windows uses processor groups. Support them or document the limit.
- Cores can go offline between readings. Match by index and report a gap when the count changes.

## Acceptance

- [ ] Probe core count equals the OS count on each OS in CI.
- [ ] With one core busy, the probe shows about `100 / cores` % total on Windows, compared with Task Manager.
- [ ] Malformed fixtures fail with `.Malformed` and never trap.
- [ ] 10,000 reads on macOS CI do not increase memory steadily.
