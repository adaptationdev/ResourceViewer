# F14 Packaging and release

**Goal:** downloadable builds for three OSes from one version tag.

**Owns:** `.github/workflows/release.yml`, `packaging/**`, root `README.md`, `LICENSE`, `THIRD_PARTY_NOTICES.md`

| OS | v1 file | Notes |
|---|---|---|
| Windows x64 | `.zip` | icon and version data in `package.blood`; link with `/SUBSYSTEM:WINDOWS` so no console opens |
| Linux x64 | `.tar.gz`, then AppImage | must provide `wgpu-native` v29; Vulkan driver required |
| macOS arm64 | `.app` in `.zip` | needs a bundle and `Info.plist` |

## Steps

1. Linux first, because it has the largest unknown: Blood refuses `$ORIGIN` in its rpath setting. Test a launcher script or AppImage that sets the library path, on a clean Ubuntu 24.04.
2. Build with `--release` or the documented equivalent on each OS. Set `BLOOD_CPU` for older processors if the supported CPU range needs it, and document the choice.
3. Run each packaged file on a clean CI machine: the app version command everywhere, plus a window where a display is available.
4. Publish `SHA256SUMS.txt` and third-party licences.
5. Create releases as drafts. The owner publishes them.

## Owner decisions

- Code signing for Windows and macOS costs money. Without it both systems show warnings. Document them; never tell users to turn off system protection.
- The project licence.

## Acceptance

- [ ] Each package starts on a clean machine without Blood installed.
- [ ] Windows opens no console window.
- [ ] The README lists supported systems, known gaps and which UIs were visually tested.
- [ ] A test tag creates a complete draft release.
