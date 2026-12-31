# Performance and hardening

What was measured, on which system, and what is still unknown. The budgets are in [architecture.md](architecture.md).

**Only Windows was measured**: Windows 11, 24 logical cores, 96 dpi, 320 to 400 processes, in normal use by its owner. The app cross-lowers for Linux and macOS, but nothing here was run on them.

## How to measure

```powershell
blood build rv.desktop.main --release -o out\desktop.exe
.\tools\perf\perf.ps1 -Seconds 60                                  # about two minutes
.\tools\perf\perf.ps1 -Page 1 -FastMs 500 -Seconds 60              # the costliest setting
.\tools\perf\perf.ps1 -Minimized -Seconds 60
.\tools\perf\perf.ps1 -SoakMinutes 61 -Page 6 -Behind -Out out\soak.json
```

The script prints JSON with numbers only: no names of processes, devices or users. The app gets a temporary settings folder, receives no keyboard or mouse input, and is the only process the script stops. Exit code 1 means a missed budget, 2 means nothing was measured.

Compare two builds with `mcycles_per_second`, not with CPU percent. Windows samples CPU time at clock ticks, and work that comes in short bursts hits or misses them: two runs of one build can differ by a third.

If the app ends before the script closes it, the error says whether the window was in front or under the pointer half a second earlier. Please leave the window alone while a measurement runs.

## Budgets

Release build with #16 and #17, 800x560, dark theme, 1 minute range, about 330 to 350 processes. Each run waits 10 seconds and then measures 60, as `-Seconds 60` does. CPU is percent of one core.

| Run | CPU (under 2%) | Million cycles per second | Working set (under 250 MB) | Exit (under 1 s) | First value, median and slowest (under 2 s) |
|---|---|---|---|---|---|
| Overview, 1000 ms | 0.86% | 38.7 | 147 MB | 264 ms | 306 and 365 ms |
| CPU, 1000 ms | 1.74% | 57.4 | 150 MB | 302 ms | 317 and 353 ms |
| Processes, 1000 ms | 1.77% | 63.2 | 149 MB | 261 ms | 352 and 419 ms |
| CPU, 500 ms | **2.29%, missed** | 78.5 | 150 MB | 253 ms | 394 and 429 ms |
| Overview, 1000 ms, minimised | 1.64% | 63.6 | 149 MB | 238 ms | 425 and 460 ms |

Every run ended with exit code 0. The first CPU rate, which needs two samples, took about one interval more than the first value.

**The CPU budget was missed on the CPU page at 500 ms: 2.29%.** The likely reason is load from other programs: right after these runs they were using about 27% of the computer, and four of the five took half again as many cycles as the same runs shortly before, the minimised one too. The same five runs measured over 30 seconds, when the computer was quieter, gave 1.41%, 0.78%, 0.78%, 1.46% (CPU at 500 ms) and 0.57%, with 38 to 46 million cycles per second and no budget missed. This does not show that the budget holds on a busy computer: at 500 ms it does not have much room.

## One hour

61 minutes on the Processes page at 1000 ms, with the window behind all others. The app ran to the end, closed in 180 ms with exit code 0 and missed no budget. It used 1.03% of one core on average. The values of minute 10 and of the end are medians of two minutes (minutes 10 to 12 and 59 to 61).

| | Minute 10 | End | Lowest and highest in the hour |
|---|---|---|---|
| Working set | 150.09 MB | 151.92 MB | 148.18 to 151.92 MB |
| Private memory | 203.99 MB | 205.61 MB | 203.42 to 205.61 MB |
| Handles | 487 | 492 | 460 to 496 |
| GDI objects | 15 | 15 | 15 |
| USER objects | 18 | 18 | 16 to 18 |
| Threads | 25 | 25 | 24 to 28 |

**Memory grew a little**, and the budget asks for no growth: 1.8 MB of working set and 1.6 MB of private memory, about 1%. Most of it came between minute 40 (150.88 MB) and minute 50 (151.90 MB); after that it was flat. A trend line from minute 20 gives 3.1 MB per hour. One hour cannot tell whether this is a late step or a slow growth. Handles, objects and threads show no growth that stands out from their normal movement.

## Three hours

181 minutes on 2026-12-31 with version 0.1.0, on the Processes page at 1000 ms, behind all other windows, while the computer was in normal use. The app closed in 446 ms with exit code 0, missed no budget of the script and used 1.29% of one core on average.

| | Minute 10 | 60 | 90 | 150 | 170 | End |
|---|---|---|---|---|---|---|
| Private memory, MB | 207.95 | 213.06 | 214.10 | 214.09 | 217.53 | 216.54 |
| Handles | 499 | 496 | 495 | 497 | 497 | 497 |
| Threads | 26 | 25 | 25 | 25 | 25 | 25 |

**No steady leak was seen.** Private memory rose by 6 MB in the first 70 minutes and then stayed at 214.1 MB for 90 minutes. Near minute 160 it rose by 3.4 MB, while other programs were being built on the computer, and it had fallen by 1 to 2 MB at the end. It is still 8.5 MB above minute 10, so the budget of no growth is not met to the letter. GDI and USER objects did not grow. The working set says little here: it fell from 169 to 37 MB, most likely because the computer ran short of memory and Windows trimmed it.

## Where the time goes

`blood profile --sample` answers "CPU sampling is only supported on macOS and Linux", so on Windows the parts were timed one by one, in a release build.

