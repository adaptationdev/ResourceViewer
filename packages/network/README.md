# rv.network

Cumulative received and sent bytes per interface, its link state, and whether it is the loopback.

`Live.read` returns raw counters. `rv.core.per_second` turns two readings into a rate. Interfaces are never added together: a VPN and the adapter under it carry the same traffic, so a view should pick one. No IP address, MAC address or Wi-Fi name is read into a result or printed.

## Sources

| OS | Counters | Link | Loopback |
|---|---|---|---|
| Linux | `/proc/net/dev` | `/sys/class/net/<name>/operstate` | `/sys/class/net/<name>/type` is 772, else the name is `lo` |
| Windows | `GetIfTable2` | `OperStatus` | `Type` is 24 |
| macOS | `sysctl NET_RT_IFLIST2` | `IFF_UP` with `IFF_RUNNING` | `IFF_LOOPBACK` |

## Names

The sampler pairs two readings by name, so a name is unique in a reading and stable while the interface keeps it.

- Linux and macOS use the kernel's interface name. A repeated name fails the reading as `Malformed`. A name that is not UTF-8 keeps its ASCII and writes the other bytes as `\xNN`.
- Windows uses the alias shown in Network Connections. If two rows share an alias, both get ` #<interface index>` added, whatever their order. A row with no alias is `interface #<interface index>`. If names still repeat, the reading is `Malformed`.
- A renamed interface looks like one interface leaving and another arriving: a gap, not a wrong rate.

## Windows

Rows with the `FilterInterface` flag are left out. They are filter drivers stacked on an adapter and repeat its traffic. VPN, virtual and disconnected adapters stay.

`MIB_IF_ROW2` also holds physical addresses and GUIDs. Only the fields in `WIN_SPANS` are copied out of the system's table.

Windows does not count loopback traffic: the row exists, and its counters read zero whatever is sent. A view should not present that as an idle loopback.

## macOS

For programs that are not part of macOS, XNU cuts both byte counters to 32 bits and rounds them down to 1024, although the fields are 64-bit. They wrap every 4 GiB, which gives one gap in the rate. A rate above 4 GiB per reading interval would be reported too low; at one reading per second that is 34 Gbit/s.

The interface list has flags, not a link state. An adapter with no cable can still be `Up`.

This path has been type-checked, cross-lowered and tested on fixtures, never run on a Mac. The same is true of the Linux path on Linux.
