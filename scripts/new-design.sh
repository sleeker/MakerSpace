#!/usr/bin/env bash
# ============================================================================
# new-design.sh — Bootstrap a new MakerSpace Design project in ~/Projects
#
# Usage:
#   ./scripts/new-design.sh "<DesignName>" [--public] [--push-now]
#
# What it does:
#   1. Creates /home/stark/Projects/<DesignName> locally
#   2. Initializes Git on 'main'
#   3. Adds https://github.com/sleeker/workshop.git as submodule 'workshop' (on 'main')
#   4. Installs project AGENTS.md, .agents/skills.json, export/render/sync/publish scripts
#   5. Creates starter OpenSCAD files for all 3 required views:
#        cad/params.scad, cad/assembled.scad, cad/exploded.scad, cad/flat_layout.scad
#   6. Creates starter BOM.md, README.md, .gitignore, .antigravityignore
#   7. Makes initial local commit (upload to GitHub at the end via ./scripts/publish-github.sh)
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAKERSPACE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECTS_ROOT="$(cd "$MAKERSPACE_DIR/.." && pwd)"
WORKSHOP_URL="https://github.com/sleeker/workshop.git"

VISIBILITY="--private"
SYNC_GITHUB=0
DESIGN_NAME=""

for arg in "$@"; do
  case "$arg" in
    --public)    VISIBILITY="--public" ;;
    --private)   VISIBILITY="--private" ;;
    --push-now)  SYNC_GITHUB=1 ;;
    --no-github) SYNC_GITHUB=0 ;;
    -h|--help)
      echo "Usage: $0 \"<DesignName>\" [--public] [--push-now]"
      exit 0
      ;;
    *)
      if [[ -z "$DESIGN_NAME" ]]; then
        DESIGN_NAME="$arg"
      else
        echo "Error: Unexpected argument '$arg'" >&2
        exit 1
      fi
      ;;
  esac
done

if [[ -z "$DESIGN_NAME" ]]; then
  echo "Error: Design name is required." >&2
  echo "Usage: $0 \"<DesignName>\" [--public] [--no-github]" >&2
  exit 1
fi

PROJECT_DIR="$PROJECTS_ROOT/$DESIGN_NAME"
# GitHub repo names cannot contain spaces; replace whitespace with hyphens
REPO_NAME="$(echo "$DESIGN_NAME" | sed -E 's/[[:space:]]+/-/g; s/[^A-Za-z0-9._-]//g')"

if [[ -e "$PROJECT_DIR" ]]; then
  echo "Error: Directory '$PROJECT_DIR' already exists." >&2
  exit 1
fi

echo "==> Creating project: $PROJECT_DIR (GitHub repo: $REPO_NAME, $VISIBILITY)"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

git init -b main
git submodule add "$WORKSHOP_URL" workshop
git -C workshop checkout main

mkdir -p .agents cad exports/stl exports/dxf renders scripts

# Install Antigravity rules & skill registration
cp "$MAKERSPACE_DIR/templates/project-AGENTS.md" AGENTS.md
cat << 'EOF' > .agents/skills.json
{
  "entries": [
    { "path": "workshop/skills" }
  ]
}
EOF

# Install CAD export, view render, workshop sync, and GitHub publish scripts
cp workshop/templates/export-cad.sh scripts/export-cad.sh
cp "$MAKERSPACE_DIR/templates/render-views.sh" scripts/render-views.sh
cp "$MAKERSPACE_DIR/scripts/sync-workshop.sh" scripts/sync-workshop.sh
cp "$MAKERSPACE_DIR/scripts/publish-github.sh" scripts/publish-github.sh
chmod +x scripts/export-cad.sh scripts/render-views.sh scripts/sync-workshop.sh scripts/publish-github.sh

# .gitignore & .antigravityignore
cat << 'EOF' > .gitignore
# OS & editor junk
.DS_Store
Thumbs.db
*.swp
*~

# Temporary OpenSCAD artifacts
*.scad.bak
*.csg
EOF

cat << 'EOF' > .antigravityignore
exports/
.git/
EOF

# Starter OpenSCAD environment (params + 3 mandatory views)
cat << EOF > cad/params.scad
// ============================================================================
// $DESIGN_NAME — Shared Parametric Dimensions (all units in mm / degrees)
// ============================================================================
include <../workshop/scad-libs/workshop.scad>

