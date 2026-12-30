# F03 Disk activity and volumes

**Goal:** bytes read and written per physical disk, and used space per volume. Two services because they run in different lanes.

**Owns:** `packages/disk/**`

## Steps

1. Linux activity: `/proc/diskstats`. Its sectors are always 512 bytes. Keep whole devices; skip partitions, `loop` and `ram`, so nothing is counted twice. Decide how to treat `dm-*` and `md*` and test it.
2. Linux volumes: `/proc/self/mountinfo` plus `statvfs`. Decode octal escapes in paths. Skip pseudo and network filesystems and repeated devices.
3. Windows activity: open `\\.\PhysicalDriveN` with zero desired access and use `IOCTL_DISK_PERFORMANCE`. First prove this works without administrator rights. If not, use PDH.
4. Windows volumes: fixed and removable drives only. An empty card reader must not show a dialog or an error.
5. macOS activity: IOKit statistics. Release every IOKit and CoreFoundation object. Volumes: `getfsstat` with `MNT_NOWAIT`.

## Acceptance

- [ ] Writing a 1 GiB file with a flush raises the matching device counter by about 1 GiB on Windows and Linux.
- [ ] Volume totals match Explorer, `df -B1` and macOS `df -k`.
- [ ] A disconnected drive or a denied device drops one entry, not the whole reading.
- [ ] Runs as a normal user on Windows.
