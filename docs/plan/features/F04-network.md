# F04 Network collector

**Goal:** received and sent bytes per interface on three OSes.

**Owns:** `packages/network/**`

## Steps

1. Linux: `/proc/net/dev`. Read up/down from `/sys/class/net/<name>/operstate`; `unknown` is normal for some devices, and the contract's `Link` enum keeps it distinct from `Down` (`rv.core.Link`). A name can be directly followed by its number after the colon.
2. Windows: `GetIfTable2`, released with `FreeMibTable` on every path. Filter layers that repeat the same adapter (filter drivers, WFP, QoS).
3. macOS: `sysctl` with `NET_RT_IFLIST2`. `getifaddrs` counters are 32-bit and wrap.
4. Mark loopback. Do not hide VPN or virtual adapters; the view decides.

## Watch for

- A total that adds a VPN and the physical adapter counts traffic twice. Expose interfaces separately and let the view pick the busiest one.
- Interfaces appear and disappear. Match by name.

## Acceptance

- [ ] Transferring a known amount over loopback on Linux CI raises its counters by at least that amount.
- [ ] A download on Windows matches Task Manager's rate within 10%.
- [ ] Decoders read message lengths safely: truncated buffers fail `.Malformed`.
- [ ] No addresses, MACs or Wi-Fi names are collected.
