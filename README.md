# Resource Viewer

A native desktop app that shows live CPU, memory, disk, network, GPU, sensor and
process statistics on Windows, Linux and macOS. Written in
[Blood](https://github.com/anomalyco/blood) 0.0.28 with no C layer of its own:
every metric is read through OS APIs and files over FFI. It needs no
administrator rights, sends no telemetry and makes no network requests.

A value that cannot be read is shown as not available, never as zero.

## Download

Releases are on the [releases page](https://github.com/adaptationdev/ResourceViewer/releases).
Each has a `SHA256SUMS.txt`.

| System | File | Start |
|---|---|---|
| Windows 10 or 11, x64 | `...-windows-x64.zip` | unzip, run `ResourceViewer.exe` |
| Linux x64 | `...-linux-x64.tar.gz` | unpack, run `./resource-viewer` |
| Linux x64 | `...-linux-x64.AppImage` | `chmod +x`, then run it |
| macOS 15 or newer, Apple silicon | `...-macos-arm64.zip`, not in every release | unzip, move `Resource Viewer.app` to Applications |

A release has the macOS package only if a hosted runner could build and run it.
Its release notes say when it is left out.

The x64 builds are for processors with SSE4.2 (x86-64-v2, about 2009 or newer);
AVX is not needed. The macOS build is for every Apple silicon Mac.

### Linux requirements

The packages ship `wgpu-native`. The rest comes from your system: a Vulkan
driver, and Wayland or X11. They are built on Ubuntu 24.04, so an older glibc is
not enough. On Ubuntu 24.04:

```sh
sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 \
    libharfbuzz0b libfontconfig1 libfreetype6 libdbus-1-3 libvulkan1 mesa-vulkan-drivers
```

### Warnings on first start

Nothing is code-signed, because certificates cost money.

- **Windows** SmartScreen says that it protected your PC, from an unknown
  publisher. "More info" shows "Run anyway".
- **macOS** says that it cannot check the app. If you trust the download, open
  System Settings, Privacy & Security, and choose "Open Anyway" for this app.

Do not turn off SmartScreen, Gatekeeper or any other system protection for this.
If you would rather not run an unsigned program, build it from source.

## What has been tested

| System | Automated | Window seen by a person |
|---|---|---|
| Windows 11 x64 | tests and packages | yes: all pages, while the features were built |
| Linux x64 (Ubuntu 24.04) | tests and packages in the release workflow | no |
| macOS, Apple silicon | cross-lowering and fixtures; tests and package only in releases that have it | no |

The release workflow runs each package on a clean hosted runner: `--version`,
one reading of every metric, and on virtual hardware a window that must stay
open and close cleanly. That is not a test on a real computer.

## Known gaps

- No person has run the app on a Mac. For a release without a macOS package, the
  macOS code was only cross-lowered and tested with fixtures.
- No Linux computer with real hardware has run it. GPU, sensor and battery
  readings there are tested with fixtures only.
- Windows: no GPU power in watts, no CPU temperature, and Intel and AMD GPUs are
  untested. No real battery or temperature sensor was ever read.
- Linux: no GPU readings for NVIDIA and Intel, no screen reader support, no input
  method under Wayland.
- macOS: no CPU temperature.
- No screen reader (Narrator, VoiceOver) was tried.
- At the 500 ms interval the CPU page can exceed 2% of one core.

Details and measurements: [docs/performance.md](docs/performance.md) and the
README of each package in `packages/`.

## Build from source

Requires [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28).
Windows also needs Clang with `lld-link` and the MSVC libraries (a Visual Studio
developer prompt). Linux needs the steps in `packaging/linux/build-deps.sh`.

```sh
blood check
blood test
blood build rv.desktop.main --release -o out/resource-viewer
blood build rv.probe.main -o out/probe && ./out/probe --once   # or --once --json
```

`tools/verify.ps1` (Windows) and `tools/verify.sh` (Linux, macOS) run the full
check before a pull request. GitHub Actions is used for releases only
(`.github/workflows/release.yml`, on `v*` tags or by hand); a tag makes a draft
release, which the owner publishes.

## Layout

```
packages/core/      rv.core     readings, errors, rates
packages/<metric>/  rv.<metric> one collector per metric
packages/sampler/   rv.sampler  lanes, store, history
packages/widgets/   rv.widgets  charts, cards, formatting
packages/settings/  rv.settings persisted settings
apps/probe/         rv.probe    prints every metric
apps/desktop/       rv.desktop  the window, one file per view
packaging/          release packages and their tests
```

The plan is in [docs/plan/](docs/plan/); agents must read [AGENTS.md](AGENTS.md)
first.

## Licence

MIT, see [LICENSE](LICENSE). Third-party work: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
