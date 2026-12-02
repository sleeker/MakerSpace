#!/usr/bin/env bash
# ============================================================================
# sync-workshop.sh — Safely commit & push changes inside the workshop/
# submodule on its 'main' branch, then stage the updated submodule pointer
# in the parent repository.
#
# Usage:
#   ./scripts/sync-workshop.sh "Update workshop wiki with joinery notes"
# ============================================================================
set -euo pipefail

MSG="${1:-Update workshop wiki and catalogs}"

if [[ ! -d "workshop/.git" && ! -f "workshop/.git" ]]; then
  echo "Error: 'workshop' submodule not found in $(pwd)." >&2
  exit 1
fi

# Ensure workshop is on main (not detached HEAD)
CURRENT_BRANCH="$(git -C workshop symbolic-ref --short HEAD 2>/dev/null || true)"
if [[ "$CURRENT_BRANCH" != "main" ]]; then
  echo "[workshop] Switching from detached HEAD to 'main'..."
  git -C workshop checkout main
fi

if [[ -z "$(git -C workshop status --porcelain)" ]]; then
  echo "[workshop] No local changes to commit. Pulling latest origin/main..."
  git -C workshop pull --rebase origin main
else
  echo "[workshop] Staging and committing changes on 'main'..."
  git -C workshop add -A
  git -C workshop commit -m "$MSG"
  echo "[workshop] Rebasing onto origin/main and pushing..."
  git -C workshop pull --rebase origin main
  git -C workshop push origin main
fi

echo "[parent] Staging updated workshop submodule pointer..."
git add workshop
echo "Done! Workshop is synced on origin/main and staged in $(basename "$(pwd)")."
