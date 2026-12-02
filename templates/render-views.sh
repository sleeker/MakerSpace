#!/usr/bin/env bash
# ============================================================================
# render-views.sh — Render the three mandatory OpenSCAD views to static PNGs:
#   1. cad/assembled.scad   -> renders/assembled.png   (3D isometric)
#   2. cad/exploded.scad    -> renders/exploded.png    (3D isometric)
#   3. cad/flat_layout.scad -> renders/flat_layout.png (Top-down orthographic)
# ============================================================================
set -euo pipefail

CAD_DIR="${1:-cad}"
OUT_DIR="${2:-renders}"
IMG_SIZE="${IMG_SIZE:-1600,1200}"
COLORSCHEME="${COLORSCHEME:-Tomorrow}"

if ! command -v openscad >/dev/null 2>&1; then
  echo "Error: 'openscad' CLI not found on PATH." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

render_iso() {
  local src="$1"
  local dst="$2"
  echo "[Render 3D]   $src -> $dst"
  openscad --hardwarnings \
    --autocenter --viewall \
    --imgsize="$IMG_SIZE" \
    --colorscheme="$COLORSCHEME" \
    --camera=0,0,0,55,0,35,0 \
    -o "$dst" "$src"
}

render_top() {
  local src="$1"
  local dst="$2"
  echo "[Render Flat] $src -> $dst"
  openscad --hardwarnings \
    --autocenter --viewall \
    --projection=o \
    --imgsize="$IMG_SIZE" \
    --colorscheme="$COLORSCHEME" \
    --camera=0,0,0,0,0,0,0 \
    -o "$dst" "$src"
}

missing=0
for required in assembled.scad exploded.scad flat_layout.scad; do
  if [[ ! -f "$CAD_DIR/$required" ]]; then
    echo "Error: Required model '$CAD_DIR/$required' not found." >&2
    missing=1
  fi
done

if [[ "$missing" -ne 0 ]]; then
  exit 1
fi

render_iso "$CAD_DIR/assembled.scad"   "$OUT_DIR/assembled.png"
render_iso "$CAD_DIR/exploded.scad"    "$OUT_DIR/exploded.png"
render_top "$CAD_DIR/flat_layout.scad" "$OUT_DIR/flat_layout.png"

echo "Done! Rendered 3 static views in '$OUT_DIR/'."
