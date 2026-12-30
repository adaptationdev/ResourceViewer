# F11 Sensors

**Goal:** temperatures where a normal user can read them, and battery state.

**Owns:** `packages/sensors/**`, `apps/desktop/views/sensors.blood` and its tests

## Steps

1. Linux temperatures: `/sys/class/hwmon/hwmon*/temp*_input` in thousandths of a degree, with `temp*_label` when present. `hwmonN` numbers change between boots, so label by device name.
2. Linux battery: `/sys/class/power_supply`. Devices expose either `energy_*` or `charge_*`. Ignore mouse and keyboard batteries (`scope` = `Device`).
3. Windows battery: `GetSystemPowerStatus`; 255 means unknown and 128 means no battery. An unknown AC state maps to `charging: None` (the contract made it `Option<bool>`); no battery means no `Battery` at all.
4. macOS battery: IOKit power sources, releasing every object.
5. Windows and macOS CPU temperatures have no public unprivileged API. Return an empty list and explain it in the view. Do not bundle a kernel driver.

## Acceptance

- [ ] A desktop PC without battery shows no battery card and no error.
- [ ] Fixtures cover both Linux battery styles, missing labels and an unreadable sensor.
- [ ] Readings outside -50 to 150 degrees are discarded as invalid.
- [ ] The view explains missing temperatures on Windows and macOS.
