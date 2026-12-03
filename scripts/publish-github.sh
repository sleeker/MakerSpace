#!/usr/bin/env bash
# ============================================================================
# publish-github.sh — Create (if needed) and upload this local Design project
# to a GitHub repository of the same name.
#
# Usage (from inside the Design project root):
#   ./scripts/publish-github.sh [--private|--public] ["Optional commit message"]
# ============================================================================
set -euo pipefail

VISIBILITY="--private"
COMMIT_MSG=""

for arg in "$@"; do
  case "$arg" in
    --public)  VISIBILITY="--public" ;;
    --private) VISIBILITY="--private" ;;
    -h|--help)
      echo "Usage: $0 [--private|--public] [\"Commit message\"]"
      exit 0
      ;;
    *)
      if [[ -z "$COMMIT_MSG" ]]; then
        COMMIT_MSG="$arg"
      else
        echo "Error: Unexpected argument '$arg'" >&2
        exit 1
      fi
      ;;
  esac
done

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: Current directory is not a Git repository." >&2
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "Error: 'gh' CLI not found on PATH." >&2
  exit 1
fi

PROJECT_NAME="$(basename "$(pwd)")"
REPO_NAME="$(echo "$PROJECT_NAME" | sed -E 's/[[:space:]]+/-/g; s/[^A-Za-z0-9._-]//g')"

if [[ -n "$(git status --porcelain)" ]]; then
  git add -A
  git commit -m "${COMMIT_MSG:-Upload $PROJECT_NAME design, renders, exports, and BOM}"
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "==> Pushing '$PROJECT_NAME' to existing GitHub remote..."
  git push -u origin main
else
  echo "==> Creating GitHub repository '$REPO_NAME' ($VISIBILITY) and uploading..."
  gh repo create "$REPO_NAME" "$VISIBILITY" --source=. --remote=origin --push
fi

echo "==> GitHub upload complete: $(git remote get-url origin)"
