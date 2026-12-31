# Third-party notices

Resource Viewer is under the MIT License (`LICENSE`). The packages also ship, or are built from, the work below. The full texts are in the `licenses` folder of every package (`packaging/licenses` in the repository).

No fonts are shipped: the app uses the fonts of the system.

## Every package

| Component | What is shipped | Licence | Text |
|---|---|---|---|
| [Blood](https://github.com/anomalyco/blood) 0.0.28, Copyright (c) 2026 Anomaly | Its runtime, standard library and `ui` library, compiled into the app | MIT | `blood-LICENSE.txt` |
| Works that Blood includes or derives from (FDLIBM, Unicode data, Zstandard, libdeflate, Żmij, Dragonbox, wayland-protocols and others) | The parts the compiler puts into the app | As listed by Blood | `blood-THIRD-PARTY-NOTICES.md`, `UNICODE-LICENSE.txt` |
| `apps/bpm` of Blood, Copyright (c) 2026 Anomaly | Process table decoders adapted in `packages/processes` | MIT | `blood-LICENSE.txt` |

## Windows

| Component | What is shipped | Licence |
|---|---|---|
| Microsoft Visual C++ runtime, Copyright (c) Microsoft Corporation | `vcruntime140.dll`, unchanged, next to the program | [Visual Studio licence terms](https://visualstudio.microsoft.com/license-terms/), as redistributable code |

## Linux

| Component | What is shipped | Licence | Text |
|---|---|---|---|
| [wgpu-native](https://github.com/gfx-rs/wgpu-native) v29.0.1.1, Copyright (c) 2021 The gfx-rs developers | `libwgpu_native.so`, unchanged | MIT or Apache-2.0 | `wgpu-native-LICENSE-MIT.txt`, `wgpu-native-LICENSE-APACHE.txt` |
| The Rust crates inside it | The same file | Per crate | `wgpu-native-crates.txt` |

The AppImage also starts with the [type2-runtime](https://github.com/AppImage/type2-runtime/tree/20251108) 20251108 executable:

| Component | Licence | Text |
|---|---|---|
| type2-runtime, Copyright (c) 2004-23 probonopd | MIT | `appimage-runtime-LICENSE.txt` |
| musl libc, linked statically | MIT | `appimage-musl-COPYRIGHT.txt` |
| libfuse, linked statically; its source and the build scripts of the runtime are public at the links above and at [libfuse](https://github.com/libfuse/libfuse) | LGPL-2.1 | `appimage-libfuse-LGPL2.txt` |
| squashfuse | BSD-2-Clause | `appimage-squashfuse-LICENSE.txt` |
| Zstandard | BSD | `appimage-zstd-LICENSE.txt` |
| zlib | zlib | `appimage-zlib-LICENSE.txt` |

The other libraries the Linux build uses (Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig, D-Bus, the Vulkan loader and driver) come from your system and are not shipped.

## macOS

Only what is listed under "Every package". The system frameworks are not shipped.
