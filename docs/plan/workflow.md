# Multi-agent workflow

## Roles

- **Integrator** (one session, main checkout): creates worktrees, reviews and merges, edits shared files, updates `STATUS.md`. Writes no feature code during a wave.
- **Feature agent** (one per worktree): implements one feature file, opens one pull request.
- **Reviewer** (a fresh session): reads the diff against the feature file and tries to break it. Required for F00, F05 and any contract change.

Run three or four feature agents at a time. Suggested order for wave 1: F06, F07, F01, F05 first; then F02, F03, F04.

## Shared files, integrator only

`workspace.blood`, every `package.lock`, `packages/core/**`, `apps/probe/**`, `apps/desktop/{package,main,shell}.blood`, `.github/**`, `tools/**`, `AGENTS.md`, `docs/plan/**`. Exceptions are listed in a feature's **Owns**.

A feature agent that needs one of these writes the exact change in its pull request under **Integrator actions**.

## Worktrees

From the main checkout, after the wave's dependencies are merged:

```powershell
git switch main
git pull --ff-only
git worktree add ..\rv-worktrees\F01-cpu -b feat/F01-cpu main
```

Start one agent session inside each worktree. When merged:

```powershell
git worktree remove ..\rv-worktrees\F01-cpu
git branch -d feat/F01-cpu
```

`git worktree remove` refuses if there are uncommitted changes. Look at them; do not add `--force` by habit. After a squash merge `git branch -d` also refuses: confirm the pull request is merged, then use `-D`.

## Verify before every pull request

```powershell
blood check
blood test
blood lint
blood build rv.probe.main -o out\probe.exe
.\out\probe.exe --once
blood build rv.probe.main --emit ir --target linux-x64 -o out\ir-linux
blood build rv.probe.main --emit ir --target macos-arm64 -o out\ir-macos
```

F00 puts this in `tools/verify.ps1` and `tools/verify.sh`. `out/` is ignored by git. UI features also open the app and attach a screenshot. Cross-lowering proves types and symbols only; since there is no CI, actually running on an OS is whoever runs the script there.

## Merging

1. The agent rebases on `main`, runs `tools/verify.ps1` (Windows) or `tools/verify.sh` (Linux/macOS) on its OS, verifies, pushes and opens a pull request.
2. The diff shows the verify output for the agent's OS. There is no CI (removed by the owner to avoid GitHub Actions billing): reviewers rely on that output, and Linux or macOS changes need someone to run `tools/verify.sh` there.
3. The integrator checks that only owned paths changed, then squash-merges.
4. Other open branches rebase before their own merge.
5. At the end of a wave the integrator runs the full app from `main`, then starts the next wave.

## Contract changes

1. Stop and describe the need: which OS value does not fit, and the smallest change to `core.blood`.
2. The integrator makes the change alone in `contract/<name>` and fixes all users.
3. After merge, every active worktree rebases.

Prefer adding an optional field with a default over changing an existing one.

## Pull request template

```markdown
## Feature
F01 CPU collector

## Acceptance
- [x] each item copied from the feature file

## Ran on
Windows 11: yes. Linux: not run (no CI; say who ran `tools/verify.sh`). macOS: not run.

## Integrator actions
None

## Known gaps
None
```

## Prompts

**Foundation session** (one agent, main checkout):

```text
Read AGENTS.md and docs/plan/README.md, then implement docs/plan/features/F00-foundation.md.
Ask me the open questions in the README first. Stop when F00's acceptance list passes.
```

**Integrator, start a wave:**

```text
Act as the integrator in docs/plan/workflow.md. Check that all dependencies of wave N are
merged and main passes verification. Create the worktrees and give me the prompt for each.
```

**Feature agent** (inside its worktree):

```text
Read AGENTS.md, docs/plan/architecture.md, docs/plan/workflow.md and
docs/plan/features/FXX-name.md. Implement only that feature. Edit only the paths under Owns.
Verify, commit, push and open the pull request. Report what you did not test.
```

**Reviewer:**

```text
Review pull request #N against docs/plan/features/FXX-name.md. Look for invented values,
unguarded OS calls, wrong struct layouts, missing failure states and edits outside Owns.
Report findings; do not change code.
```

To let one session run several agents, ask explicitly: "use one subagent per worktree for wave 1".
