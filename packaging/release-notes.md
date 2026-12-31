Resource Viewer shows CPU, memory, disk, network, GPU, sensor and process statistics live, in a native window. No administrator rights, no telemetry, no network requests.

> [!WARNING]
> This app is written in [Blood](https://github.com/anomalyco/blood), a very new, pre-alpha programming language. The language and its libraries may have faults that nobody has found yet, and they can affect this app. Treat this as an early release and do not rely on it for critical monitoring.

## Downloads

| System | File |
|---|---|
| Windows 10 or 11, x64 | `-windows-x64.zip` |
| Linux x64 (built on Ubuntu 24.04) | `-linux-x64.tar.gz` or `-linux-x64.AppImage` |
| macOS 15 or newer, Apple silicon | `-macos-arm64.zip` |

Check them against `SHA256SUMS.txt`. Nothing is code-signed, so your system may warn before the first start. The [README](https://github.com/adaptationdev/ResourceViewer#readme) says what the warning means and what Linux needs.

## Features

- An overview, and a page each for CPU, memory, disk, network, GPU, processes and sensors, with charts of 1, 5 or 10 minutes
- A process table with sorting, search, details and an option to end a process
- Dark and light theme, reading interval from 500 ms to 5 s, keyboard navigation

## Not tested

- On a real computer: sleep and wake, plugging in a USB drive, losing the network, and moving the window between two displays
- Windows 10, and Linux on real hardware
- Intel GPUs, AMD GPUs, real batteries, real temperature sensors and screen readers
