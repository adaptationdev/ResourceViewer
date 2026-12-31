# rv.sensors

The battery and the temperatures that the system gives to a normal program. No administrator rights, no drivers.

| OS | Battery | Temperatures |
|---|---|---|
| Linux | `/sys/class/power_supply` | `/sys/class/hwmon` |
| Windows | `GetSystemPowerStatus` | none: no documented call gives the CPU temperature |
| macOS | IOKit power sources (`IOPSCopyPowerSourcesInfo`) | none: no public call gives the CPU temperature |

An empty list with no battery is a correct reading. A read that failed is always an error. The details and the sources of every constant are at the top of `linux.blood`, `windows.blood` and `darwin.blood`.

## Rules

- A temperature outside -50 to 150 degrees Celsius is dropped. An unreadable sensor drops only itself.
- A Linux label is `chip channel @ place`, for example `nvme Composite @ 0000:01:00.0`. The place is the device that carries the sensor, so a label keeps its history when another sensor disappears.
- `Battery.ratio` is not optional. A battery whose level is unknown is `Malformed`: a number would be invented, and `None` would claim that there is no battery.
- Several Linux batteries are added by energy, never by averaging percentages.
- `charging` is `Some(false)` for a full battery on mains power too. It does not mean "running on the battery".
- `remaining_s` is the time until empty, never the time until full.
- Mouse, keyboard and headset batteries are ignored. Serial numbers, manufacturers and models are never read.

## Not covered

Linux and macOS code is tested with fixtures and cross-lowered. It has not been run on those systems.
