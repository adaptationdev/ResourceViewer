# rv.memory

Total, available, cached and swap bytes.

Status: F00 stub. `Live` fails `.Unsupported` on every OS and reads nothing.

F02 (`docs/plan/features/F02-memory.md`) implements the readers:
Linux `/proc/meminfo`, Windows `GlobalMemoryStatusEx`, macOS `hw.memsize` with
`host_statistics64` and `vm.swapusage`. `available` must never exceed `total`;
that reading fails `.Malformed`. Foreign symbols go in a `shareable extern
service Os` here and in `ffi.symbols` in `package.blood`.
