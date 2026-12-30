# rv.cpu

Cumulative busy and total time per logical core, plus the CPU model.

Status: F00 stub. `Live` fails `.Unsupported` on every OS and reads nothing.

F01 (`docs/plan/features/F01-cpu.md`) implements the readers:
Linux `/proc/stat` and `/proc/cpuinfo`, Windows processor performance information,
macOS `host_processor_info`. Each decoder is a pure function over bytes with
fixture tests. Foreign symbols go in a `shareable extern service Os` here and in
`ffi.symbols` in `package.blood`.
