#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
device="macro-pad"
source="$root/.deps/source"
artifact_dir="$root/artifacts"
mkdir -p "$artifact_dir"
git -C "$root" rev-parse HEAD > "$artifact_dir/destination-revision.txt"
git -C "$source" rev-parse HEAD > "$artifact_dir/source-revision.txt"

# Give the independently checked out libraries the paths the source helpers expect.
ln -sfn "$root/.deps/library/common" "$root/common"
ln -sfn "$root/common" "$root/.deps/build-tools/common"

build() {
  local project="$1"
  local generator="$2"
  local label="$3"
  local helpers="$4"
  local output="$artifact_dir/$label"
  mkdir -p "$output"

  # Build in fresh locations and require regeneration of every published artifact.
  rm -f "$project"/kicad/{erc,drc}.rpt \
    "$project"/kicad/ism-macropad.kicad_{pcb,sch,pro} \
    "$project"/fab/{BOM.csv,ism-macropad-cpl.csv,ism-macropad-gerbers.zip} \
    "$project"/shell/*.{stl,step}
  PYTHONPATH="$helpers" /usr/bin/python3 "$generator" 2>&1 | tee "$output/generator.log"
  cp "$project"/kicad/{erc,drc}.rpt "$project"/kicad/ism-macropad.kicad_{pcb,sch,pro} "$output/"
  cp "$project"/fab/{BOM.csv,ism-macropad-cpl.csv,ism-macropad-gerbers.zip} "$output/"

  bash "$project/shell/export.sh"
  for part in case_bottom case_plate case_top_frame; do
    test -s "$project/shell/$part.stl"
    test -s "$project/shell/$part.step"
    cp "$project/shell/$part.stl" "$project/shell/$part.step" "$output/"
  done

  cmake -S "$project/firmware" -B "$root/.deps/build-$label" -G Ninja -DPICO_BOARD=pico \
    -DCMAKE_C_FLAGS="-ffile-prefix-map=$project=/device" \
    -DCMAKE_CXX_FLAGS="-ffile-prefix-map=$project=/device"
  cmake --build "$root/.deps/build-$label" --target ism_macropad
  test -s "$root/.deps/build-$label/ism_macropad.uf2"
  cp "$root/.deps/build-$label/ism_macropad.uf2" "$output/"
  file "$output/ism_macropad.uf2"
  sha256sum "$output/ism_macropad.uf2"
}

build "$source/$device" "$source/scripts/build_macro_pad.py" source "$source/scripts"
build "$root" "$root/scripts/build_macro_pad.py" destination "$root/.deps/build-tools/scripts"

/usr/bin/python3 "$root/.github/compare-parity.py" "$artifact_dir/source" "$artifact_dir/destination"