sheet_thickness = 18.0;   // Measure actual stock with calipers before cutting
joint_clearance = 0.2;    // CNC slot/tab clearance
print_clearance = 0.25;   // Bambu Lab A1 FDM slip-fit clearance
export_2d       = false;  // Set true via -D export_2d=true for DXF export
EOF

cat << EOF > cad/assembled.scad
// ============================================================================
// $DESIGN_NAME — Assembled Model
// Render: ./scripts/render-views.sh -> renders/assembled.png
// ============================================================================
include <params.scad>

// Replace placeholder with assembled design modules
color("SteelBlue") cube([40, 40, 20]);
EOF

cat << EOF > cad/exploded.scad
// ============================================================================
// $DESIGN_NAME — Exploded View
// Render: ./scripts/render-views.sh -> renders/exploded.png
// ============================================================================
include <params.scad>

explode_gap = 25;

// Replace placeholder with exploded assembly modules
color("SteelBlue") cube([40, 40, 20]);
EOF

cat << EOF > cad/flat_layout.scad
// ============================================================================
// $DESIGN_NAME — All Parts Laid Flat (XY plane, Z = 0)
// Render: ./scripts/render-views.sh -> renders/flat_layout.png
// ============================================================================
include <params.scad>

part_spacing = 15;

// Replace placeholder with all fabricated parts laid flat on Z = 0
color("SteelBlue") cube([40, 40, 20]);
EOF

# Starter BOM.md
cat << EOF > BOM.md
# Bill of Materials — $DESIGN_NAME

## 3D Printed Parts (Bambu Lab A1)

| Part | File | Qty | Material | Print Settings / Orientation |
| :--- | :--- | :---: | :--- | :--- |
| *(TBD)* | — | — | PLA / PETG | — |

## CNC Sheet Parts (LowRider v4 CNC)

| Panel | File | Qty | Stock & Thickness | Dimensions (X × Y mm) | Endmill |
| :--- | :--- | :---: | :--- | :--- | :--- |
| *(TBD)* | — | — | — | — | 6.35 mm / 3.175 mm |

## Purchased Hardware & Fasteners

| Item | Spec | Qty | Preferred Supplier | Notes |
| :--- | :--- | :---: | :--- | :--- |
| *(TBD)* | — | — | Bunnings / PLE / MSY | — |
EOF

# Starter README.md embedding all 3 required static renders
cat << EOF > README.md
# $DESIGN_NAME

Parametric OpenSCAD hardware design built with the shared [\`workshop\`](https://github.com/sleeker/workshop) submodule.

## Views

### Assembled Model
![Assembled Model](renders/assembled.png)

### Exploded View
![Exploded View](renders/exploded.png)

### All Parts Laid Flat
![All Parts Laid Flat](renders/flat_layout.png)

## Build & Export

\`\`\`bash
# Render all 3 static views (assembled, exploded, flat_layout)
./scripts/render-views.sh

# Export manufacturing STL (3D print) and DXF (CNC) files
./scripts/export-cad.sh

# Sync any workshop wiki/catalog updates back to origin/main
./scripts/sync-workshop.sh "Update workshop wiki from $DESIGN_NAME"

# Create (if needed) and upload this project to GitHub
./scripts/publish-github.sh
\`\`\`

See [BOM.md](BOM.md) for the Bill of Materials and cut/print list.
EOF

# Render initial placeholder views to verify OpenSCAD pipeline immediately
./scripts/render-views.sh

git add -A
git commit -m "Bootstrap $DESIGN_NAME project with workshop submodule and OpenSCAD environment"

if [[ "$SYNC_GITHUB" -eq 1 ]]; then
  if command -v gh >/dev/null 2>&1; then
    echo "==> Creating GitHub repository '$REPO_NAME' ($VISIBILITY) and pushing..."
    gh repo create "$REPO_NAME" "$VISIBILITY" --source=. --remote=origin --push
  else
    echo "Warning: 'gh' CLI not found; skipping GitHub repo creation." >&2
  fi
fi

echo ""
echo "============================================================================"
echo "Design project ready: $PROJECT_DIR"
if [[ "$SYNC_GITHUB" -eq 1 ]]; then
  echo "GitHub repository:    $(git remote get-url origin 2>/dev/null || echo 'not configured')"
fi
echo "============================================================================"
