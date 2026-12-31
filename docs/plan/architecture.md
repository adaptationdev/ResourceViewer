# Architecture

```text
worker lanes                      channel          main thread
collectors -> Update (raw) ----> bounded ----> Store (history, rates) -> draw(view)
ProcessControl  <---------------- commands <------------------------------ on(msg)
```

## Layout

```text
workspace.blood            toolchain pin and members
packages/core/             rv.core       contract + pure math (frozen after F00)
packages/cpu/              rv.cpu        one package per metric:
packages/memory/           rv.memory       package.blood   own caps and FFI symbols
packages/disk/             rv.disk         <name>.blood    Live layer, OS dispatch
packages/network/          rv.network      windows.blood   calls + pure decoder
packages/processes/        rv.processes    linux.blood
packages/gpu/              rv.gpu          darwin.blood
packages/sensors/          rv.sensors      *_tests.blood   fixtures
packages/sampler/          rv.sampler    lanes, Store, History
packages/widgets/          rv.widgets    charts, cards, formatting
packages/settings/         rv.settings   load, save, validate
apps/probe/                rv.probe      prints every reading; used by collectors and CI
apps/desktop/              rv.desktop    window, navigation, views/<name>.blood
tools/                     verify.ps1, verify.sh
```

Dependencies point one way: `core` <- collectors, sampler, widgets, settings <- apps. Collectors never depend on each other, and only the apps name `Live` layers.

## Contract

[reference/core.blood.txt](reference/core.blood.txt) was the planning source for `packages/core/core.blood`. It passed check, tests and lint during planning; F00 copied it into the package and added `@derive(std.Json)` to every reading type (and `Update`/`Metric`) so `rv.probe --json` can print them — that JSON shape is part of the frozen contract. Main points:

- One `service` per metric with `read()`, failing with `CollectError`.
- Counter readings (`CpuReading`, `DiskReading`, `NetReading`, `ProcessReading`, `GpuReading`) hold `taken_ns` from the monotonic clock; pure gauges (`MemoryReading`, `VolumeReading`, `SensorReading`) carry no timestamp — the sampler stamps them in `Store.apply(update, now_ns)`.
- `busy_ratio` and `per_second` return `None` after a counter reset, so the chart shows a gap instead of a spike.
- `ProcessId` is pid plus start time, because the OS reuses pids.
- `Update.Failed { metric, error }` carries a failure without stopping other metrics.

## Collector pattern

```blood
pub layer Live: rv.core.Memory needs { MemorySys, std.sys.Fs } {
    fn read() -> rv.core.MemoryReading fails { rv.core.CollectError } {
        match std.os.target() {
            .Windows => read_windows()?,
            .Linux => read_linux()?,
            .MacOs => read_darwin()?,
            .Wasm => fail .Unsupported,
        }
    }
}
```

Foreign functions go in a `shareable extern service`, each op tagged `@target(os: "...")`, so worker threads can use it. List every symbol in that package's `ffi.symbols`. The app needs `Dep { allow_ffi: true }`. Split each reader into a thin call and a pure decoder `fn decode_x(bytes: [u8]) -> Option<...>`.

## Sources per OS

Agents confirm each against the official OS documentation before using it.

| Metric | Windows | Linux | macOS |
|---|---|---|---|
| CPU per core | `NtQuerySystemInformation` (processor performance) | `/proc/stat` | `host_processor_info` |
| Memory | `GlobalMemoryStatusEx` | `/proc/meminfo` | `host_statistics64`, `hw.memsize`, `vm.swapusage` |
| Disk activity | `DeviceIoControl(IOCTL_DISK_PERFORMANCE)` | `/proc/diskstats` | IOKit `IOBlockStorageDriver` |
| Volumes | `GetLogicalDrives`, `GetDiskFreeSpaceExW` | `/proc/self/mountinfo`, `statvfs` | `getfsstat` |
| Network | `GetIfTable2` | `/proc/net/dev` | `sysctl NET_RT_IFLIST2` (64-bit counters) |
| Processes | `NtQuerySystemInformation` | `/proc/<pid>/*` | `sysctl KERN_PROC`, `proc_pidinfo` |
| GPU | PDH `GPU Engine` counters; NVML for NVIDIA | DRM sysfs for AMD; NVML for NVIDIA | IOKit `IOAccelerator` (undocumented keys) |
| Temperature | NVML GPU only; no general unprivileged API | `/sys/class/hwmon` | `Unsupported` |
| Battery | `GetSystemPowerStatus` | `/sys/class/power_supply` | IOKit power sources |

NVML is loaded at run time. A machine without it is a normal case, not an error.

## Sampling and threads

| Lane | Metrics | Interval |
|---|---|---|
| Fast | CPU, memory, disk, network | 1 s |
| Medium | Processes, GPU | 2 s |
| Slow | Volumes, sensors | 10 s |

- Each lane is one task in a `scope`. A slow disk cannot delay the CPU chart.
- Skip network filesystems by default: a dead mount can block `statvfs` and then block exit.
- The channel is bounded. When it is full, drop the new reading; never block a lane.
- The main loop drains the channel after each `Runner.next`, applies updates to `Store`, and calls `invalidate` only when something changed. `Runner.set_idle_wait_ms(100)` wakes it; `Shell.every` is not used because each of its messages redraws the window.
- On close: set `stop`, close the channel, join lanes. Lanes sleep in slices of at most 200 ms so exit stays quick.
- `Store` keeps ten minutes for the fast lane (600 points, 1,200 at 500 ms) and 600 points for the other series, in ring buffers. A new fast interval starts the fast histories again. Charts reduce to at most 240 points, keeping peaks.

[reference/live-chart-spike.blood.txt](reference/live-chart-spike.blood.txt) is a running version of this loop.

## UI

Each view is a file with its own `State`, `Msg`, `draw` and `on`. The shell joins them with `View.scope` and `Cmds.scope`, which translate child messages. Every view gets `draw(s, app, store, v)` and `on(s, app, msg, cmds)`: `app` is `rv.desktop.Shared` (page, settings, chart range), which `on` may change, and `store` is read-only. F00 creates every view as a stub already connected to the shell, so wave 2 agents never edit the same file.

```text
+-----------+-----------------------------------------+
| Overview  |  CPU 34%                                |
| CPU       |  [live chart, last 60 s]                |
| Memory    |  [one small chart per core]             |
| Disk      |                                         |
| Network   |                                         |
| GPU       |                                         |
| Processes |                                         |
| Sensors   |                                         |
| Settings  |                                         |
+-----------+-----------------------------------------+
```

Every metric handles four states: loading, value, unavailable (with the reason), and stale (last value older than three intervals).

## Budgets

| Measure | Limit | How |
|---|---|---|
| CPU, window visible | under 2% of one core | process CPU time over 60 s |
| Memory | under 250 MB, no growth over 1 h | working set / RSS |
| Exit | under 1 s | F13 script |
| Start to first value | under 2 s | F13 script |
