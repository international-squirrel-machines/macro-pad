# Output reproduction

This device was migrated from [`1e7f6c93bb9fa88a6060b67d5cb8532861da5914`](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/macro-pad).

The device-specific generator lives in `scripts/build_macro_pad.py`. It regenerates the board, schematic, project, Gerber and drill archive, BOM, and placement CSV with KiCad 8, and can be paired with the Pico SDK firmware build and OpenSCAD STL export. The shared build-tools checkout supplies `ism_hw` and the keyboard schematic routine that the macro pad reuses. The source STEP exporter writes bounding-box placeholders with a single Cartesian point; the migration preserves those files as mechanical scaffolds.

For a local Linux regeneration, use KiCad 8 and its Python bindings. Check out the KiCad library at `c09acb1486e86010893a5bd4de3c2aac1ee1a7aa` in `.deps/library` and the hardware build tools at `cf237e4fbd8536b27fb758d7e5fcc7f42bb33cb6` in `.deps/build-tools` from the corresponding [organization repositories](https://github.com/international-squirrel-machines). Run `sudo /usr/bin/python3 -B .deps/build-tools/scripts/prepare_kicad_symbols.py /usr/share/kicad/symbols` on a dedicated build environment if its KiCad libraries use multiline pin tokens.

```bash
ln -s "$PWD/.deps/library/common" common
ln -s "$PWD/common" .deps/build-tools/common
PYTHONPATH="$PWD/.deps/build-tools/scripts" /usr/bin/python3 scripts/build_macro_pad.py
bash shell/export.sh
```
