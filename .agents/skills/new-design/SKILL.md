---
name: new-design
description: >-
  Scaffold and build a new physical Design project in /home/stark/Projects/<DesignName>
  with the workshop git submodule, parametric OpenSCAD build environment, three required
  models and static PNG renders (assembled, exploded, flat-laid), STL/DXF exports,
  private GitHub repository sync, and automatic workshop wiki/catalog updates.
  Activate whenever the user asks to start a new Design or build project.
---

# Start a New Design Project

Follow this end-to-end procedure whenever the user asks to start a new Design in `MakerSpace`.

## Step 1: Scaffold the Local Project

Run the scaffold script from `/home/stark/Projects/MakerSpace`:

```bash
./scripts/new-design.sh "<DesignName>"
```

This creates `/home/stark/Projects/<DesignName>` locally with:
- Git initialized on `main`
- `workshop/` added as a git submodule (`https://github.com/sleeker/workshop.git`, checked out on `main`)
- Project `AGENTS.md` (workshop constraints, 3-model OpenSCAD + PNG rule, BOM generation, automatic wiki/catalog updates, GitHub upload/sync)
- `.agents/skills.json` pointing to `workshop/skills`
- `scripts/export-cad.sh`, `scripts/render-views.sh`, `scripts/sync-workshop.sh`, `scripts/publish-github.sh`
- `cad/`, `renders/`, `exports/stl/`, `exports/dxf/`, `BOM.md`, `README.md`

## Step 2: Consult the Workshop Knowledge Base First

Before writing OpenSCAD code, read the relevant files inside `/home/stark/Projects/<DesignName>/workshop/`:
- `machines/bambu-lab-a1.md` (`256 × 256 × 256 mm` FDM)
- `machines/lowrider-v4-cnc.md` (`1200 × 2400 mm` CNC sheet)
- `materials/reference-tolerances.md`
- `workshop-skills/README.md`, `services/`, `suppliers/`
- `wiki/README.md` and any relevant `wiki/topics/` or `wiki/projects/` pages

## Step 3: Build the OpenSCAD Environment & Three Required Models

In `/home/stark/Projects/<DesignName>/cad/`:

1. **`cad/params.scad`**: Centralize all user-facing dimensions, `sheet_thickness`, `joint_clearance`, `print_clearance`, fastener sizes, and colors. Import `../workshop/scad-libs/workshop.scad`.
2. **Part modules** (`cad/parts.scad` or individual `cad/print_<part>.scad` & `cad/cnc_<part>.scad`):
   - Import `../workshop/scad-libs/fasteners.scad` and `../workshop/scad-libs/cnc_helpers.scad` as needed.
   - Include dogbone/T-bone corner reliefs on all internal CNC joinery.
   - Call `assert_fits_bambu_a1([x, y, z], "name")` or `assert_fits_lowrider_v4([x, y, z], "name")` on every fabricated part.
3. **Three Required View Models**:
   - **`cad/assembled.scad`**: Full assembled design in its working orientation with distinct, readable part colors.
   - **`cad/exploded.scad`**: Exploded assembly view separating parts cleanly along assembly axes so every joint, tab, and fastener relationship is clear.
   - **`cad/flat_layout.scad`**: All fabricated parts laid flat on the XY plane (`z = 0`), clearly spaced/nested for CNC cutting and/or 3D printing inspection.

## Step 4: Render Static Pictures & Export Manufacturing Files

Run from `/home/stark/Projects/<DesignName>`:

```bash
./scripts/render-views.sh
./scripts/export-cad.sh
```

Verify:
- Zero OpenSCAD errors or failed assertions (`--hardwarnings`).
- `renders/assembled.png`, `renders/exploded.png`, and `renders/flat_layout.png` exist and are non-empty. Inspect them (e.g., via `read_file`) to visually verify geometry, framing, exploded spacing, and flat layout!
- `exports/stl/*.stl` and `exports/dxf/*.dxf` are generated for all printable/CNC parts.
- `README.md` embeds all three static pictures.

## Step 5: Generate the Bill of Materials (`BOM.md`)

Once the OpenSCAD models and exports are finalized, generate a complete `BOM.md` in `/home/stark/Projects/<DesignName>/BOM.md` directly from the `.scad` parameters and part list (replacing all starter `TBD` rows):
- **3D Printed Parts (Bambu Lab A1)**: part name, `exports/stl/<part>.stl` link, quantity, recommended filament (PLA/PETG/TPU), layer height/walls/infill, and orientation notes.
- **CNC Sheet Parts (LowRider v4 CNC)**: panel name, `exports/dxf/<panel>.dxf` link, quantity, stock material & nominal thickness, `X × Y` dimensions (`mm`), target endmill (`6.35 mm` / `3.175 mm`), and sheet count (`1200 × 2400 mm`).
- **Third-Party Fabricated Parts** *(when used)*: part name, DXF/file link, material & thickness, and service provider from `workshop/services/`.
- **Purchased Hardware, Fasteners & Components**: bolts, nuts, heat-set inserts, bearings, wood screws, extrusions, electronics, and finishes with exact quantities and preferred suppliers from `workshop/suppliers/`.

## Step 6: Update Workshop Wiki & Catalogs + Upload Project to GitHub

1. Create or update `/home/stark/Projects/<DesignName>/workshop/wiki/projects/<design-slug>.md` with the design overview, key parameters, machine allocation, and any lessons learned.
2. If any reusable topic knowledge, new skills, suppliers, machines, services, or tolerances came up, update the corresponding files in `workshop/` and `workshop/wiki/README.md` + `workshop/wiki/log.md`.
3. Sync the `workshop` submodule:
   ```bash
   cd /home/stark/Projects/<DesignName>
   ./scripts/sync-workshop.sh "Add <DesignName> project notes to workshop wiki"
   ```
4. **Upload the completed local project to GitHub** (creates the private `sleeker/<repo-name>` repo if not yet created, commits all files, and pushes `main` — pass `--public` only if requested):
   ```bash
   cd /home/stark/Projects/<DesignName>
   ./scripts/publish-github.sh "Initial <DesignName> OpenSCAD models, renders, exports, and BOM"
   ```
5. Also pull the latest `workshop` commit into `/home/stark/Projects/MakerSpace` (`git -C /home/stark/Projects/MakerSpace/workshop pull --ff-only`) so `MakerSpace` stays current.
