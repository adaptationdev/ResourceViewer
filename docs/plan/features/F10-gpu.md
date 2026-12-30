# F10 GPU

**Goal:** GPU load, memory, temperature and power where the driver allows it.

**Owns:** `packages/gpu/**`, `apps/desktop/views/gpu.blood` and its tests

## Steps

1. **Spike first, one day at most:** can a `Live` layer safely keep an open NVML or PDH handle across reads from a worker? Read `blood guide effects` on layers with `let` and `defer`. If not, open and close per read and measure the cost. Write the result in the package's README.
2. NVIDIA on Windows and Linux: load NVML at run time (`nvml.dll`, `libnvidia-ml.so.1`). Use `@indirect` calls. On Windows load only from System32.
3. AMD on Linux: DRM sysfs files such as `gpu_busy_percent` and `mem_info_vram_*`, plus the card's `hwmon`.
4. Other GPUs on Windows: PDH `GPU Engine` counters. Task Manager shows the busiest engine, not the sum.
5. macOS: IOKit `IOAccelerator`. Its keys are undocumented, so any missing key becomes `None`.
6. View: one section per GPU. Hide a field only when the OS never offers it; otherwise say it is unavailable.

## Acceptance

- [ ] On the RTX 3060, load, memory, temperature and power agree with `nvidia-smi`.
- [ ] A machine with no NVML shows "not available" and stays stable. CI covers this.
- [ ] One hour of sampling leaks no handles on Windows.
- [ ] Intel GPUs and AMD on Windows are listed as untested unless someone tests them.
