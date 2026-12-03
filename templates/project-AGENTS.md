# Design Project — Workshop Constraints, 3-Model OpenSCAD & Living Wiki Rules

This project builds physical parts using the hardware, libraries, and living knowledge base in `workshop/`. Write all project-specific CAD (`.scad`), static renders (`.png`), manufacturing exports (`.stl`, `.dxf`, `.svg`), and `BOM.md` files into this repository — never inside `workshop/`.

---

## 1. Mandatory Pre-Design Checks

1. **Consult Workshop Specs & Wiki First**:
   - Read `workshop/machines/bambu-lab-a1.md`, `workshop/machines/lowrider-v4-cnc.md`, `workshop/materials/reference-tolerances.md`, and `workshop/wiki/README.md` (plus relevant `workshop/wiki/topics/` pages) before sizing parts or joints.
   - Check `workshop/workshop-skills/README.md`, `workshop/services/`, and `workshop/suppliers/` when choosing fabrication approaches and compiling `BOM.md`.
2. **Enforce Machine Envelopes & Shared Libraries**:
   - **Units**: Always use **millimeters (`mm`)** and **degrees (`°`)**.
   - **Bambu Lab A1 (FDM)**: Max `256 × 256 × 256 mm`, `0.4 mm` nozzle, PLA/PETG/TPU only. Call `assert_fits_bambu_a1([x, y, z], "name")` from `workshop/scad-libs/workshop.scad`.
   - **LowRider v4 CNC**: Max `1200 × 2400 mm` sheet (`1170 × 2370 mm` net nesting area, `~80 mm` Z). Call `assert_fits_lowrider_v4([x, y, z], "name")`.
   - Reuse `workshop/scad-libs/fasteners.scad` and `workshop/scad-libs/cnc_helpers.scad`. Include dogbone/T-bone reliefs (`>= 1.08 × endmill_dia`) on all internal CNC joinery, and parameterize `sheet_thickness`.

---

## 2. Mandatory Three OpenSCAD Models & Static Pictures

Every design in this repository MUST maintain both OpenSCAD source files and up-to-date static PNG renders for **all three views**:

1. **Assembled Model**: `cad/assembled.scad` → `renders/assembled.png`
2. **Exploded View**: `cad/exploded.scad` → `renders/exploded.png`
3. **All Parts Laid Flat**: `cad/flat_layout.scad` → `renders/flat_layout.png`

After creating or editing any `.scad` file:
- Run `./scripts/render-views.sh` to regenerate all three static PNGs with `--hardwarnings` verification.
- Run `./scripts/export-cad.sh` to regenerate `exports/stl/*.stl` and `exports/dxf/*.dxf`.
- Generate/update **`BOM.md`** directly from the OpenSCAD models so it always contains a complete, accurate Bill of Materials (3D printed parts with STL links & print settings, CNC sheet parts with DXF links/dimensions/endmill/sheet count, third-party fabricated parts if any, and purchased hardware/fasteners/components with quantities and preferred suppliers from `workshop/suppliers/`).
- Keep `README.md` (embedding all three renders) up to date.

---

## 3. Automatic Living Wiki & Workshop Catalog Updates

**Applies to EVERY conversation in this project:**

Whenever a chat uncovers reusable design lessons, real-world measured dimensions/tolerances, proven joinery/wiring patterns, verified supplier SKUs, or mentions relevant new **skills, suppliers, machines, tools, bits, filaments, or third-party services**:

1. **Update the Workshop Wiki**:
   - Distill reusable cross-project lessons into `workshop/wiki/topics/<topic>.md` (using `workshop/wiki/topics/_template.md`).
   - Record project-specific decisions, measured values, and build lessons in `workshop/wiki/projects/<project-slug>.md` (using `workshop/wiki/projects/_template.md`).
   - Update `workshop/wiki/README.md` and append a dated entry to `workshop/wiki/log.md`.
2. **Update Relevant Workshop Catalogs**:
   - **Machines / Tools / Bits / Filaments** → `workshop/machines/` (and `workshop/scad-libs/workshop.scad` if envelopes change)
   - **In-House Skills** → `workshop/workshop-skills/README.md`
   - **Suppliers & Verified SKUs** → `workshop/suppliers/`
   - **Third-Party Services** → `workshop/services/`
   - **Measured Tolerances & Clearances** → `workshop/materials/reference-tolerances.md`
3. **Sync the `workshop` Submodule Cleanly**:
   - Run `./scripts/sync-workshop.sh "<short summary>"` to commit and push `workshop/` on `main` (never detached HEAD) and update this repo's submodule pointer.

---

## 4. Upload & Sync with GitHub

Keep this project uploaded and synced with its GitHub repository (`origin/main`). After initial local creation or any meaningful design iterations, render/BOM updates, or submodule syncs, run `./scripts/publish-github.sh "<short summary>"` to create the private GitHub repository (if not yet created) and push `main` to `origin/main`.
