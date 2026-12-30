# rv.disk

Cumulative bytes read and written per physical disk (`rv.disk.Live`), and size and free space per volume (`rv.disk.volumes.Live`).

`Live.read` returns raw counters. `rv.core.per_second` turns two readings into a rate. A disk or volume that cannot be read is left out and the others are still returned. When none can be read, the reading fails with the first error, or `Unsupported` when there was nothing to read. An empty list and a made-up zero are never returned.

## Sources

| OS | Disk counters | Volumes |
|---|---|---|
| Windows | `IOCTL_DISK_PERFORMANCE` on `\\.\PhysicalDriveN` | `GetLogicalDrives`, `GetDiskFreeSpaceExW`, `GetVolumeInformationW` |
| Linux | `/proc/diskstats` | `/proc/self/mountinfo`, `statvfs` |
| macOS | IOKit `IOBlockStorageDriver` statistics | `getfsstat(MNT_NOWAIT)`, then `statfs` per kept volume |

`busy_ns` is filled on Linux only, from the "milliseconds spent doing I/Os" column. That column is a 32-bit count and wraps after about 50 days of I/O; `rv.core` treats a step back as a gap.

## Windows

The drive is opened with zero desired access, which can neither read nor write it, and closed after one query. No administrator rights are needed. Drive numbers come from `QueryDosDeviceW`, because they can have holes after a disk is unplugged.

`busy_ns` is `None`. `ReadTime + WriteTime` adds up overlapping requests and passes 100%. `QueryTime - IdleTime` is close, but the two fields use clocks of different precision: on an idle disk the difference was measured moving backwards by 0.25 ms in one second, which `rv.core` would show as a gap.

Volumes: drive letters of fixed and removable drives only. `subst` letters are skipped, since they repeat a volume. `SetThreadErrorMode(SEM_FAILCRITICALERRORS)` is on while drives are read, so an empty card reader gives an error instead of a dialog, and the old mode is restored on every path. The volume label is never requested. Available space is what this user may use, which is less than the free space when a quota applies.

### Performance counting

`IOCTL_DISK_PERFORMANCE` also switches counting on: Microsoft documents it as incrementing a reference counter that enables the statistics, and `IOCTL_DISK_PERFORMANCE_OFF` as disabling the counters that earlier calls enabled. This package never sends the second one:

- The counters belong to the disk, not to the caller. Switching them off could stop the numbers of any other monitor that is running.
- Leaving them on changes no setting on disk or in the registry. The state is in the partition manager's memory and is gone after a restart.

If counting was off, the first reading starts near zero, and rates are right from the second reading on.

## Linux

Only physical whole devices are kept. Partitions, `loop`, `ram` and `zram` are skipped. So are `dm-*`, `md*`, `bcache*`, `drbd*` and an NVMe multipath head whose paths are listed: their traffic reaches the disks below, which are listed too, so keeping both would count it twice.

Volumes use a list of local file systems, not a list of exclusions. `statvfs` on a network mount whose server is gone can block, so an unknown type is left out. Bind mounts and btrfs subvolumes share a device and appear once, at the shortest path. A mount covered by a later mount is skipped, because its path leads to the other one.

`struct statvfs` is read with the 64-bit layout of glibc and musl.

## macOS

Disk images are skipped (`Physical Interconnect Location` is `File`), since their traffic reaches a physical disk. Every IOKit object and CoreFoundation reference this package owns is released on every path.

Volumes are the ones Finder shows: local, on a `/dev/` device, not hidden and not an optical disc. `/` is always kept. The hidden system volumes share its space. `getfsstat` returns cached sizes with `MNT_NOWAIT`, so each kept volume is read again with `statfs`.

Volumes are `Unsupported` on Intel Macs: the plain `getfsstat` and `statfs` symbols fill an older struct there, and the `$INODE64` names do not exist on Apple silicon.

The Linux and macOS readers were type-checked, cross-lowered and tested on fixtures. They have not been run on those systems.
