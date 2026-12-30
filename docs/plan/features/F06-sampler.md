# F06 Sampler and history

**Goal:** run collectors in background lanes and turn raw readings into display-ready series.

**Owns:** `packages/sampler/**`

## Interface

- `Config { fast_ms, medium_ms, slow_ms, paused }`
- `run_lanes(...)`: collectors to a bounded channel, until `stop`
- `History`: fixed ring buffer of `Option<f32>`; `push`, `len`, `last`, `downsample(max_points)`
- `Store.apply(update, now_ns)`: keeps the previous reading, computes rates, stores history and the latest error per metric
- `Store` getters per metric, returning loading, value, unavailable or stale

## Steps

1. Build `History` and `Store` as pure code first, with property tests.
2. Build lanes from the pattern in `reference/live-chart-spike.blood.txt`. Schedule against deadlines, not `sleep(interval)`, so time does not drift.
3. After a sleep or a long pause, skip missed ticks and add one gap.
4. `.Unsupported` retries every 60 s; other errors retry at the normal interval.
5. Match cores, disks, interfaces and processes by identity between readings. Remove series that vanished after 10 minutes.
6. Process CPU is `cpu_ns` delta over elapsed time: 100% is one full core. Expose the core count so views can normalise.

## Acceptance

- [ ] Counter resets, device changes and clock gaps never produce a negative value, NaN or spike (property tests).
- [ ] A collector that fails or takes 5 s does not delay another lane.
- [ ] Memory stays constant after the ring buffers are full.
- [ ] Lanes stop within 300 ms of `stop` when no collector call is blocked.
- [ ] `downsample` always keeps the minimum and maximum.
