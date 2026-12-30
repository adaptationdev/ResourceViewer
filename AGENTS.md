# Resource Viewer: rules for agents

Native desktop system-resource viewer for Windows, Linux and macOS, written in Blood (pinned to 0.0.28).

Start with `docs/plan/README.md`, then read `docs/plan/architecture.md`, `docs/plan/workflow.md` and the one feature file you were assigned.

## Before writing Blood

Blood is pre-alpha and newer than most training data. Do not guess syntax or APIs.

- Read `blood guide`, `blood guide ownership`, `blood guide effects`, `blood guide traps`. Add `ffi` for collectors and `ui` for views.
- Look APIs up: `blood show NAME --sig`, `blood map 'ui.kit.*' --sig`, `blood pkg search`.
- Working examples: `docs/plan/reference/`, and `apps/bpm` and `pkg/ui/examples` in https://github.com/anomalyco/blood at tag `v0.0.28`.

## Rules

- One feature, one worktree, one branch. Edit only the paths your feature file lists under **Owns**.
- `packages/core` is frozen after F00. Need a change? Follow "Contract changes" in `workflow.md`.
- Never invent a value. A metric that cannot be read is `.Unsupported`, `.Denied` or `.None`, never `0`.
- Collectors return raw counters. Rates are computed in `rv.core`.
- Guard every OS-specific call with `match std.os.target()`. Two functions with the same name and different `@target` are a `duplicate_definition` error.
- Parse OS data in pure functions over bytes, with fixture tests that run on every OS.
- No administrator/root requirement, no telemetry, no network requests.
- Everything in the repo is in English.
- Do not bump the Blood version inside a feature branch.

## Done means

`blood check`, `blood test` and `blood lint` pass, both cross-lowering builds pass (see `workflow.md`), and your feature's acceptance list is met. State plainly which operating systems you ran it on and which you did not.
