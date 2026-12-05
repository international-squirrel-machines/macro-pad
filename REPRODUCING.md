# Output reproduction

This device was migrated from [`1e7f6c93bb9fa88a6060b67d5cb8532861da5914`](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/macro-pad).

The device-specific generator lives in `scripts/build_macro_pad.py`. It regenerates the board, schematic, project, Gerber and drill archive, BOM, and placement CSV with KiCad 8, and can be paired with the Pico SDK firmware build and OpenSCAD STL export. The shared build-tools checkout supplies `ism_hw` and the keyboard schematic routine that the macro pad reuses. The source STEP exporter writes bounding-box placeholders with a single Cartesian point; the migration preserves those files as mechanical scaffolds.

For a local Linux regeneration, use KiCad 8 and its Python bindings. Check out:

- [`ism-kicad-library`](https://github.com/international-squirrel-machines/ism-kicad-library) at `03ef1296e7b5082cb1ba091fed146666599f1cbb` → `.deps/library`
- [`ism-hardware-build-tools`](https://github.com/international-squirrel-machines/ism-hardware-build-tools) at `c3c0c61636a2f96c0ee50e68ff98bfe933381b8f` → `.deps/build-tools` (expose as `scripts/`)
- [`ism-cad-verifier`](https://github.com/international-squirrel-machines/ism-cad-verifier) at `69b12c03051669784ef25d67d9bab177906ffdce` → `tools/` (CI)

Use **relative** symlinks (absolute `$PWD` links break KiCad Docker bind-mounts):

```bash
ln -sfn .deps/library common
ln -sfn library .deps/common
device_gen="$(mktemp)"
cp scripts/build_macro_pad.py "$device_gen"
rm -rf scripts
ln -sfn .deps/build-tools scripts
cp "$device_gen" scripts/build_macro_pad.py
rm -f "$device_gen"
sudo /usr/bin/python3 -B scripts/prepare_kicad_symbols.py /usr/share/kicad/symbols
/usr/bin/python3 -B scripts/build_macro_pad.py
bash shell/export.sh
```
