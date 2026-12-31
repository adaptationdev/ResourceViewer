# Resource Viewer

A native desktop app that shows what your computer is doing, live: CPU, memory,
disks, network, GPU, sensors and processes. For Windows and Linux.

It needs no administrator rights, sends no telemetry and makes no network
requests. A value that cannot be read is shown as not available, never as zero.

> [!WARNING]
> **Resource Viewer is written in [Blood](https://github.com/anomalyco/blood), a
> very new programming language.** Blood is pre-alpha: it changes between versions,
> makes no compatibility promise before 1.0, and its Windows support is
> experimental. The compiler, its standard library and its window library may have
> faults that nobody has found yet, and they can affect this app. Treat this as an
> early release and do not rely on it for critical monitoring.

## Download

Get it from the [releases page](https://github.com/adaptationdev/ResourceViewer/releases).

| System | File | Start |
|---|---|---|
| Windows 10 or 11, x64 | `...-windows-x64.zip` | unzip, run `ResourceViewer.exe` |
| Linux x64 | `...-linux-x64.tar.gz` | unpack, run `./resource-viewer` |
| Linux x64 | `...-linux-x64.AppImage` | `chmod +x`, then run it |

There is no macOS download yet. The code for macOS exists, but it has never been
run on a Mac. A release that has a macOS package says so in its notes.

Processors need SSE4.2 (about 2009 or newer). Each release has a `SHA256SUMS.txt`
to check the files.

### First start on Windows

The app is not code-signed, so SmartScreen may say that it protected your PC from
an unknown publisher. If you trust the download, choose "More info" and then "Run
anyway". Do not turn off SmartScreen for this. If you would rather not run an
unsigned program, build it from source.

### Linux requirements

The packages include `wgpu-native`. Your system provides a Vulkan driver and
Wayland or X11. They are built on Ubuntu 24.04, so an older glibc is not enough.
On Ubuntu 24.04:

```sh
sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 \
    libharfbuzz0b libfontconfig1 libfreetype6 libdbus-1-3 libvulkan1 mesa-vulkan-drivers
```

## Features

- **Overview:** the main numbers of the computer on one page, with small charts.
- **CPU:** total use and one chart per core.
- **Memory:** in use, available, cached and swap.
- **Disk:** read and write speed of each disk, and the free space of each volume.
- **Network:** receive and send speed of each interface. It can follow the busiest
  one by itself.
- **GPU:** load, memory and temperature. Power in watts on Linux with AMD.
- **Processes:** a table to sort and to search by name, command or PID, with the
  details of each process. You can end a process, after a confirmation.
- **Sensors:** battery, and temperatures where the system offers them.
- **Settings:** dark and light theme, reading interval from 500 ms to 5 s, charts of
  1, 5 or 10 minutes, bytes or bits, and reduced motion. They are kept between runs.
- **Keyboard:** Ctrl + 1 to 9 opens a page, and Tab reaches every control.

What each system offers to a normal program is different:

| | Windows | Linux |
|---|---|---|
| CPU, memory, disk, network, processes | yes | yes |
| GPU load, memory and temperature | yes | AMD only |
| GPU power | no | AMD only |
| CPU and board temperatures | no | yes |
| Battery | yes | yes |

## What has been tested

| System | Automated tests and package | On a real computer |
|---|---|---|
| Windows 11 x64 | yes | yes, on one PC with an NVIDIA GPU |
| Windows 10 x64 | no | no |
| Linux x64 (Ubuntu 24.04) | yes, on a virtual machine | no |

## Known limits

- Not tested on a real computer: sleep and wake, plugging in a USB drive, losing the
  network, and moving the window between two displays. Automated tests cover how the
  pages react to them.
- Intel GPUs, AMD GPUs, real batteries and real temperature sensors are untested.
- No screen reader was tried. On Linux the window library does not support them.
- At the 500 ms interval the app can use more than 2% of one core.
- Linux has no input method support under Wayland.

[docs/performance.md](docs/performance.md) has the measurements.

## Build from source

Requires [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28);
other versions may not work. Windows also needs Clang with `lld-link` and the MSVC
libraries (a Visual Studio developer prompt). Linux needs the steps in
`packaging/linux/build-deps.sh`.

```sh
blood check
blood test
blood build rv.desktop.main --release -o out/resource-viewer
```

`blood build rv.probe.main -o out/probe` builds a console program that prints every
reading: `./out/probe --once`, or `--once --json`.

[docs/architecture.md](docs/architecture.md) explains how the code is organised.
`tools/verify.ps1` (Windows) and `tools/verify.sh` (Linux, macOS) run all checks.

## Licence

MIT, see [LICENSE](LICENSE). Third-party work:
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
