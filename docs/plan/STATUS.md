# Status

Integrator only. Values: `todo`, `active`, `review`, `merged`, `blocked`.

| ID | Status | Branch | PR | Notes |
|---|---|---|---|---|
| F00 | merged | | | Merged to main 2026-12-30 (session A, main checkout, through 25f98d5). Contract frozen after a fresh-session adversarial review and a delta re-check: "CONTRACT: approved", all 11 findings fixed. CI removed by the owner before it ever ran; verification is `tools/verify` per OS. Acceptance met except the owner-waived CI item. Wave 1 (F06, F07, F01, F05 first, then F02, F03, F04) started on the owner's word on 2026-12-30 with F06, F07, F01 and F05; F02, F03 and F04 followed the same day, also on the owner's word. |
| F01 | merged | `feat/F01-cpu` | #1 | Verified on Windows 11 (42 tests). Linux and macOS code is cross-lowered only, never executed; the macOS 10,000-read check is open. Possible contract change: optional core index in `CoreTicks`, because a Linux hotplug swap with an equal core count pairs the wrong cores. |
| F02 | merged | `feat/F02-memory` | #6 | Verified on Windows 11 (113 tests, within 0.5% of CIM). Linux and macOS never executed. For F08: "cached" means something different on each OS and overlaps "available", so never stack the two. |
| F03 | merged | `feat/F03-disk` | #8 | Verified on Windows 11 (159 tests, 1 GiB write counted as 1.008 GiB, normal user). Linux and macOS never executed. Not tested: unplugged drive, empty card reader, sleeping drive. `busy_ns` is `None` on Windows and macOS. A mounted VHD is counted twice. |
| F04 | merged | `feat/F04-network` | #7 | Verified on Windows 11 (132 tests, download within 2% of the performance counter). Linux and macOS never executed; the Linux loopback acceptance test is open. For F08: Windows does not count loopback traffic, so do not show it as idle; macOS byte counters wrap every 4 GiB and show one gap. |
| F05 | merged | `feat/F05-processes` | #4 | Independent review done and all required changes applied. Verified on Windows 11 (96 tests, about 400 processes in 38 to 54 ms). Linux and macOS never executed. For F09: warn that ending a process loses unsaved work and that ending a critical one while elevated can crash Windows; cap the shown command length; commands can hold secrets. Later: pidfd on Linux. |
| F06 | merged | `feat/F06-sampler` | #5 | Verified on Windows 11 (61 tests). Lanes were tested with fake collectors only. Known limit: a device replaced by another of the same name between two readings can show one wrong point. |
| F07 | merged | `feat/F07-ui-shell` | #2 | Verified on Windows 11 (77 tests, real window, 0.26% of one core idle on stub pages). 150% scaling not tested. Main colour is the icon teal (owner decision, 2026-12-30): views use `rv.widgets.palette`, not `ui.Theme`. For F08: pass the store and theme to the nine view draws, give charts the full history, add unit labels. For F08: `metric_states` copies every reading twice per 100 ms wake (0.33% of a core with 400 processes, debug build); add a `Store` accessor that returns only the state. With real processes the idle app uses 1.66% of a core in a debug build and 1.04% in release, against a 2% limit. |
| F08 | merged | `feat/F08-metric-views` | #12 | Verified on Windows 11 (234 tests; 1.04% to 1.56% of one core per page, about 140 MB). Linux and macOS not run. Agrees with performance counters and CIM; not compared with the Task Manager window. The pull request says that 500 ms keeps 5 minutes; that was true before F12, now it keeps 10. For F13: 150% scaling, a real screen reader, and 500 ms with charts. Later: `Store.process_count`, so the Overview does not copy the process list, and a busy-time history for Linux disks. |
| F09 | merged | `feat/F09-process-view` | #10 | Verified on Windows 11 (181 tests; page visible: 1.51% of one core, 145 MB). Linux and macOS not run. For F13: Denied tested with fakes only, no real screen reader, and closing waits for a terminate call that hangs. Later: the dialog covers the page but not the sidebar; start times are in UTC. |
| F10 | merged | `feat/F10-gpu` | #13 | Verified on Windows 11 with an RTX 3060 (271 tests; load 44.5% against 45.4% in nvidia-smi, memory and temperature match). Power in watts is not met: it needs NVML, which needs `std.Unsafe` in the app; the owner can still decide, see `packages/gpu/README.md`. Leak check by 2,100 counted reads, not by one hour. Untested: Intel, AMD on Windows, several GPUs, a PC without a GPU driver, Linux and macOS. NVIDIA and Intel on Linux are `Unsupported`. |
| F11 | merged | `feat/F11-sensors` | #14 | Verified on Windows 11 without a battery (307 tests). No real battery and no real temperature sensor was ever read: Linux, macOS and every battery case are fixtures only. Windows and macOS give no CPU temperature to a normal program, and the page explains it. |
| F12 | merged | `feat/F12-settings` | #11 | Verified on Windows 11 (211 tests; restart, damaged, newer and read-only files). Linux and macOS not run. At 500 ms the app uses 2.03% of a core before live charts, against a 2% limit; the default of 1 s uses 1.09%. For F13: measure 500 ms again with charts. The UI library does not report a maximised window, so the app guesses from the size. |
| F13 | merged | `feat/F13-*` | #16-#19 | Verified on Windows 11 (315 tests). Results in `docs/performance.md`. Open: memory grew 1.8 MB between minutes 10 and 60 and was flat after minute 45, so a 3-hour soak follows; the CPU page at 500 ms went over 2% once while other programs were busy; the owner checklist (sleep, scale, USB, network) is not done yet. |
| F14 | merged | `feat/F14-release` | #20-#22 | Windows and Linux packages pass build, tests and smoke on hosted runners (draft `v0.1.0-test.4`). macOS never got a hosted runner, on `macos-15` or `macos-26`, so its package and scripts have never run. Owner decision, 2026-12-31: the first release goes out without macOS; the workflow adds the package when its smoke test passes. Open: the owner's manual test of the Windows zip, and the Linux packages on real hardware. |

## Wave 1 closed (2026-12-30)

Checked on Windows 11 from `main` at `ef7b750`: `tools/verify.ps1` passes with 159 tests, and the release build of the desktop app ran for 30 s with all merged collectors: 1.3% of one core, 137 MB working set, closed in 254 ms. The views are still stubs, so the cost with live charts must be measured in F08. The owner started wave 2 the same day: F08, F09, F10 and F12 first, F11 when a slot is free. Before it, the integrator connected the views to the store and to `rv.desktop.Shared`.

## Wave 2 closed (2026-12-30)

Checked on Windows 11 from `main` at `c5f6516`: `tools/verify.ps1` passes with 308 tests. Four windows of the release build ran together for 30 s, about 400 processes, 800x560:

| Page | Interval | CPU, one core | Working set | Close |
|---|---|---|---|---|
| Overview | 1 s | 1.72% | 145 MB | 154 ms |
| CPU | 1 s | 1.46% | 146 MB | 544 ms |
| Processes | 1 s | 1.35% | 145 MB | 287 ms |
| CPU | 500 ms | 1.61% | 147 MB | 249 ms |

All budgets are met in this short run. Memory over one hour, start-up time, sleep and resume, unplugged devices and 150% scaling are for F13. The owner started wave 3 the same day: F13 first, then F14. The licence is MIT (owner decision, 2026-12-30). GitHub Actions may be used for releases only (owner decision, 2026-12-30); normal verification stays local. Open owner decisions: GPU power in watts (needs `std.Unsafe`), and code signing.
