#!/usr/bin/env bash
# Bootstraps a new project from this SDD template: copies the stack-agnostic
# core plus one stack-kit into a target directory.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <target-project-path> <stack-kit-name>" >&2
  echo "Available kits:" >&2
  find "$(dirname "$0")/stack-kits" -maxdepth 1 -mindepth 1 -type d -exec basename {} \; >&2
  exit 1
fi

TARGET="$1"
KIT="$2"
ROOT="$(cd "$(dirname "$0")" && pwd)"
KIT_DIR="$ROOT/stack-kits/$KIT"

if [[ ! -d "$KIT_DIR" ]]; then
  echo "Unknown stack-kit: $KIT (looked in $KIT_DIR)" >&2
  exit 1
fi

mkdir -p "$TARGET"

for item in docs .claude .github scripts SDD_PIPELINE.md; do
  cp -R "$ROOT/$item" "$TARGET/$item"
done

cp -R "$KIT_DIR/." "$TARGET/"

echo "Bootstrapped '$KIT' kit into $TARGET"
echo "Next: cd $TARGET && rm -rf .git && git init"
