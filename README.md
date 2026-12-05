# ISM Macro Pad

USB 4×4 macro pad — RP2040 module, USB-C, MX hot-swap sockets, diode matrix.
Original International Squirrel Machines design (not QMK).

See [output reproduction](REPRODUCING.md) for the KiCad library and generator setup.

## Shared pins

- [`ism-kicad-library`](https://github.com/international-squirrel-machines/ism-kicad-library) `@03ef129` → `.deps/library` (relative `common/` / `.deps/common` symlinks)
- [`ism-hardware-build-tools`](https://github.com/international-squirrel-machines/ism-hardware-build-tools) `@c3c0c61` → `.deps/build-tools` / CI `scripts/`
- [`ism-cad-verifier`](https://github.com/international-squirrel-machines/ism-cad-verifier) `@69b12c0` → CI `tools/`

Target: **ERC 0 errors**, **DRC 0 errors**.

## Layout

| Block | Notes |
|-------|--------|
| MCU | `ISM_RP2040_Module` (pads 2–5 = ROW0–3, 7–10 = COL0–3) |
| USB | GCT USB4105-class USB-C + USBLC6-2SC6 ESD |
| Matrix | 16× MX hot-swap + 1N4148W diodes |
| PCB | ~148 × 220 mm, 4-layer (ROW In1 / COL In2 + blind vias) |

## Fab ordering

1. Regenerate the files using [the pinned generator setup](REPRODUCING.md).
2. Upload `fab/ism-macropad-gerbers.zip`
3. SMT: `fab/ism-macropad-cpl.csv` + `fab/BOM.csv`
4. `cd shell && ./export.sh` — print STLs

### Off-board BOM

- 16× MX switches + keycaps
- M2×6 screws (4×)
- USB-C cable

## Assembly

1. SMT: diodes, passives, ESD, LED, reset.
2. THT/hotswap: MX sockets, USB-C, RP2040 module.
3. Seat PCB on shell posts; screw M2; fit plate + top frame.

## Flash

```bash
cd firmware
mkdir -p build && cd build
cmake .. && make -j
# Hold BOOT, plug USB-C, copy ism_macropad.uf2 to RPI-RP2
```

VID/PID: **0x1209 / 0x000A**. Default map: F1–F16.

## Steve interface

### USB

| Item | Value |
|------|-------|
| Class | HID boot keyboard |
| VID/PID | `0x1209` / `0x000A` |
| Product | `ISM Macro Pad` |

### GPIO (module pads → GPIO)

| Signal | Pad | GPIO |
|--------|-----|------|
| ROW0–3 | 2–5 | GP0–3 |
| COL0–3 | 7–10 | GP5–8 |

### Power

- VBUS 5 V → module LDO → +3V3. USB-C CC 5.1 kΩ to GND.

### Host report tracking

The default firmware sends eight bytes: a modifier byte, a reserved byte, and six key slots. F1–F12 use usages `0x3A–0x45` and F13–F16 use `0x68–0x6B`. Empty slots are zero. The firmware publishes at most six pressed keys per snapshot.

`report_tracker.ReportTracker` accepts one raw report at a time and returns sorted function-key numbers newly pressed or released. Duplicate reports produce no changes. Invalid reports raise an error without changing the tracked keys. Call `reset()` when disconnecting to release the last known keys.

## Related

- [#9](https://github.com/squirelworks/international-squirrel-machines/issues/9)
- [ISM Keyboard](https://github.com/international-squirrel-machines/keyboard)
