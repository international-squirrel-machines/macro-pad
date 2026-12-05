# Output reproduction

This device was migrated from [`1e7f6c93bb9fa88a6060b67d5cb8532861da5914`](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/macro-pad). The output parity workflow records the exact source and destination revisions and runs the matching builds in their own checkout directories.

The workflow uses KiCad 8 to regenerate the board, schematic, project, Gerber and drill archive, BOM, and placement CSV. It runs the generator’s ERC and DRC checks, compiles `ism_macropad.uf2` with the Pico SDK revision used by the original consumer firmware workflow, and generates the STL parts with OpenSCAD. The source STEP exporter writes bounding-box placeholders with a single Cartesian point. The migration preserves those files as mechanical scaffolds.

The device-specific generator lives in `scripts/build_macro_pad.py`. The workflow pins the KiCad 8.0.9 container by digest and the organization’s KiCad library and build tools by commit. It uploads results from both checkouts as `macro-pad-cad-parity`, `macro-pad-firmware-parity`, and `macro-pad-mechanical-parity`. The shared build-tools checkout supplies `ism_hw` and the keyboard schematic routine that the macro pad reuses. STL comparison preserves exact triangle coordinates, winding, and normals as OpenSCAD can emit the same facets in a different order.

For a local Linux regeneration, use KiCad 8 and its Python bindings. Check out the KiCad library at `c09acb1486e86010893a5bd4de3c2aac1ee1a7aa` in `.deps/library` and the hardware build tools at `cf237e4fbd8536b27fb758d7e5fcc7f42bb33cb6` in `.deps/build-tools` from the corresponding [organization repositories](https://github.com/international-squirrel-machines). In CI, the shared helper normalizes whitespace in the stock KiCad pin tokens for both builds. Run `sudo /usr/bin/python3 -B .deps/build-tools/scripts/prepare_kicad_symbols.py /usr/share/kicad/symbols` on a dedicated build environment if its KiCad libraries use multiline pin tokens.

```bash
ln -s "$PWD/.deps/library/common" common
ln -s "$PWD/common" .deps/build-tools/common
PYTHONPATH="$PWD/.deps/build-tools/scripts" /usr/bin/python3 scripts/build_macro_pad.py
bash shell/export.sh
```
