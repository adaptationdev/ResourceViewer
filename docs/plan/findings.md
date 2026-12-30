# Findings from planning (2026-12-30)

Tested on Windows 11 x64 with an RTX 3060, Blood 0.0.28, Clang and Visual Studio installed.

## Added by F00 (same day)

| Question | Result |
|---|---|
| Does an empty `shareable extern service` compile? | No: `expected an extern service function`. Collector stubs carry `ffi: Ffi { symbols: [] }` in the manifest only; each feature agent adds the extern service with its first symbol. |
| `Runner.next` callback shapes? | `draw` takes `(WinId, S, View)` — add a 3-param adapter for the shell's 2-param draw. `update` takes `(mut S, move Msg, mut Cmds) -> ()`, while `ui.dispatch_with`/`ui.input_with` (tests) want `(mut S, move Msg, move Cmds) -> Cmds`. |
| Does the desktop app open on Windows? | Yes: shell with sidebar and 9 stub pages, closes in 78 ms after `WM_CLOSE`. |
| Do two worktrees merge cleanly over the F00 layout? | Yes: cpu and memory worktrees checked in parallel and merged with no conflict. |
| Did the CI recipe run? | Never: the owner removed CI before the first run finished (GitHub Actions billing). The recipe lives in git history at commit `5e8ef15`. Verification is `tools/verify` per OS from now on. |

## Proven

| Question | Result |
|---|---|
| Does Blood build and test here? | Yes, about 1 s each for a new project |
| Can it call Win32 with no C code? | Yes: `GetSystemTimes`, `GlobalMemoryStatusEx` |
| Does `ui` open a window on Windows? | Yes; opened, drew and closed with exit code 0 |
| Sampler thread + channel + live chart? | Yes; 5 samples/s used 47 ms of CPU over 5 s (about 1% of one core), 143 MB working set |
| Separate packages with their own FFI? | Yes, including two packages that both import `GetLastError` |
| Can one failing collector be isolated? | Yes, tested with fake layers |
| Can Windows check the other OSes? | Yes for collectors: `--emit ir --target linux-x64` and `macos-arm64` succeed, and reject Windows symbols reachable there. This does not link or run. |
| Two worktrees at once? | Yes; parallel `check` and `build` worked with the shared cache |
| Does the shared contract compile? | Yes; `check`, 3 tests and `lint` pass |

Blood's own repo contains `apps/bpm`, an MIT-licensed process monitor for all three OSes. It built and listed real processes here. It is the main reference for F01, F02 and F05. Keep its copyright notice if code is copied.

`std.sys.HostTelemetry` is not a shortcut: on Windows it returns a fixed snapshot.

## Not proven

- The UI on Linux or macOS.
- Any collector on Linux or macOS.
- Per-core CPU, disk, network, GPU, sensors: sources below are design choices, not tested.
- CI recipes.

## Risks

| Risk | Response |
|---|---|
| Blood is pre-alpha; Windows is experimental | Pin 0.0.28. Upgrade only in a dedicated branch. Record compiler bugs with a minimal repro in `docs/blood-issues.md`. |
| WSL2 does not start on this PC ("Virtual Machine Platform" is off) | Linux is verified only by whoever runs `tools/verify.sh` on it; there is no CI (removed by the owner to avoid GitHub Actions billing). |
| Linux UI needs Clang 19+, a Vulkan driver and `wgpu-native` v29 | Headless tests need none of them. F14 must ship or document `wgpu-native`. |
| No Mac available as far as we know | No CI either (removed by the owner, 2026-12-30). macOS is verified only by whoever runs `tools/verify.sh` on it; visual checks stay open. |
| A canvas draws at most 256 strokes and 128 triangles | At most 240 points per chart; fills use `v.tris`. |
| A fixture written to `/proc/stat` in `std.sys.MemFs` failed in our spike (cause not investigated) | Test parsers directly on bytes. |
| No `blood fmt` in 0.0.28 | Follow `blood guide style` and `blood lint`. |
