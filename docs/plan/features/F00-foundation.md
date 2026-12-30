# F00 Foundation

**Wave 0. One agent, main checkout. Blocks everything.**

**Goal:** a workspace where every later feature already has its own folder, stub and connection, so parallel agents do not meet in shared files.

**Owns:** the whole repo.

## Steps

1. Get the owner's answers to the open questions in `../README.md`. Create the GitHub repo with the `new-repo` skill. Commit the plan first.
2. Create `workspace.blood` with `toolchain: "0.0.28"` and the members in `architecture.md`. Add `.gitignore` (`.blood/`, `out/`, binaries) and `.gitattributes` (LF).
3. Copy `reference/core.blood.txt` and its tests to `packages/core/`.
4. For each collector package, add a manifest, a `Live` layer that fails `.Unsupported` for every OS, its empty `shareable extern service`, and one test. Include `ProcessControl` in `rv.processes`.
5. Stub `rv.sampler`, `rv.widgets` and `rv.settings` with the public signatures their feature files name.
6. Build `apps/probe`: `probe --once [--json]` prints each metric or its error. Take two readings 500 ms apart so rates can be shown. Exit 0 when a metric is unavailable; exit 1 only when the probe itself fails.
7. Build `apps/desktop`: a window with the sidebar and one stub file per view in `views/`, joined by `View.scope` and `Cmds.scope`. All `Live` layers are provided here now.
8. Write `tools/verify.ps1` and `tools/verify.sh`.
9. Add CI for pull requests: `windows-2025`, `ubuntu-24.04`, `macos-15`. Install Blood 0.0.28 with the official installer and check it against `SHA256SUMS.txt`. Run check, test, lint, build the probe and run it. Upload its output. Pin actions by commit SHA. Windows needs Clang and `lld-link`; Blood's own `tool-windows-release.yml` shows a tested setup.

## Acceptance

- [ ] `tools/verify.ps1` passes from a fresh clone.
- [ ] CI is green on all three OSes.
- [ ] The desktop app opens on Windows and every sidebar entry shows its stub.
- [ ] A test proves that messages from two different views reach the right `on`.
- [ ] Trial run: two worktrees edit two different collectors and both merge with no conflict.
- [ ] A fresh reviewer session approved the contract. It is now frozen.
