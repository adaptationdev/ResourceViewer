# F07 UI shell and widgets

**Goal:** the window, sidebar, theme and reusable chart widgets.

**Owns:** `packages/widgets/**`, `apps/desktop/main.blood`, `apps/desktop/shell.blood`, `apps/desktop/shell_tests.blood`

## Widgets

| Widget | Behaviour |
|---|---|
| `line_chart` | up to 240 points, gaps for `None`, fixed or automatic scale, optional second series |
| `spark` | small chart without labels |
| `stat` | title, main value, secondary text |
| `usage_bar` | ratio with warning and danger limits |
| `metric_state` | draws loading, unavailable or stale in one consistent way |
| `format` | bytes, bytes/s, percent, duration; pure and tested |

## Steps

1. Use `ui.kit` and `ui.tokens` first. Load the `dataviz` skill before drawing charts.
2. Draw lines with `v.canvas` and fills with `v.tris`. Use tabular digits so numbers do not move.
3. Automatic scales grow at once and shrink slowly, using round steps.
4. Connect the main loop: lanes, channel, `Store`, `invalidate` on change.
5. Navigation by mouse, by keyboard (Ctrl or Cmd with 1-9) and with visible focus.
6. Support dark and light themes, and a minimum window size of 800x560.
7. If the window cannot open, print a useful message and exit 2.

## Acceptance

- [ ] `ui.FakeShell` tests cover navigation, a full chart, an empty chart and all four states.
- [ ] `Ctx.dropped()` is zero for a 600-point history.
- [ ] Every chart also shows its current value as text; colour is never the only signal.
- [ ] Screenshots on Windows: dark, light, minimum size and 150% scaling.
- [ ] Closing the window ends the process in under 1 s.
