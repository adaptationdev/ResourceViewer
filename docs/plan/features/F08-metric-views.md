# F08 Metric views

**Goal:** Overview, CPU, Memory, Disk and Network pages.

**Owns:** `apps/desktop/views/{overview,cpu,memory,disk,network}.blood` and their tests

## Pages

- **Overview:** one card per metric with a value and a spark. A card opens its page.
- **CPU:** model, total chart, and one small chart per core.
- **Memory:** used-over-time chart, used/available/cached, and swap when it exists.
- **Disk:** read and write rate per device, and a usage bar per volume.
- **Network:** interface picker, receive and send chart. The default is the busiest non-loopback interface.

All charts share a 1, 5 or 10 minute range.

## Steps

1. Build each page against a fixed fake `Store`, then connect the live one.
2. Put only UI choices (selected interface, range) in view state. Data stays in `Store`.
3. Do not compute rates in a view. If one is missing, it belongs to F06.

This may be split into two worktrees: overview+cpu+memory, and disk+network.

## Acceptance

- [ ] Each page has tests for loading, value, unavailable and stale.
- [ ] CPU stays usable with 1, 8 and 64 cores.
- [ ] Removing the selected disk or interface falls back cleanly.
- [ ] Values shown on Windows agree with Task Manager. Attach both screenshots.
