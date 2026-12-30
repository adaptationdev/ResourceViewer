# F05 Processes

**Goal:** list all processes the user can see, and terminate one safely.

**Owns:** `packages/processes/**`

## Steps

1. Study `apps/bpm/procs/` at tag `v0.0.28`. It already covers three OSes and is MIT licensed. Reuse decoders where they fit, keep the copyright notice in `packages/processes/THIRD_PARTY.md`, and map its types to `rv.core.Process`.
2. Fill `ProcessId.start_us` from the same source every time, so equality is exact.
3. A process that exits during the scan is skipped. One we may not inspect stays in the list with `None` fields.
4. Implement `terminate`: SIGTERM on Unix, `TerminateProcess` on Windows. Read the start time again just before acting and fail `.Gone` if it changed. On Windows check and terminate through the same handle. Refuse pid 0, 1 and 4, and our own pid.
5. Cache user names by id.

## Watch for

- `terminate` on Windows is immediate and loses unsaved work. F09 must say so.
- Names and command lines are untrusted: remove control characters before display. They can contain secrets, so never log them.

## Acceptance

- [ ] The list contains the probe itself with the correct parent and a plausible CPU time.
- [ ] A test starts a child process, terminates it, and confirms it ended.
- [ ] A stale `ProcessId` returns `.Gone` and the process survives.
- [ ] A full scan with 300+ processes takes under 100 ms on Windows. If not, record the number and the cause.
- [ ] Invalid UTF-8 or UTF-16 names do not trap.
