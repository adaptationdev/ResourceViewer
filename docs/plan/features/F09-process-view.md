# F09 Process view

**Goal:** a fast table of processes with sorting, search, details and terminate.

**Owns:** `apps/desktop/views/processes.blood` and its tests

## Steps

1. Columns: name, pid, CPU, memory, threads, user, state. Use a virtual list so only visible rows are built.
2. Sort by any column with pid as tie-breaker, so rows do not jump. Keep the selection by `ProcessId`, not by row.
3. Search name, command and pid as the user types.
4. Side panel: command, parent, start time and a CPU spark for the selected process.
5. Terminate: a dialog shows the name and pid and warns that unsaved work is lost. Cancel has the initial focus.
6. Run the action outside the UI thread. Show success, denied or gone. Do not remove the row until a reading confirms it.

## Acceptance

- [ ] A test with 2,000 fake processes builds only visible rows.
- [ ] Selection survives refresh and sorting; when the process ends, the panel says so.
- [ ] Reusing a pid with another start time does not keep the old selection.
- [ ] Terminate needs explicit confirmation and works by keyboard.
- [ ] Manual test on Windows: terminate a test child process that you started.
