# F12 Settings

**Goal:** a small settings page saved between runs.

**Owns:** `packages/settings/**`, `apps/desktop/views/settings.blood` and its tests

## Settings

Theme (dark, light), fast sampling interval (500 ms, 1 s, 2 s, 5 s), default chart range, bytes or bits for network, reduced motion, last window size and page.

## Steps

1. Save JSON with a `version` field in `%APPDATA%\ResourceViewer`, `$XDG_CONFIG_HOME/resource-viewer` (or `~/.config`), or `~/Library/Application Support/ResourceViewer`.
2. Write to a temporary file in the same folder, then rename it.
3. A missing file means defaults. A damaged file is renamed to `.bad` and defaults are used, with a notice in the page.
4. Clamp values out of range. Keep a file from a newer version unchanged and run with defaults.
5. Apply changes immediately. Wait 500 ms after the last change before saving.

## Acceptance

- [ ] Tests in memory cover missing, damaged, old, newer and read-only files.
- [ ] Changing the interval affects lanes without a restart.
- [ ] Settings survive a restart on Windows.
- [ ] No setting causes a network request.
