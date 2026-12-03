# MakerSpace — Project Launchpad & Workshop Rules

This workspace (`MakerSpace`) is the hub for starting new physical Design projects in Antigravity and maintaining the shared `workshop` knowledge base.

---

## 1. Starting a New Design Project

Whenever the user asks to start a new **Design** (providing a Design name and any design instructions):

1. **Bootstrap the Local Sibling Project**:
   - Run `./scripts/new-design.sh "<DesignName>"` from `/home/stark/Projects/MakerSpace`.
   - This creates `/home/stark/Projects/<DesignName>` locally, initializes Git on `main`, attaches `https://github.com/sleeker/workshop.git` as the `workshop` submodule (checked out on `main`), and installs the project's `AGENTS.md`, `.agents/skills.json`, and OpenSCAD build/export/render/publish scripts.
   - Load and follow the `new-design` skill (`.agents/skills/new-design/SKILL.md`) and `workshop-cad` skill (`workshop/skills/workshop-cad/SKILL.md`) for full build details.

2. **Consult Workshop Specs & Wiki Before Designing**:
   - Always check `workshop/machines/bambu-lab-a1.md`, `workshop/machines/lowrider-v4-cnc.md`, `workshop/materials/reference-tolerances.md`, `workshop/workshop-skills/README.md`, `workshop/services/`, `workshop/suppliers/`, and `workshop/wiki/README.md` before sizing parts, choosing joinery, or selecting materials/suppliers.
   - Use **millimeters (`mm`)** and **degrees (`°`)** everywhere, import `workshop/scad-libs/workshop.scad`, `fasteners.scad`, and `cnc_helpers.scad`, and call `assert_fits_bambu_a1()` / `assert_fits_lowrider_v4()`.

3. **Mandatory Three OpenSCAD Models & Static Pictures**:
   Every design project MUST generate both OpenSCAD source files and static PNG renders for **all three views**:
   - **Assembled Model**: `cad/assembled.scad` → `renders/assembled.png`
   - **Exploded View**: `cad/exploded.scad` → `renders/exploded.png`
   - **All Parts Laid Flat**: `cad/flat_layout.scad` → `renders/flat_layout.png`

   Keep shared dimensions/parameters in `cad/params.scad` and modular parts in `cad/parts/` (or `cad/print_*.scad` / `cad/cnc_*.scad`) so all three views stay 100% in sync with manufacturing exports.
   - Run `./scripts/render-views.sh` inside `/home/stark/Projects/<DesignName>` to render all three PNGs and verify zero OpenSCAD errors/warnings.
   - Run `./scripts/export-cad.sh` to generate manufacturing `.stl` (`exports/stl/`) and `.dxf` (`exports/dxf/`) files.
   - Embed all three static PNGs in the project's `README.md`.

4. **Generate the Bill of Materials (`BOM.md`)**:
   - Immediately after the OpenSCAD models are created (and whenever parts or parameters change), generate a complete, accurate `BOM.md` derived directly from the `.scad` models (no `TBD` placeholders).
   - Include:
     - **3D Printed Parts (Bambu Lab A1)**: part name, STL path, quantity, filament (PLA/PETG/TPU), print settings & orientation.
     - **CNC Sheet Parts (LowRider v4 CNC)**: panel name, DXF path, quantity, stock material & thickness, `X × Y` dimensions, endmill (`6.35 mm` / `3.175 mm`), and sheet count.
     - **Third-Party Fabricated Parts** (if applicable, e.g. Action Laser Cutting from `workshop/services/`).
     - **Purchased Hardware, Fasteners & Electronics**: item, spec/size, quantity, and preferred supplier from `workshop/suppliers/` (Bunnings, PLE, MSY, etc.).

5. **Upload the Completed Local Project to GitHub (Final Step)**:
   - Once the local project, OpenSCAD models, three static PNG renders, STL/DXF exports, `BOM.md`, `README.md`, and any `workshop` wiki/catalog updates are complete, run `./scripts/publish-github.sh` inside `/home/stark/Projects/<DesignName>`.
   - This commits the completed project, creates the **private** GitHub repository (`sleeker/<DesignName>`) if it doesn't exist yet, and uploads/pushes `main` to `origin/main` (pass `--public` only if the user asks for a public repo).

---

## 2. Automatic Living Wiki & Workshop Catalog Maintenance

**Applies to EVERY chat in `MakerSpace` and in any Design project:**

Whenever a conversation uncovers reusable knowledge, design decisions, measured dimensions/tolerances, build lessons, or mentions relevant new **skills, suppliers, machines, tools, bits, filaments, or third-party services**:

1. **Update the Workshop Wiki**:
   - Distill reusable cross-project lessons into `workshop/wiki/topics/<topic>.md` (following `workshop/wiki/topics/_template.md`).
   - Record project-specific design summaries, measured values, and lessons in `workshop/wiki/projects/<project-slug>.md` (following `workshop/wiki/projects/_template.md`).
   - Update the index in `workshop/wiki/README.md`.
   - Append a dated entry to `workshop/wiki/log.md`.

2. **Update Relevant Workshop Catalogs**:
   - **Machines / Tools / Bits / Filaments** → `workshop/machines/` (and `workshop/scad-libs/workshop.scad` if working envelopes change)
   - **In-House Skills** → `workshop/workshop-skills/README.md`
   - **Suppliers & Verified SKUs** → `workshop/suppliers/`
   - **Third-Party Services** → `workshop/services/`
   - **Measured Tolerances & Clearances** → `workshop/materials/reference-tolerances.md`

3. **Sync the `workshop` Submodule Cleanly**:
   - Never leave edits stranded on a detached HEAD.
   - Run `./scripts/sync-workshop.sh "<short summary>"` (from `MakerSpace` or from inside the Design project) to commit on `workshop`'s `main` branch, push to `origin/main`, and update the parent repo's submodule pointer.
   - Keep project-specific `.scad`, `.stl`, `.dxf`, renders, and `BOM.md` files in the Design repo — never inside `workshop/`.
