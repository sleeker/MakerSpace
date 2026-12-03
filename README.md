# MakerSpace

Antigravity project launchpad for creating and managing physical hardware Design projects backed by the shared [`workshop`](https://github.com/sleeker/workshop) hardware & knowledge-base submodule.

## How It Works

Ask Antigravity in this workspace to start a new Design (for example: *"Start a new Design called DustShoeV2 for my LowRider v4..."*). The agent will:

1. **Create a sibling project** at `/home/stark/Projects/<DesignName>` with Git initialized on `main`.
2. **Attach `workshop`** (`https://github.com/sleeker/workshop.git`) as a Git submodule on `main`.
3. **Set up the OpenSCAD build environment** with workshop libraries, constraints, and export/render scripts.
4. **Generate three OpenSCAD models & static PNG renders**:
   - `cad/assembled.scad` → `renders/assembled.png` (Assembled model)
   - `cad/exploded.scad` → `renders/exploded.png` (Exploded view)
   - `cad/flat_layout.scad` → `renders/flat_layout.png` (All parts laid flat)
5. **Generate a complete Bill of Materials (`BOM.md`)** derived from the OpenSCAD models (3D prints, CNC sheet cuts, third-party parts, and purchased hardware/fasteners with preferred workshop suppliers).
6. **Automatically maintain the `workshop` wiki & catalogs** (`wiki/`, `machines/`, `workshop-skills/`, `suppliers/`, `services/`, `materials/`) from conversations in either `MakerSpace` or the Design project itself.
7. **Upload the completed local project to GitHub** at the end of the workflow as a private repository of the same name (`sleeker/<DesignName>`).

## Helper Scripts

- `./scripts/new-design.sh "<DesignName>"` — Scaffolds `/home/stark/Projects/<DesignName>` locally, attaches `workshop`, and installs OpenSCAD templates/scripts.
- `./scripts/sync-workshop.sh "<commit message>"` — Commits and pushes updates inside `workshop/` on `main` and updates the parent repository's submodule pointer.
- `./scripts/publish-github.sh [--private|--public] ["commit message"]` — Creates the GitHub repository (if not already linked) and uploads/pushes the local project to `origin/main`.
