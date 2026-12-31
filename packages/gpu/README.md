# rv.gpu

Load, memory, temperature and power per GPU.

`Live.read` returns one entry per hardware GPU. A field the driver does not offer is `None`. A machine with no GPU this package can read is `Unsupported`, never an empty list. Two cards with one name become `name #1` and `name #2`. No serial number or UUID is read.

| Field | Windows | Linux (amdgpu) | macOS |
|---|---|---|---|
| Name | `D3DKMTQueryAdapterInfo`, adapter registry info | `product_name`, else the PCI device id | `model` of `IOAccelerator` |
| Load | PDH `\GPU Engine(*)\Running Time` | `gpu_busy_percent` | `Device Utilization %` |
| Memory in use | PDH `\GPU Adapter Memory(*)\Dedicated Usage` | `mem_info_vram_used` | `In use system memory` |
| Memory total | `D3DKMTQueryAdapterInfo`, segment size | `mem_info_vram_total` | `None`: memory is shared |
| Temperature | `D3DKMTQueryAdapterInfo`, adapter performance data | `hwmon` `temp1_input` | `None` |
| Power | `None` | `hwmon` `power1_average`, else `power1_input` | `None` |

## Tested

Windows 11 with one NVIDIA RTX 3060. Intel GPUs and AMD GPUs on Windows use the same calls and are **untested**. Linux was tested only over files in memory and cross-lowered. macOS was only type-checked and cross-lowered.

## Load on Windows

One read collects the engine counters twice, 500 ms apart, adds up the processes on each engine and returns the busiest engine as `GpuLoad.Ratio`. Task Manager also shows the busiest engine.

`GpuLoad.BusyNs` does not work with these counters, for two reasons:

- There is one instance per process. When a process exits its time leaves the sum, so the sum goes down.
- The contract holds one counter per GPU. The engine with the most time since boot is not the engine that is busiest now.

The window is short, and Windows books engine time in bursts, so single readings scatter around the average. The smallest contract change that would remove the scatter and the wait is one optional field on `rv.core.Gpu`, such as `engines: Vec<GpuEngine>` with `name` and a cumulative `busy_ns`, and the sampler taking the largest difference. It needs a source of time per engine that does not depend on which processes are alive.

## Handles

A layer could keep a PDH query open with `let` and `defer`. This one opens and closes everything in each read, so the collector keeps no state. Measured on the PC above, with about 700 counter instances:

| Step | Cost |
|---|---|
| First `PdhAddEnglishCounterW` in the process | about 350 ms of CPU, once |
| Each later read | about 4 ms of CPU, 0.2% of one core at one read every 2 s |
| Wall time of a read | about 510 ms, nearly all of it waiting |

The GPU has its own sampler task, so the wait does not delay other metrics. It holds one thread of the task pool. `std.sys.Clock.sleep` would give the thread back, but needs `.Clock` in every app manifest that names this package.

## NVML

NVML is not used. It gives power in watts and is the only source for NVIDIA on Linux, but the app must start on a PC without it, so it has to be loaded at run time and called through `@indirect`. What the spike with Blood 0.0.28 showed:

- A library layer cannot open `std.Unsafe`, so this package cannot make `@indirect` calls by itself.
- It works when the program's `main` opens it. A test app loaded `nvml.dll` with `LoadLibraryExW` and `LOAD_LIBRARY_SEARCH_SYSTEM32`, which searches only System32, and read power as 16.7 W.

To add it later:

- `apps/desktop` and `apps/probe` need `ffi: Ffi { symbols: ["@indirect"] }` in `package.blood` and `std.Unsafe` in the `provide` of `main`. So does `probe_tests.blood`.
- `rv.gpu` needs `LoadLibraryExW`, `GetProcAddress`, `FreeLibrary` and `@indirect` in its symbols, and the NVML calls.
- The cost is that code in those two program roots may then use raw pointers, which the compiler refuses today.

This is not done, to keep raw pointers out of the app, so `watts` is `None` on Windows. The driver does report power as a share of the card's limit, but that is not watts, so it is not shown.

## Other limits

- Windows: total memory is what Windows can use. `nvidia-smi` adds the part the driver reserves, 178 MiB on the PC above.
- Windows: a GPU without dedicated memory shows no memory, because the counters are about dedicated memory.
- Windows: linked cards (SLI) are one adapter. Their memory in use is added up and the temperature is the first card's.
- Windows needs version 1709 for load and memory in use, and 1803 for temperature. Older versions leave those fields `None`.
- Linux: reading load or a sensor wakes a sleeping card, so a suspended card reports only its memory.
- Linux: on a processor with built-in graphics, power includes the CPU.
- With several equal cards, the index follows the adapter order. Removing one can move the index of the others.
