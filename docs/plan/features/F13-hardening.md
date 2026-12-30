# F13 Hardening

**Goal:** meet the budgets in `architecture.md` and fix what long runs reveal.

**Owns:** `tools/perf/**`, `docs/performance.md`. Fixes in other packages go in separate small pull requests.

## Steps

1. Write a script that starts the release build, measures CPU, memory, handles and exit time, and prints JSON. The normal run takes about a minute; the soak is a separate option.
2. Run a one-hour soak on Windows. Compare minutes 10 and 60.
3. Profile with `blood profile`. Fix the largest costs first.
4. Reduce drawing when the window is minimised.
5. Test sleep and resume, a display scale change, unplugging a USB drive and disabling a network adapter.
6. Accessibility: full keyboard use, names for controls, contrast in both themes, reduced motion. `ui` has no screen reader support on Linux; document it.

## Acceptance

- [ ] Every budget is met, or `docs/performance.md` records the measured value and the reason.
- [ ] No growth in memory or handles during the soak.
- [ ] No trap in any scenario from step 5.
- [ ] A sanitizer test run (`blood test --asan`) is clean on Linux, or its limits are documented.
