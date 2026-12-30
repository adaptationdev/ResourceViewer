# Resource Viewer: plan

A native desktop app that shows live CPU, memory, disk, network, GPU, sensor and process statistics on Windows, Linux and macOS.

| Read | For |
|---|---|
| [architecture.md](architecture.md) | Packages, contracts, threads, UI structure, OS sources |
| [workflow.md](workflow.md) | Worktrees, agent roles, verification, prompts to paste |
| [findings.md](findings.md) | What was proven on 2026-12-30, and the risks left |
| [features/](features/) | One file per feature: scope, steps, acceptance |
| [reference/](reference/) | Code that compiled during planning |

## Decisions

| Decision | Choice | Why |
|---|---|---|
| What "statistics" means | System resources | Inferred from the folder name; confirm before F00 |
| Interface | Native window with `ui` + `ui.app` | Works on Windows in our spike; one codebase for three OSes |
| Compiler | Blood 0.0.28, pinned | No compatibility promise before 1.0 |
| Data access | Direct OS APIs through FFI, no C code | Avoids a C layer per OS |
| Isolation | One package per metric | Each agent owns a folder and its FFI manifest |
| Privileges | Normal user | Metrics that need more show as unavailable |
| History | In memory, 10 minutes | Persistence is backlog |

**Targets for v1:** Windows 10/11 x64, Linux x64 (glibc), macOS 15+ on Apple Silicon. Intel Macs are cross-compile only in Blood and Windows ARM64 only has ABI checks, so both are out of scope.

## Features and waves

A wave starts when every dependency has been merged. Features in the same wave touch different paths.

| ID | Feature | Wave | Depends on | Size |
|---|---|---|---|---|
| [F00](features/F00-foundation.md) | Workspace, contracts, stubs, probe, CI | 0 | none | L |
| [F01](features/F01-cpu.md) | CPU collector | 1 | F00 | M |
| [F02](features/F02-memory.md) | Memory collector | 1 | F00 | S |
| [F03](features/F03-disk.md) | Disk activity and volumes | 1 | F00 | L |
| [F04](features/F04-network.md) | Network collector | 1 | F00 | M |
| [F05](features/F05-processes.md) | Process list and terminate | 1 | F00 | L |
| [F06](features/F06-sampler.md) | Sampler threads and history | 1 | F00 | M |
| [F07](features/F07-ui-shell.md) | Window, navigation, theme, chart widgets | 1 | F00 | L |
| [F08](features/F08-metric-views.md) | Overview, CPU, memory, disk, network views | 2 | F06, F07 | L |
| [F09](features/F09-process-view.md) | Process table view | 2 | F05, F06, F07 | L |
| [F10](features/F10-gpu.md) | GPU collector and view | 2 | F06, F07 | L |
| [F11](features/F11-sensors.md) | Temperatures, battery and view | 2 | F06, F07 | M |
| [F12](features/F12-settings.md) | Settings and persistence | 2 | F06, F07 | M |
| [F13](features/F13-hardening.md) | Performance, soak and accessibility | 3 | F08-F12 | M |
| [F14](features/F14-release.md) | Packages and releases for three OSes | 3 | F08-F12 | L |

F08 can begin with fake data while collectors are still in review; it needs only the contract.

```text
F00 --+-- F01 F02 F03 F04 --------+
      +-- F05 ---------- F09 -----+
      +-- F06 --+-- F08 ----------+-- F13
      +-- F07 --+-- F10 F11 F12 --+-- F14
```

Milestones: **M1** probe prints real readings on three OSes (F00-F05). **M2** live window with all core views (F06-F09). **M3** v1.0 (F10-F14).

## Decisions from the owner (2026-12-30)

1. Public repo: `adaptationdev/ResourceViewer` (free CI minutes on all three OSes).
2. No Mac available: macOS is verified by CI only and stays marked as not visually verified.
3. Repo name: `ResourceViewer`; the local folder keeps its original spelling `ResouceViewer`.

## Backlog, not in v1

Terminal UI, long-term history in SQLite, alerts, remote machines, tray icon, per-process network, fan control.
