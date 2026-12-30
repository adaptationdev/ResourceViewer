# rv.cpu

Cumulative busy and total time per logical core, plus the CPU model.

`Live.read` returns raw counters. `rv.core.busy_ratio` turns two readings into a share of one core. A value that cannot be read is `Unsupported`, `Denied`, `Malformed` or `Os`, never a made-up zero.

## Sources

| OS | Counters | Model |
|---|---|---|
| Linux | `cpuN` lines of `/proc/stat` | `model name` in `/proc/cpuinfo`, else `Hardware` |
| Windows | `NtQuerySystemInformation` class `SystemProcessorPerformanceInformation` | `ProcessorNameString` for CPU 0 in the registry |
| macOS | `host_processor_info(PROCESSOR_CPU_LOAD_INFO)` | `sysctl machdep.cpu.brand_string` |

Linux: `guest` is already inside `user`, and `guest_nice` inside `nice`, so they are not added again. `iowait` counts as idle. `irq`, `softirq` and `steal` count as busy.

Windows: kernel time includes idle, so busy is `kernel + user - idle` and total is `kernel + user`. Dpc and interrupt time are already inside kernel. `NtQuerySystemInformation` and `RegGetValueW` are linked from `ntdll` and `advapi32`. Blood 0.0.28 refuses an `@indirect` `GetProcAddress` call unless the program root opens `std.Unsafe`, which this layer cannot do. One processor group uses `NtQuerySystemInformation`. More than one group uses `NtQuerySystemInformationEx`, concatenated in group order. The reading is kept only when its length equals `GetActiveProcessorCount(ALL_PROCESSOR_GROUPS)`. More than 4096 logical processors is refused.

macOS: each processor is four 32-bit tick counters (`user`, `system`, `idle`, `nice`). A wrap leaves the low 32 bits as they are. The next summed counter can move backwards, and `busy_ratio` then returns `None` (a gap). The collector does not reconstruct the high half, because it keeps no previous reading.

`host_processor_info` allocates the tick buffer in this process. After `KERN_SUCCESS` that buffer is released with `vm_deallocate` on every path, including a refused count. A failed call owns no tick buffer. The `mach_host_self` send right is released with `mach_port_deallocate` on every path that obtained it. `mach_task_self_` is a global `mach_port_t`, not a function. `dlsym(RTLD_DEFAULT, "mach_task_self_")` returns its address (`RTLD_DEFAULT` is `(void *)-2`), and `memcpy` copies the four-byte port. A null `dlsym` result fails the reading. The variable is not deallocated. The Blood 0.0.28 FFI guide documents function imports only, so the variable is not declared as an extern symbol. This macOS path has been type-checked and cross-lowered, never executed.

## Index and offline cores

Windows returns one record per active logical processor, in group then index order. macOS returns `host_processor_info` order. Linux returns only the `cpuN` lines that `/proc/stat` lists, in ascending index order. A hole is an offline core and is skipped. A duplicate Linux index is `Malformed`. No zero tick is invented for a missing core.

A Linux vector position is not an OS core number: `cpu0`, `cpu2` and `cpu4` come back as three entries. Pair ticks by position only while the two readings have the same length. A length change is a gap. If one core goes offline while another comes online, the length stays the same and the pairs do not match. `CoreTicks` has no identity field, so this package cannot name the OS index.