| Part | Time | How often |
|---|---|---|
| Process list | 10.3 ms, now 6.5 ms | 2 s |
| Network counters | 0.5 ms | 1 s |
| Disk counters, volumes | 0.2 ms each | 1 s, 10 s |
| CPU | 0.02 ms | 1 s |
| GPU | 526 ms, of which 500 ms is waiting | 2 s |
| Drawing one page, without the graphics driver | 0.02 to 0.4 ms | on every new reading |

The largest cost was the process list. It opened every process every two seconds to read a command line and a user that never change; they are now read once per process (#16). About 5 ms of what is left is the one system call that lists the processes. Nothing else was worth changing.

## Minimised window

The app keeps sampling, because the histories must stay complete, and it keeps drawing too. The UI library drops the Windows message that says a window was minimised and has no field for it, so the app cannot know. The price is small: a minimised Overview took 41.1 million cycles per second and a visible one 38.3, so minimising saves nothing; CPU time was 0.57% and 1.41% of a core in those runs (30 seconds each). Drawing is at most 0.4% of a core. A workaround would have to guess from the window's position, so there is none until the library reports it.

## Sleep, displays and devices

Nothing was unplugged for this. The scenarios are covered by tests that draw every page after a two-hour sleep, a clock of the readings that goes back an hour, devices that disappear, the same devices back with other counters, and at pixel scales 1, 1.5 and 2 (#18). None of them traps, and no jump is shown as a rate.

What only real hardware can show is the checklist below. On 2026-12-31 steps 3, 8 and 9 were done on the measured computer, by a script:

| Step | Result |
|---|---|
| 3, display scale 100%, 150%, 100% | All nine pages were sharp and nothing was cut off at 150%. Clicks on eight page buttons opened the right pages. |
| 8, minimise and restore | No gap in the CPU chart, after 40 seconds and not a full minute |
| 9, close | 247 and 262 ms, exit code 0 |

**Steps 1, 2, 4, 5, 6 and 7 were not done**: sleep and wake, two displays, a USB drive, and losing the network.

### Manual checklist, about ten minutes

Open Resource Viewer and choose the 1 minute range. After every step the window must still be open and its values must move. Write down anything else, with the page and the time.

| | Do | Must happen | Write down |
|---|---|---|---|
| 1 | On the CPU page, put the computer to sleep for a minute and wake it | Values are back within 5 seconds, with a gap and no spike in the chart. "Stale" may show for a moment | Seconds until values move |
| 2 | Look at Disk, Network and GPU after waking | The same devices as before, and no huge rate | Any missing device |
| 3 | In Windows, change the display scale (100% to 150%) and change it back | Text stays sharp, nothing is cut off, clicks hit what they point at | Page with a fault |
| 4 | With two displays, drag the window from one to the other and back | The same | Scale of each display |
| 5 | On the Disk page, plug in a USB drive, wait 15 seconds, choose it, remove it safely | It appears and disappears; the page goes back to another disk | Seconds until it appears |
| 6 | Plug the same drive in again | It is back, with no spike | Highest rate shown |
| 7 | On the Network page, choose your adapter, turn it off (flight mode or its switch) and on again | The page says that it is not listed or not connected, then its rates return | Seconds until rates return |
| 8 | Minimise for a minute and restore | The chart has no gap for that minute | Any gap |
| 9 | Close the window | It closes within a second | |

## Accessibility

- **Keyboard:** Tab reaches every control on all nine pages, and each has a name and a visible focus ring. A test checks this (#18). In the process table the arrow keys move the selection.
- **Dialog:** the terminate dialog now covers the whole window. Before, Ctrl or Cmd + 1-9 still changed the page behind it (#17).
- **Contrast:** a test checks the colours of both themes.
- **Reduced motion:** the setting stops the switch from sliding and the wheel from gliding, and is off by default. It does not follow the setting of the system.
- **Scrolling:** a page scrolls only with the wheel, because the library offers nothing else. Up to 64 logical cores no page needs it at 800x560. With 128 cores the CPU page is 211 points too tall there; its last cores then need the wheel or a larger window.
- **Screen readers:** the app describes itself to Windows and macOS. `ui` 0.0.28 has **no screen reader support on Linux**. Neither Narrator nor VoiceOver was tried; the tests check what the app tells them.

## Sanitizers

`blood test --asan` is not usable on Windows with Blood 0.0.28:

- Tests end with exit code 53, "DLL not found", until the folder with LLVM's `clang_rt.asan_dynamic-x86_64.dll` is on `PATH`. With it, 7 of the 26 sampler tests run and pass; the other 19 still do not start.
- The desktop app does not link: `malloc` and `free` are defined both by the sanitizer and by the C runtime.

The console probe does build and run with `--asan`. It read every metric with the real Windows collectors, 62 rounds in a row, and the sanitizer reported nothing. **There was no run on Linux**: no Linux computer was used.

## Tests that depend on the clock

Some tests use real time, so a very busy computer could fail them without a fault in the app:

- The sampler's lane tests run the real threads against the real clock. They expect, among other limits, that the lanes stop within 300 ms, that a paused sampler stays silent for 150 ms and that the first reading comes within 500 ms after it.
- The terminate test waits up to 5 seconds for the answer from the other thread.

Two runs of the whole suite with `BLOOD_NO_VERDICT_CACHE=1` and `BLOOD_JOBS=6` passed 313 of 313 tests each. They ran before #18 added its last two tests. No failure was seen, which does not prove that none can happen.
