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
8. ~~Add CI for pull requests~~ **Removed by the owner (2026-12-30): no GitHub Actions, to avoid billing.** Verification is `tools/verify.ps1` / `tools/verify.sh` on each OS before every pull request, plus cross-lowering. The workflow as written (runners `windows-2025`, `ubuntu-24.04`, `macos-15`; Blood 0.0.28 from the official installers checked against `SHA256SUMS.txt`; actions pinned by SHA) is preserved in git history at commit `5e8ef15` if it is ever wanted back.

## Acceptance

- [x] `tools/verify.ps1` passes from a fresh clone.
- [ ] ~~CI is green on all three OSes~~ Waived by the owner: no CI. Linux and macOS are verified only when someone runs `tools/verify.sh` there; record who did.
- [x] The desktop app opens on Windows and every sidebar entry shows its stub.
- [x] A test proves that messages from two different views reach the right `on`.
- [x] Trial run: two worktrees edit two different collectors and both merge with no conflict.
- [x] A fresh reviewer session reviewed the contract; its findings 2 and 3 (uninspectable processes, unknown swap) were fixed before the freeze. It is now frozen.
