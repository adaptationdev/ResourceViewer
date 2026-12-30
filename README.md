# Resource Viewer

A native desktop app that shows live CPU, memory, disk, network, GPU, sensor and
process statistics on Windows, Linux and macOS. Written in
[Blood](https://github.com/anomalyco/blood) 0.0.28, with no C layer: every
metric is read through direct OS APIs over FFI.

Status: **foundation (F00) complete.** The workspace, the frozen shared contract
(`rv.core`), the collector stubs, the probe app and the desktop shell exist and
CI is green on all three operating systems. The collectors and the live views
are being filled in feature by feature; until then every metric reports
"not available" instead of guessing. See [docs/plan/STATUS.md](docs/plan/STATUS.md).

## Try it

Requires [Blood 0.0.28](https://github.com/anomalyco/blood/releases) (the
installer checks the archive against `SHA256SUMS.txt`), plus Clang with
`lld-link` and the MSVC linker libraries on Windows.

```sh
blood check            # types and effects, whole workspace
blood test             # 23 tests, headless, no GPU needed
blood build rv.probe.main -o out/probe   # one reading of every metric
./out/probe --once     # or --once --json
blood build rv.desktop.main -o out/desktop  # open the window
```

`tools/verify.ps1` (Windows) and `tools/verify.sh` (Linux/macOS) run the full
pre-pull-request check: check, test, lint, a probe build and run, and
cross-lowering to the other two operating systems' IR.

## Layout

```
packages/core/       rv.core       the frozen contract: readings, errors, rates
packages/<metric>/   rv.<metric>   one package per metric, own caps and FFI
packages/sampler/    rv.sampler    lanes, store, history       (F06)
packages/widgets/    rv.widgets    charts, cards, formatting   (F07)
packages/settings/   rv.settings   persisted settings          (F12)
apps/probe/          rv.probe      prints every metric; used by CI
apps/desktop/        rv.desktop    the window, one file per view
tools/               verify scripts
```

Dependencies point one way: `core` <- collectors, sampler, widgets, settings <-
apps. Collectors never depend on each other, and only the apps name `Live`
layers. No administrator rights, no telemetry, no network requests.

## Plan

The whole plan lives in [docs/plan/](docs/plan/): the
[architecture](docs/plan/architecture.md), the
[multi-agent workflow](docs/plan/workflow.md), and
[one file per feature](docs/plan/features/). Agents working in this repository
must read [AGENTS.md](AGENTS.md) first.
