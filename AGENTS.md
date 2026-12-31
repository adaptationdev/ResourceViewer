# Resource Viewer: rules for agents

Native desktop system-resource viewer for Windows, Linux and macOS, written in Blood (pinned to 0.0.28).

Start with `README.md` and `docs/architecture.md`.

## Before writing Blood

Blood is pre-alpha and newer than most training data. Do not guess syntax or APIs.

- Read `blood guide`, `blood guide ownership`, `blood guide effects`, `blood guide traps`. Add `ffi` for collectors and `ui` for views.
- Look APIs up: `blood show NAME --sig`, `blood map 'ui.kit.*' --sig`, `blood pkg search`.
- Working examples: `apps/bpm` and `pkg/ui/examples` in https://github.com/anomalyco/blood at tag `v0.0.28`.

## Rules

- `packages/core` is the contract every package uses. Change it in a pull request of its own, with all its users. Prefer a new optional field over changing an existing one.
- Never invent a value. A metric that cannot be read is `.Unsupported`, `.Denied` or `.None`, never `0`.
- Collectors return raw counters. Rates are computed in `rv.core`.
- Guard every OS-specific call with `match std.os.target()`. Two functions with the same name and different `@target` are a `duplicate_definition` error.
- Parse OS data in pure functions over bytes, with fixture tests that run on every OS.
- No administrator/root requirement, no telemetry, no network requests.
- Everything in the repo is in English.
- Bump the Blood version only in a branch of its own.
- GitHub Actions is for releases only. Verification is local.

## Done means

`tools/verify.ps1` (Windows) or `tools/verify.sh` (Linux, macOS) passes: check, tests, lint and both cross-lowering builds. State plainly which operating systems you ran it on and which you did not.
